import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/streaming/domain/entities/motion_event.dart';
import 'package:opensentinel/features/telemetry/data/dtos/control_protocol_dto.dart';

void main() {
  group('ControlProtocolDto MotionEvent Serialization Tests (Task 3.4)', () {
    test('motionToJson serializes MotionEvent to correct schema', () {
      final now = DateTime(2026, 12, 6, 15, 0, 0);
      final event = MotionEvent(
        nodeId: 'cam-01',
        timestamp: now,
        changeRatio: 0.255,
        changedPixels: 255,
        totalSampledPixels: 1000,
        isTriggered: true,
      );

      final json = ControlProtocolDto.motionToJson(event);

      expect(json['type'], equals(ControlProtocolDto.typeMotionEvent));
      expect(json['nodeId'], equals('cam-01'));
      expect(json['timestamp'], equals(now.toIso8601String()));
      expect(json['changeRatio'], equals(0.255));
      expect(json['changedPixels'], equals(255));
      expect(json['totalSampledPixels'], equals(1000));
      expect(json['isTriggered'], isTrue);
    });

    test('motionFromJson deserializes valid JSON map back into MotionEvent', () {
      final jsonMap = {
        'type': 'MOTION_EVENT',
        'nodeId': 'cam-02',
        'timestamp': '2026-12-06T15:30:00.000Z',
        'changeRatio': 0.18,
        'changedPixels': 180,
        'totalSampledPixels': 1000,
        'isTriggered': true,
      };

      final event = ControlProtocolDto.motionFromJson(jsonMap);

      expect(event, isNotNull);
      expect(event!.nodeId, equals('cam-02'));
      expect(event.timestamp, equals(DateTime.parse('2026-12-06T15:30:00.000Z')));
      expect(event.changeRatio, equals(0.18));
      expect(event.changedPixels, equals(180));
      expect(event.totalSampledPixels, equals(1000));
      expect(event.isTriggered, isTrue);
    });

    test('motionFromJson handles missing or fallback fields gracefully', () {
      final minimalJson = <String, dynamic>{
        'type': 'MOTION_EVENT',
      };

      final event = ControlProtocolDto.motionFromJson(
        minimalJson,
        defaultNodeId: 'default-edge',
      );

      expect(event, isNotNull);
      expect(event!.nodeId, equals('default-edge'));
      expect(event.changeRatio, equals(0.0));
      expect(event.changedPixels, equals(0));
      expect(event.totalSampledPixels, equals(0));
      expect(event.isTriggered, isFalse);
    });

    test('parseRawJson validates 64KB boundary for DoS protection', () {
      final validPayload = jsonEncode({
        'type': 'MOTION_EVENT',
        'nodeId': 'cam-01',
      });
      expect(ControlProtocolDto.parseRawJson(validPayload), isNotNull);

      // Oversized string > 64KB
      final oversized = 'A' * 70000;
      expect(ControlProtocolDto.parseRawJson(oversized), isNull);
    });
  });
}
