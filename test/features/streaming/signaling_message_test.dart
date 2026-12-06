import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/streaming/domain/entities/signaling_message.dart';

void main() {
  group('SignalingMessage Serialization & Deserialization Tests', () {
    test('offer message serializes and deserializes correctly', () {
      final msg = SignalingMessage.offer(
        sdp: 'v=0\r\no=- 12345 2 IN IP4 127.0.0.1',
        senderId: 'node-windows-01',
        targetId: 'node-android-edge',
      );

      expect(msg.isOffer, isTrue);
      expect(msg.isAnswer, isFalse);

      final jsonStr = msg.toJsonString();
      final parsed = SignalingMessage.fromJsonString(jsonStr);

      expect(parsed.type, 'offer');
      expect(parsed.sdp, msg.sdp);
      expect(parsed.senderId, 'node-windows-01');
      expect(parsed.targetId, 'node-android-edge');
      expect(parsed, equals(msg));
    });

    test('answer message serializes and deserializes correctly', () {
      final msg = SignalingMessage.answer(
        sdp: 'v=0\r\no=- 67890 2 IN IP4 127.0.0.1',
        senderId: 'node-android-edge',
      );

      expect(msg.isAnswer, isTrue);
      expect(msg.isOffer, isFalse);

      final jsonMap = msg.toJson();
      final parsed = SignalingMessage.fromJson(jsonMap);

      expect(parsed.type, 'answer');
      expect(parsed.sdp, msg.sdp);
      expect(parsed.senderId, 'node-android-edge');
    });

    test('candidate message serializes candidate map correctly', () {
      final candidateData = {
        'candidate':
            'candidate:1 1 UDP 2130706431 192.168.1.100 50000 typ host',
        'sdpMid': '0',
        'sdpMLineIndex': 0,
      };

      final msg = SignalingMessage.candidate(
        candidate: candidateData,
        senderId: 'peer-1',
      );

      expect(msg.isCandidate, isTrue);
      expect(msg.candidate?['candidate'], contains('typ host'));

      final jsonStr = msg.toJsonString();
      final parsed = SignalingMessage.fromJsonString(jsonStr);

      expect(parsed.candidate, equals(candidateData));
      expect(parsed.isCandidate, isTrue);
    });

    test('malformed json throws FormatException', () {
      expect(
        () => SignalingMessage.fromJsonString('{"missing_type": true}'),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => SignalingMessage.fromJsonString('not a json'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
