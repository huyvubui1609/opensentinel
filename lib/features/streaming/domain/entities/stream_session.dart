import 'package:equatable/equatable.dart';

/// Domain entity representing an active WebRTC streaming session (NFR-06).
class StreamSession extends Equatable {
  final String sessionId;
  final String peerNodeId;
  final bool isActive;
  final double currentFps;
  final int rttMs;
  final int bitrateKbps;
  final String codec;
  final DateTime startedAt;

  const StreamSession({
    required this.sessionId,
    required this.peerNodeId,
    required this.isActive,
    this.currentFps = 0.0,
    this.rttMs = 0,
    this.bitrateKbps = 0,
    this.codec = 'H264',
    required this.startedAt,
  });

  @override
  List<Object?> get props => [
        sessionId,
        peerNodeId,
        isActive,
        currentFps,
        rttMs,
        bitrateKbps,
        codec,
        startedAt,
      ];
}
