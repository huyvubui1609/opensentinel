import 'package:equatable/equatable.dart';

enum ActuatorType { torch, cameraSwitch, siren, zoom }

/// Domain entity representing a hardware actuator command sent to an Edge Node (NFR-06).
class ActuatorCommand extends Equatable {
  final String targetNodeId;
  final ActuatorType type;
  final dynamic payload;
  final DateTime issuedAt;

  const ActuatorCommand({
    required this.targetNodeId,
    required this.type,
    this.payload,
    required this.issuedAt,
  });

  @override
  List<Object?> get props => [targetNodeId, type, payload, issuedAt];
}
