import 'package:drift/drift.dart';

import '../../domain/entities/audit_event.dart';
import '../../domain/entities/evidence_log.dart';
import '../../domain/entities/trusted_node.dart';
import '../datasources/app_database.dart';

/// Clean Mapper between Drift Generated Models and Domain Entities (Task 3.3 ADR).
class StorageMapper {
  StorageMapper._();

  // --- TrustedNode Mappings ---

  static TrustedNode toDomainTrustedNode(TrustedNodeData data) {
    return TrustedNode(
      id: data.id,
      deviceId: data.deviceId,
      nodeName: data.nodeName,
      ipAddress: data.ipAddress,
      role: data.role,
      lastSeenAt: data.lastSeenAt,
      isAuthorized: data.isAuthorized,
    );
  }

  static TrustedNodesCompanion toCompanionTrustedNode(TrustedNode entity) {
    return TrustedNodesCompanion(
      id: Value(entity.id),
      deviceId: Value(entity.deviceId),
      nodeName: Value(entity.nodeName),
      ipAddress: Value(entity.ipAddress),
      role: Value(entity.role),
      lastSeenAt: Value(entity.lastSeenAt),
      isAuthorized: Value(entity.isAuthorized),
    );
  }

  // --- EvidenceLog Mappings ---

  static EvidenceLog toDomainEvidenceLog(EvidenceLogData data) {
    return EvidenceLog(
      id: data.id,
      nodeId: data.nodeId,
      timestamp: data.timestamp,
      filePath: data.filePath,
      fileSize: data.fileSize,
      mediaType: data.mediaType,
      sha256Hash: data.sha256Hash,
      isSynced: data.isSynced,
    );
  }

  static EvidenceLogsCompanion toCompanionEvidenceLog(EvidenceLog entity) {
    return EvidenceLogsCompanion(
      id: Value(entity.id),
      nodeId: Value(entity.nodeId),
      timestamp: Value(entity.timestamp),
      filePath: Value(entity.filePath),
      fileSize: Value(entity.fileSize),
      mediaType: Value(entity.mediaType),
      sha256Hash: Value(entity.sha256Hash),
      isSynced: Value(entity.isSynced),
    );
  }

  // --- AuditEvent Mappings ---

  static AuditEvent toDomainAuditEvent(AuditEventData data) {
    return AuditEvent(
      id: data.id,
      timestamp: data.timestamp,
      eventType: data.eventType,
      severity: data.severity,
      description: data.description,
      metadataJson: data.metadataJson,
    );
  }

  static AuditEventsCompanion toCompanionAuditEvent(AuditEvent entity) {
    return AuditEventsCompanion(
      id: Value(entity.id),
      timestamp: Value(entity.timestamp),
      eventType: Value(entity.eventType),
      severity: Value(entity.severity),
      description: Value(entity.description),
      metadataJson: Value(entity.metadataJson),
    );
  }
}
