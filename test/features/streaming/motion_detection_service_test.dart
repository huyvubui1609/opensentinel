import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/streaming/domain/services/motion_detection_service.dart';

void main() {
  group('MotionDetection Differencing Tests (Task 3.4)', () {
    test('analyzeFrameDeltaWorker returns ratio 0.0 when previousFrame is null or empty', () {
      final input = MotionAnalysisInput(
        previousFrame: null,
        currentFrame: Uint8List.fromList(List.filled(100, 128)),
        width: 10,
        height: 10,
        nodeId: 'node-test',
      );

      final result = analyzeFrameDeltaWorker(input);
      expect(result.changeRatio, equals(0.0));
      expect(result.isTriggered, isFalse);
      expect(result.changedPixels, equals(0));
    });

    test('analyzeFrameDeltaWorker returns ratio 0.0 for identical frames', () {
      final frame1 = Uint8List.fromList(List.filled(100, 100));
      final frame2 = Uint8List.fromList(List.filled(100, 100));

      final input = MotionAnalysisInput(
        previousFrame: frame1,
        currentFrame: frame2,
        width: 10,
        height: 10,
        nodeId: 'node-test',
      );

      final result = analyzeFrameDeltaWorker(input);
      expect(result.changeRatio, equals(0.0));
      expect(result.isTriggered, isFalse);
    });

    test('analyzeFrameDeltaWorker triggers motion event when change ratio exceeds 15% threshold', () {
      const int size = 1000;
      final prev = Uint8List(size);
      final curr = Uint8List(size);

      // Modify 200 out of 1000 pixels (> 15% threshold, delta > 25)
      for (int i = 0; i < 200; i++) {
        curr[i] = 200; // prev is 0, delta = 200 > 25
      }

      final input = MotionAnalysisInput(
        previousFrame: prev,
        currentFrame: curr,
        width: 100,
        height: 10,
        stride: 1, // sample every pixel
        motionRatioThreshold: 0.15,
        nodeId: 'node-cam-01',
      );

      final result = analyzeFrameDeltaWorker(input);
      expect(result.isTriggered, isTrue);
      expect(result.changeRatio, closeTo(0.20, 0.01));
      expect(result.changedPixels, equals(200));
      expect(result.nodeId, equals('node-cam-01'));
    });

    test('analyzeFrameDeltaWorker does not trigger motion event when changes are below 15%', () {
      const int size = 1000;
      final prev = Uint8List(size);
      final curr = Uint8List(size);

      // Modify only 50 out of 1000 pixels (5% change < 15% threshold)
      for (int i = 0; i < 50; i++) {
        curr[i] = 255;
      }

      final input = MotionAnalysisInput(
        previousFrame: prev,
        currentFrame: curr,
        width: 100,
        height: 10,
        stride: 1,
        motionRatioThreshold: 0.15,
        nodeId: 'node-cam-01',
      );

      final result = analyzeFrameDeltaWorker(input);
      expect(result.isTriggered, isFalse);
      expect(result.changeRatio, closeTo(0.05, 0.01));
    });

    test('MotionDetectionService stateful processFrame tracks consecutive frames', () async {
      final service = MotionDetectionService();

      final frameA = Uint8List.fromList(List.filled(200, 50));
      // First frame has no previous frame, returns isTriggered == false
      final event1 = await service.processFrame(
        currentGrayscaleBytes: frameA,
        width: 20,
        height: 10,
        nodeId: 'node-01',
      );
      expect(event1, isNotNull);
      expect(event1!.isTriggered, isFalse);

      // Second frame with massive changes (> 50%)
      final frameB = Uint8List.fromList(List.filled(200, 250));
      final event2 = await service.processFrame(
        currentGrayscaleBytes: frameB,
        width: 20,
        height: 10,
        nodeId: 'node-01',
      );
      expect(event2, isNotNull);
      expect(event2!.isTriggered, isTrue);
      expect(event2.changeRatio, equals(1.0));

      // Third frame identical to second frame (no movement)
      final frameC = Uint8List.fromList(List.filled(200, 250));
      final event3 = await service.processFrame(
        currentGrayscaleBytes: frameC,
        width: 20,
        height: 10,
        nodeId: 'node-01',
      );
      expect(event3, isNotNull);
      expect(event3!.isTriggered, isFalse);
    });

    test('MotionDetectionService respects setEnabled(false)', () async {
      final service = MotionDetectionService();
      service.setEnabled(false);

      final frame = Uint8List.fromList(List.filled(100, 50));
      final event = await service.processFrame(
        currentGrayscaleBytes: frame,
        width: 10,
        height: 10,
        nodeId: 'node-01',
      );
      expect(event, isNull);
    });
  });
}
