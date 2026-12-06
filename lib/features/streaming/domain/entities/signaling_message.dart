import 'dart:convert';
import 'package:equatable/equatable.dart';

/// DTO and entity for P2P WebRTC Local Signaling (NFR-04).
class SignalingMessage extends Equatable {
  final String type;
  final String? sdp;
  final Map<String, dynamic>? candidate;
  final String? senderId;
  final String? targetId;
  final int? timestamp;

  const SignalingMessage({
    required this.type,
    this.sdp,
    this.candidate,
    this.senderId,
    this.targetId,
    this.timestamp,
  });

  bool get isOffer => type == 'offer';
  bool get isAnswer => type == 'answer';
  bool get isCandidate => type == 'candidate';
  bool get isBye => type == 'bye';

  factory SignalingMessage.offer({
    required String sdp,
    String? senderId,
    String? targetId,
  }) => SignalingMessage(
    type: 'offer',
    sdp: sdp,
    senderId: senderId,
    targetId: targetId,
    timestamp: DateTime.now().millisecondsSinceEpoch,
  );

  factory SignalingMessage.answer({
    required String sdp,
    String? senderId,
    String? targetId,
  }) => SignalingMessage(
    type: 'answer',
    sdp: sdp,
    senderId: senderId,
    targetId: targetId,
    timestamp: DateTime.now().millisecondsSinceEpoch,
  );

  factory SignalingMessage.candidate({
    required Map<String, dynamic> candidate,
    String? senderId,
    String? targetId,
  }) => SignalingMessage(
    type: 'candidate',
    candidate: candidate,
    senderId: senderId,
    targetId: targetId,
    timestamp: DateTime.now().millisecondsSinceEpoch,
  );

  factory SignalingMessage.bye({String? senderId, String? targetId}) =>
      SignalingMessage(
        type: 'bye',
        senderId: senderId,
        targetId: targetId,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

  factory SignalingMessage.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    if (type == null || type.isEmpty) {
      throw const FormatException(
        'SignalingMessage missing required "type" field',
      );
    }

    return SignalingMessage(
      type: type,
      sdp: json['sdp'] as String?,
      candidate: json['candidate'] != null
          ? Map<String, dynamic>.from(json['candidate'] as Map)
          : null,
      senderId: json['senderId'] as String?,
      targetId: json['targetId'] as String?,
      timestamp: json['timestamp'] as int?,
    );
  }

  factory SignalingMessage.fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected JSON object for SignalingMessage');
    }
    return SignalingMessage.fromJson(decoded);
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      if (sdp != null) 'sdp': sdp,
      if (candidate != null) 'candidate': candidate,
      if (senderId != null) 'senderId': senderId,
      if (targetId != null) 'targetId': targetId,
      if (timestamp != null) 'timestamp': timestamp,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  @override
  List<Object?> get props => [
    type,
    sdp,
    candidate,
    senderId,
    targetId,
    timestamp,
  ];
}
