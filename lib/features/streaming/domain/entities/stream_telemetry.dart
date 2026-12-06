import 'package:equatable/equatable.dart';

/// Real-time WebRTC telemetry metrics parsed by Dart Isolate (NFR-03, Objective O1).
class StreamTelemetry extends Equatable {
  final double fps;
  final int rttMs;
  final int bitrateKbps;
  final double packetLossPercent;
  final int bytesReceived;
  final int packetsReceived;
  final int packetsLost;
  final DateTime timestamp;

  const StreamTelemetry({
    this.fps = 0.0,
    this.rttMs = 0,
    this.bitrateKbps = 0,
    this.packetLossPercent = 0.0,
    this.bytesReceived = 0,
    this.packetsReceived = 0,
    this.packetsLost = 0,
    required this.timestamp,
  });

  factory StreamTelemetry.initial() =>
      StreamTelemetry(timestamp: DateTime.now());

  StreamTelemetry copyWith({
    double? fps,
    int? rttMs,
    int? bitrateKbps,
    double? packetLossPercent,
    int? bytesReceived,
    int? packetsReceived,
    int? packetsLost,
    DateTime? timestamp,
  }) {
    return StreamTelemetry(
      fps: fps ?? this.fps,
      rttMs: rttMs ?? this.rttMs,
      bitrateKbps: bitrateKbps ?? this.bitrateKbps,
      packetLossPercent: packetLossPercent ?? this.packetLossPercent,
      bytesReceived: bytesReceived ?? this.bytesReceived,
      packetsReceived: packetsReceived ?? this.packetsReceived,
      packetsLost: packetsLost ?? this.packetsLost,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
    fps,
    rttMs,
    bitrateKbps,
    packetLossPercent,
    bytesReceived,
    packetsReceived,
    packetsLost,
    timestamp,
  ];
}
