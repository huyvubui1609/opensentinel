import 'package:equatable/equatable.dart';

/// Domain entity representing local incident evidence (NFR-06).
class EvidenceLog extends Equatable {
  final String incidentId;
  final String nodeId;
  final DateTime timestamp;
  final String filePath;
  final String eventType;
  final Map<String, dynamic> metadata;

  const EvidenceLog({
    required this.incidentId,
    required this.nodeId,
    required this.timestamp,
    required this.filePath,
    required this.eventType,
    this.metadata = const {},
  });

  @override
  List<Object?> get props => [
        incidentId,
        nodeId,
        timestamp,
        filePath,
        eventType,
        metadata,
      ];
}
