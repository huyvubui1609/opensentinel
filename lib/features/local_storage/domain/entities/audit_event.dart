import 'package:equatable/equatable.dart';

/// Domain Entity representing a security or operational event (Task 3.3).
class AuditEvent extends Equatable {
  final String id;
  final DateTime timestamp;
  final String eventType; // 'CONNECTED' | 'DISCONNECTED' | 'SIREN_TRIGGERED' | 'BATTERY_LOW' | 'MOTION_DETECTED'
  final String severity;  // 'INFO' | 'WARNING' | 'CRITICAL'
  final String description;
  final String? metadataJson;

  const AuditEvent({
    required this.id,
    required this.timestamp,
    required this.eventType,
    this.severity = 'INFO',
    required this.description,
    this.metadataJson,
  });

  // Backward compatibility
  String get details => description;
  String? get nodeId => null;

  AuditEvent copyWith({
    String? id,
    DateTime? timestamp,
    String? eventType,
    String? severity,
    String? description,
    String? metadataJson,
  }) {
    return AuditEvent(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      eventType: eventType ?? this.eventType,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      metadataJson: metadataJson ?? this.metadataJson,
    );
  }

  @override
  List<Object?> get props => [
    id,
    timestamp,
    eventType,
    severity,
    description,
    metadataJson,
  ];
}
