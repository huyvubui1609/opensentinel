import 'dart:typed_data';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/isolate_helper.dart';
import '../entities/motion_event.dart';

/// Payload passed to the background Isolate for frame differencing computation.
class MotionAnalysisInput {
  final Uint8List? previousFrame;
  final Uint8List currentFrame;
  final int width;
  final int height;
  final int pixelDeltaThreshold;
  final double motionRatioThreshold;
  final int stride;
  final String nodeId;

  const MotionAnalysisInput({
    required this.previousFrame,
    required this.currentFrame,
    required this.width,
    required this.height,
    this.pixelDeltaThreshold = 25,
    this.motionRatioThreshold = 0.15, // 15% change threshold (Task 3.4)
    this.stride = 2, // Sample every 2nd pixel to keep CPU <= 25% (Objective O4)
    required this.nodeId,
  });
}

/// Standalone top-level worker function executed inside Dart Isolate (NFR-03).
MotionEvent analyzeFrameDeltaWorker(MotionAnalysisInput input) {
  final now = DateTime.now();
  final prev = input.previousFrame;
  final curr = input.currentFrame;

  if (prev == null || prev.isEmpty || prev.length != curr.length) {
    return MotionEvent(
      nodeId: input.nodeId,
      timestamp: now,
      changeRatio: 0.0,
      changedPixels: 0,
      totalSampledPixels: 0,
      isTriggered: false,
    );
  }

  int changedCount = 0;
  int totalSampled = 0;
  final step = input.stride > 0 ? input.stride : 1;
  final threshold = input.pixelDeltaThreshold;

  for (int i = 0; i < curr.length; i += step) {
    final delta = (curr[i] - prev[i]).abs();
    if (delta > threshold) {
      changedCount++;
    }
    totalSampled++;
  }

  final ratio = totalSampled > 0 ? changedCount / totalSampled : 0.0;
  final isTriggered = ratio >= input.motionRatioThreshold;

  return MotionEvent(
    nodeId: input.nodeId,
    timestamp: now,
    changeRatio: ratio,
    changedPixels: changedCount,
    totalSampledPixels: totalSampled,
    isTriggered: isTriggered,
  );
}

/// Service managing Edge Analytics frame differencing pipeline (Task 3.4).
@lazySingleton
class MotionDetectionService {
  Uint8List? _lastFrameBuffer;
  bool _isEnabled = true;

  bool get isEnabled => _isEnabled;

  void setEnabled(bool enabled) {
    _isEnabled = enabled;
    if (!enabled) {
      _lastFrameBuffer = null;
    }
  }

  /// Evaluates two consecutive camera frames on a Dart Isolate.
  Future<MotionEvent?> processFrame({
    required Uint8List currentGrayscaleBytes,
    required int width,
    required int height,
    required String nodeId,
    double thresholdRatio = 0.15,
  }) async {
    if (!_isEnabled) return null;

    final input = MotionAnalysisInput(
      previousFrame: _lastFrameBuffer,
      currentFrame: currentGrayscaleBytes,
      width: width,
      height: height,
      motionRatioThreshold: thresholdRatio,
      nodeId: nodeId,
    );

    try {
      final event = await IsolateHelper.runCompute(
        analyzeFrameDeltaWorker,
        input,
      );

      // Cache current frame for next comparison
      _lastFrameBuffer = Uint8List.fromList(currentGrayscaleBytes);

      if (event.isTriggered) {
        AppLogger.w(
          'MOTION DETECTED on node $nodeId! Change ratio: ${(event.changeRatio * 100).toStringAsFixed(1)}%',
        );
      }

      return event;
    } catch (e) {
      AppLogger.e('MotionDetectionService error in Isolate: $e');
      return null;
    }
  }

  /// Clears buffer memory.
  void reset() {
    _lastFrameBuffer = null;
  }
}
