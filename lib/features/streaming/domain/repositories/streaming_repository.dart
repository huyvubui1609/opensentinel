import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../../core/constants/app_constants.dart';
import '../entities/stream_session.dart';
import '../entities/stream_telemetry.dart';

/// Contract for WebRTC PeerConnection, MediaStream, and Local Signaling (NFR-06).
abstract class IWebRtcRepository {
  Future<void> initialize();

  /// Starts broadcasting camera feed and listens on embedded signaling server (Edge Node).
  Future<void> startBroadcasting({
    int port = AppConstants.defaultSignalingPort,
  });

  /// Connects to an Edge Node signaling endpoint and establishes P2P WebRTC stream (Command Center).
  Future<void> connectToPeer({required String signalingUrl});

  /// Stops active stream session and cleans up connection resources.
  Future<void> stopStream();

  Stream<StreamSession> get sessionStateStream;
  Stream<StreamTelemetry> get telemetryStream;

  RTCVideoRenderer get localRenderer;
  RTCVideoRenderer get remoteRenderer;

  Future<void> dispose();
}

typedef StreamingRepository = IWebRtcRepository;
