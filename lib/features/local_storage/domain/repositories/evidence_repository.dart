import '../entities/evidence_log.dart';

/// Contract for SQLite Evidence Database & Local MP4 Recording (NFR-06).
abstract class IStorageRepository {
  Future<void> saveEvidence(EvidenceLog log);
  Future<List<EvidenceLog>> getIncidentHistory({
    int limit = 50,
    int offset = 0,
  });
  Future<void> deleteEvidence(String incidentId);
}

typedef EvidenceRepository = IStorageRepository;
