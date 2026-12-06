import '../entities/stream_session.dart';

/// Contract for WebRTC PeerConnection, MediaStream, and Local Signaling (NFR-06).
abstract class IWebRtcRepository {
  Future<StreamSession> initializeSession({required String peerNodeId});
  Future<void> startStream();
  Future<void> stopStream();
  Stream<StreamSession> get sessionStateStream;
  Future<void> dispose();
}

typedef StreamingRepository = IWebRtcRepository;
