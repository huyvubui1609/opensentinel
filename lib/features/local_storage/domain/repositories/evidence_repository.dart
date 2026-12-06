import '../entities/audit_event.dart';
import '../entities/evidence_log.dart';
import '../entities/trusted_node.dart';

/// Contract for local persistent evidence, trusted nodes, and security audit logs (Task 3.3).
abstract class IStorageRepository {
  // Reactive Streams for Real-time Desktop UI (Drift select().watch())
  Stream<List<EvidenceLog>> watchEvidenceLogs({int limit = 100});
  Stream<List<TrustedNode>> watchTrustedNodes();
  Stream<List<AuditEvent>> watchAuditEvents({int limit = 100});

  // Evidence Logs
  Future<void> saveEvidence(EvidenceLog log);
  Future<List<EvidenceLog>> getIncidentHistory({
    int limit = 50,
    int offset = 0,
  });
  Future<void> deleteEvidence(String incidentId);

  // Trusted Nodes
  Future<void> saveTrustedNode(TrustedNode node);
  Future<List<TrustedNode>> getTrustedNodes();
  Future<TrustedNode?> getTrustedNode(String id);
  Future<void> deleteTrustedNode(String id);

  // Audit Events
  Future<void> recordAuditEvent(AuditEvent event);
  Future<List<AuditEvent>> getAuditEvents({int limit = 100});
}

typedef EvidenceRepository = IStorageRepository;
