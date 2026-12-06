import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/signaling_message.dart';
import '../../domain/entities/stream_session.dart';
import '../../domain/entities/stream_telemetry.dart';
import '../../domain/repositories/streaming_repository.dart';
import '../../../telemetry/data/datasources/data_channel_manager.dart';
import '../datasources/local_signaling_server.dart';
import '../datasources/signaling_client.dart';
import '../datasources/webrtc_media_data_source.dart';
import '../datasources/webrtc_stats_isolate_engine.dart';

/// Concrete implementation of IWebRtcRepository (NFR-04, NFR-06).
@LazySingleton(as: IWebRtcRepository)
class WebRtcRepositoryImpl implements IWebRtcRepository {
  final WebRtcMediaDataSource _mediaDataSource;
  final LocalSignalingServer _signalingServer;
  final SignalingClient _signalingClient;
  final WebRtcStatsIsolateEngine _statsEngine;
  final DataChannelManager _dataChannelManager;

  RTCPeerConnection? _peerConnection;
  StreamSubscription? _serverSub;
  StreamSubscription? _clientSub;
  final List<RTCIceCandidate> _pendingRemoteCandidates = [];
  bool _isRemoteDescriptionSet = false;

  final StreamController<StreamSession> _sessionController =
      StreamController<StreamSession>.broadcast();

  StreamSession _currentSession = StreamSession(
    sessionId: 'idle',
    peerNodeId: 'none',
    isActive: false,
    startedAt: DateTime.now(),
  );

  WebRtcRepositoryImpl({
    required WebRtcMediaDataSource mediaDataSource,
    required LocalSignalingServer signalingServer,
    required SignalingClient signalingClient,
    required WebRtcStatsIsolateEngine statsEngine,
    required DataChannelManager dataChannelManager,
  }) : _mediaDataSource = mediaDataSource,
       _signalingServer = signalingServer,
       _signalingClient = signalingClient,
       _statsEngine = statsEngine,
       _dataChannelManager = dataChannelManager;

  @override
  RTCVideoRenderer get localRenderer => _mediaDataSource.localRenderer;

  @override
  RTCVideoRenderer get remoteRenderer => _mediaDataSource.remoteRenderer;

  @override
  Stream<StreamSession> get sessionStateStream => _sessionController.stream;

  @override
  Stream<StreamTelemetry> get telemetryStream => _statsEngine.telemetryStream;

  @override
  Future<void> initialize() async {
    await _mediaDataSource.initRenderers();
  }

  @override
  Future<void> startBroadcasting({
    int port = AppConstants.defaultSignalingPort,
  }) async {
    await stopStream();
    _isRemoteDescriptionSet = false;
    _pendingRemoteCandidates.clear();

    AppLogger.i('Initializing Edge Node WebRTC Broadcaster on port $port...');

    // 1. Capture local camera & mic
    await _mediaDataSource.startLocalMediaCapture();

    // 2. Start embedded shelf signaling server
    await _signalingServer.start(port: port);

    // 3. Create LAN peer connection
    _peerConnection = await _mediaDataSource.createLanPeerConnection();

    // Attach data channel listener for Edge Node broadcaster
    _peerConnection!.onDataChannel = (channel) {
      _dataChannelManager.attachDataChannel(channel);
    };

    // 4. Attach local camera tracks
    if (_mediaDataSource.localStream != null) {
      for (final track in _mediaDataSource.localStream!.getTracks()) {
        await _peerConnection!.addTrack(track, _mediaDataSource.localStream!);
      }
    }

    // 5. Handle local ICE candidates
    _peerConnection!.onIceCandidate = (candidate) {
      if (candidate.candidate != null) {
        _signalingServer.send(
          SignalingMessage.candidate(
            candidate: {
              'candidate': candidate.candidate,
              'sdpMid': candidate.sdpMid,
              'sdpMLineIndex': candidate.sdpMLineIndex,
            },
            senderId: 'edge-node',
          ),
        );
      }
    };

    // 6. Listen to incoming signaling from receiver clients
    _serverSub = _signalingServer.onMessage.listen((msg) async {
      await _handleIncomingSignalingMessage(msg, isServer: true);
    });

    _currentSession = StreamSession(
      sessionId: 'edge-broadcast-${DateTime.now().millisecondsSinceEpoch}',
      peerNodeId: 'broadcasting',
      isActive: true,
      startedAt: DateTime.now(),
    );
    _sessionController.add(_currentSession);
  }

  @override
  Future<void> connectToPeer({required String signalingUrl}) async {
    await stopStream();
    _isRemoteDescriptionSet = false;
    _pendingRemoteCandidates.clear();

    AppLogger.i(
      'Command Center connecting to peer signaling at $signalingUrl...',
    );

    // 1. Create LAN peer connection
    _peerConnection = await _mediaDataSource.createLanPeerConnection();

    // Create sentinel-control data channel for Command Center
    final dcInit = RTCDataChannelInit()..ordered = true;
    final dc = await _peerConnection!.createDataChannel(
      AppConstants.controlDataChannelLabel,
      dcInit,
    );
    _dataChannelManager.attachDataChannel(dc);

    // 2. Listen for remote media track
    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _mediaDataSource.attachRemoteStream(event.streams[0]);
      }
    };

    // 3. Handle local ICE candidates
    _peerConnection!.onIceCandidate = (candidate) {
      if (candidate.candidate != null) {
        _signalingClient.send(
          SignalingMessage.candidate(
            candidate: {
              'candidate': candidate.candidate,
              'sdpMid': candidate.sdpMid,
              'sdpMLineIndex': candidate.sdpMLineIndex,
            },
            senderId: 'command-center',
          ),
        );
      }
    };

    // 4. Connect to remote Edge Node signaling server
    await _signalingClient.connect(signalingUrl);

    // 5. Listen to server signaling responses
    _clientSub = _signalingClient.onMessage.listen((msg) async {
      await _handleIncomingSignalingMessage(msg, isServer: false);
    });

    // 6. Create Offer with Unified Plan audio/video receive constraints
    final offerConstraints = <String, dynamic>{
      'mandatory': {'OfferToReceiveAudio': true, 'OfferToReceiveVideo': true},
      'optional': [],
    };

    final offer = await _peerConnection!.createOffer(offerConstraints);
    await _peerConnection!.setLocalDescription(offer);

    // Send Offer
    _signalingClient.send(
      SignalingMessage.offer(sdp: offer.sdp ?? '', senderId: 'command-center'),
    );

    _currentSession = StreamSession(
      sessionId: 'receiver-session-${DateTime.now().millisecondsSinceEpoch}',
      peerNodeId: signalingUrl,
      isActive: true,
      startedAt: DateTime.now(),
    );
    _sessionController.add(_currentSession);
  }

  Future<void> _handleIncomingSignalingMessage(
    SignalingMessage msg, {
    required bool isServer,
  }) async {
    if (_peerConnection == null) return;

    try {
      if (msg.isOffer && isServer) {
        AppLogger.i('Broadcaster received Offer SDP from client');
        final remoteDesc = RTCSessionDescription(msg.sdp, 'offer');
        await _peerConnection!.setRemoteDescription(remoteDesc);
        _isRemoteDescriptionSet = true;
        await _drainPendingCandidates();

        final answer = await _peerConnection!.createAnswer();
        await _peerConnection!.setLocalDescription(answer);

        _signalingServer.send(
          SignalingMessage.answer(sdp: answer.sdp ?? '', senderId: 'edge-node'),
        );

        // Start telemetry stats engine on broadcaster as well
        _statsEngine.startMonitoring(_peerConnection!);
      } else if (msg.isAnswer && !isServer) {
        AppLogger.i('Receiver received Answer SDP from Edge Node');
        final remoteDesc = RTCSessionDescription(msg.sdp, 'answer');
        await _peerConnection!.setRemoteDescription(remoteDesc);
        _isRemoteDescriptionSet = true;
        await _drainPendingCandidates();

        // Start telemetry stats engine on receiver (Command Center)
        _statsEngine.startMonitoring(_peerConnection!);
      } else if (msg.isCandidate) {
        final candMap = msg.candidate;
        if (candMap != null) {
          final candidate = RTCIceCandidate(
            candMap['candidate'] as String?,
            candMap['sdpMid'] as String?,
            candMap['sdpMLineIndex'] as int?,
          );

          if (_isRemoteDescriptionSet) {
            await _peerConnection!.addCandidate(candidate);
          } else {
            _pendingRemoteCandidates.add(candidate);
          }
        }
      } else if (msg.isBye) {
        AppLogger.i('Received Bye message. Stopping stream.');
        await stopStream();
      }
    } catch (e) {
      AppLogger.e('Error handling signaling message (${msg.type}): $e');
    }
  }

  Future<void> _drainPendingCandidates() async {
    for (final candidate in _pendingRemoteCandidates) {
      try {
        await _peerConnection?.addCandidate(candidate);
      } catch (e) {
        AppLogger.w('Failed to add queued ICE candidate: $e');
      }
    }
    _pendingRemoteCandidates.clear();
  }

  @override
  Future<void> stopStream() async {
    _dataChannelManager.detach();
    _statsEngine.stopMonitoring();
    _serverSub?.cancel();
    _serverSub = null;
    _clientSub?.cancel();
    _clientSub = null;

    if (_peerConnection != null) {
      try {
        await _peerConnection!.close();
        await _peerConnection!.dispose();
      } catch (_) {}
      _peerConnection = null;
    }

    await _signalingClient.disconnect();
    await _signalingServer.stop();

    _currentSession = StreamSession(
      sessionId: 'idle',
      peerNodeId: 'none',
      isActive: false,
      startedAt: DateTime.now(),
    );
    _sessionController.add(_currentSession);
    AppLogger.i('WebRTC Stream stopped and resources released.');
  }

  @override
  Future<void> dispose() async {
    await stopStream();
    await _dataChannelManager.dispose();
    await _statsEngine.dispose();
    await _signalingClient.dispose();
    await _signalingServer.dispose();
    await _mediaDataSource.dispose();
    await _sessionController.close();
  }
}
