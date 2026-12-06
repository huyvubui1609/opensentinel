import 'package:equatable/equatable.dart';

/// Represents a motion detection event triggered by Edge Analytics (Task 3.4 & FR-05).
class MotionEvent extends Equatable {
  final String nodeId;
  final DateTime timestamp;
  final double changeRatio;
  final int changedPixels;
  final int totalSampledPixels;
  final bool isTriggered;

  const MotionEvent({
    required this.nodeId,
    required this.timestamp,
    required this.changeRatio,
    required this.changedPixels,
    required this.totalSampledPixels,
    required this.isTriggered,
  });

  @override
  List<Object?> get props => [
    nodeId,
    timestamp,
    changeRatio,
    changedPixels,
    totalSampledPixels,
    isTriggered,
  ];
}
