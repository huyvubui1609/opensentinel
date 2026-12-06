import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Hardware MediaStream Driver & PeerConnection Factory (NFR-04, NFR-07).
@lazySingleton
class WebRtcMediaDataSource {
  RTCVideoRenderer? _localRenderer;
  RTCVideoRenderer? _remoteRenderer;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  RTCVideoRenderer get localRenderer {
    _localRenderer ??= RTCVideoRenderer();
    return _localRenderer!;
  }

  RTCVideoRenderer get remoteRenderer {
    _remoteRenderer ??= RTCVideoRenderer();
    return _remoteRenderer!;
  }

  MediaStream? get localStream => _localStream;
  MediaStream? get remoteStream => _remoteStream;

  MediaStreamTrack? get activeVideoTrack {
    if (_localStream != null && _localStream!.getVideoTracks().isNotEmpty) {
      return _localStream!.getVideoTracks().first;
    }
    return null;
  }

  /// Initializes the WebRTC renderers.
  Future<void> initRenderers() async {
    if (_localRenderer == null) {
      _localRenderer = RTCVideoRenderer();
      await _localRenderer!.initialize();
    }
    if (_remoteRenderer == null) {
      _remoteRenderer = RTCVideoRenderer();
      await _remoteRenderer!.initialize();
    }
  }

  /// Captures camera & microphone feed (Target: 720p/1080p @ 30 FPS).
  Future<MediaStream?> startLocalMediaCapture({
    bool isFrontCamera = false,
    int width = 1280,
    int height = 720,
    int fps = AppConstants.targetFps,
  }) async {
    final mediaConstraints = <String, dynamic>{
      'audio': true,
      'video': {
        'mandatory': {
          'minWidth': '$width',
          'minHeight': '$height',
          'minFrameRate': '$fps',
        },
        'facingMode': isFrontCamera ? 'user' : 'environment',
        'optional': [],
      },
    };

    try {
      _localStream = await navigator.mediaDevices.getUserMedia(
        mediaConstraints,
      );
      localRenderer.srcObject = _localStream;
      AppLogger.i(
        'Local camera captured: ${_localStream?.id} ($width x $height @ ${fps}fps)',
      );
      return _localStream;
    } catch (e) {
      AppLogger.e('WebRtcMediaDataSource failed to capture camera feed: $e');
      // shortcut: returns null on devices without camera or desktop dev testing, upgrade with mock virtual video driver
      return null;
    }
  }

  /// Creates a peer connection with Zero-Cloud pure LAN configuration.
  /// Uses empty iceServers to prevent STUN 30s timeout in offline LAN / Hotspot.
  Future<RTCPeerConnection> createLanPeerConnection() async {
    final configuration = <String, dynamic>{
      'iceServers': <Map<String, dynamic>>[],
      'sdpSemantics': 'unified-plan',
      'bundlePolicy': 'max-bundle',
      'iceTransportPolicy': 'all',
    };

    final constraints = <String, dynamic>{
      'mandatory': {},
      'optional': [
        {'DtlsSrtpKeyAgreement': true},
      ],
    };

    final peerConnection = await createPeerConnection(
      configuration,
      constraints,
    );
    AppLogger.i('RTCPeerConnection created with LAN profile (iceServers: [])');
    return peerConnection;
  }

  void attachRemoteStream(MediaStream stream) {
    _remoteStream = stream;
    remoteRenderer.srcObject = _remoteStream;
    AppLogger.i('Remote MediaStream attached to remote renderer.');
  }

  /// Disposes streams and renderers cleanly.
  Future<void> dispose() async {
    if (_localStream != null) {
      for (final track in _localStream!.getTracks()) {
        await track.stop();
      }
      await _localStream!.dispose();
      _localStream = null;
    }

    if (_remoteStream != null) {
      for (final track in _remoteStream!.getTracks()) {
        await track.stop();
      }
      await _remoteStream!.dispose();
      _remoteStream = null;
    }

    if (_localRenderer != null) {
      await _localRenderer!.dispose();
      _localRenderer = null;
    }

    if (_remoteRenderer != null) {
      await _remoteRenderer!.dispose();
      _remoteRenderer = null;
    }
  }
}
