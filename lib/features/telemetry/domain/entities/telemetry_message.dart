import 'package:equatable/equatable.dart';

/// Domain entity representing device telemetry data exchanged via WebRTC DataChannel (NFR-06).
class TelemetryMessage extends Equatable {
  final String nodeId;
  final DateTime timestamp;
  final int batteryLevel;
  final bool isCharging;
  final double temperatureCelsius;
  final bool isWakelockActive;
  final String thermalState;
  final bool torchActive;
  final String currentFacing;
  final double zoomLevel;
  final String? lastNotice;

  const TelemetryMessage({
    required this.nodeId,
    required this.timestamp,
    required this.batteryLevel,
    required this.isCharging,
    required this.temperatureCelsius,
    required this.isWakelockActive,
    this.thermalState = 'nominal',
    this.torchActive = false,
    this.currentFacing = 'back',
    this.zoomLevel = 1.0,
    this.lastNotice,
  });

  @override
  List<Object?> get props => [
    nodeId,
    timestamp,
    batteryLevel,
    isCharging,
    temperatureCelsius,
    isWakelockActive,
    thermalState,
    torchActive,
    currentFacing,
    zoomLevel,
    lastNotice,
  ];
}
