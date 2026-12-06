import 'dart:io';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/audit_event.dart';
import '../../domain/entities/evidence_log.dart';
import '../../domain/entities/trusted_node.dart';
import '../../domain/repositories/evidence_repository.dart';
import '../datasources/app_database.dart';
import '../mappers/storage_mapper.dart';

/// Type-safe Reactive Repository backed by Drift ORM (Task 3.3 ADR).
@LazySingleton(as: IStorageRepository)
class DriftEvidenceRepositoryImpl implements IStorageRepository {
  final AppDatabase _db;

  DriftEvidenceRepositoryImpl(this._db);

  // --- Reactive Streams (select().watch()) for Real-time Desktop UI ---

  @override
  Stream<List<EvidenceLog>> watchEvidenceLogs({int limit = 100}) {
    final query = _db.select(_db.evidenceLogs)
      ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
      ..limit(limit);
    return query
        .watch()
        .map((rows) => rows.map(StorageMapper.toDomainEvidenceLog).toList());
  }

  @override
  Stream<List<TrustedNode>> watchTrustedNodes() {
    final query = _db.select(_db.trustedNodes)
      ..orderBy([(t) => OrderingTerm.desc(t.lastSeenAt)]);
    return query
        .watch()
        .map((rows) => rows.map(StorageMapper.toDomainTrustedNode).toList());
  }

  @override
  Stream<List<AuditEvent>> watchAuditEvents({int limit = 100}) {
    final query = _db.select(_db.auditEvents)
      ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
      ..limit(limit);
    return query
        .watch()
        .map((rows) => rows.map(StorageMapper.toDomainAuditEvent).toList());
  }

  // --- Evidence Logs CRUD ---

  @override
  Future<void> saveEvidence(EvidenceLog log) async {
    await _db
        .into(_db.evidenceLogs)
        .insertOnConflictUpdate(StorageMapper.toCompanionEvidenceLog(log));
  }

  @override
  Future<List<EvidenceLog>> getIncidentHistory({
    int limit = 50,
    int offset = 0,
  }) async {
    final query = _db.select(_db.evidenceLogs)
      ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
      ..limit(limit, offset: offset);
    final rows = await query.get();
    return rows.map(StorageMapper.toDomainEvidenceLog).toList();
  }

  @override
  Future<void> deleteEvidence(String incidentId) async {
    final query = _db.select(_db.evidenceLogs)
      ..where((t) => t.id.equals(incidentId));
    final existing = await query.getSingleOrNull();
    if (existing != null) {
      try {
        final file = File(existing.filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // shortcut: Physical evidence deletion failures are non-fatal, upgrade if strict filesystem auditing is required
      }
    }
    await (_db.delete(_db.evidenceLogs)..where((t) => t.id.equals(incidentId)))
        .go();
  }

  // --- Trusted Nodes CRUD ---

  @override
  Future<void> saveTrustedNode(TrustedNode node) async {
    await _db
        .into(_db.trustedNodes)
        .insertOnConflictUpdate(StorageMapper.toCompanionTrustedNode(node));
  }

  @override
  Future<List<TrustedNode>> getTrustedNodes() async {
    final query = _db.select(_db.trustedNodes)
      ..orderBy([(t) => OrderingTerm.desc(t.lastSeenAt)]);
    final rows = await query.get();
    return rows.map(StorageMapper.toDomainTrustedNode).toList();
  }

  @override
  Future<TrustedNode?> getTrustedNode(String id) async {
    final query = _db.select(_db.trustedNodes)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? StorageMapper.toDomainTrustedNode(row) : null;
  }

  @override
  Future<void> deleteTrustedNode(String id) async {
    await (_db.delete(_db.trustedNodes)..where((t) => t.id.equals(id))).go();
  }

  // --- Audit Events ---

  @override
  Future<void> recordAuditEvent(AuditEvent event) async {
    await _db
        .into(_db.auditEvents)
        .insertOnConflictUpdate(StorageMapper.toCompanionAuditEvent(event));
  }

  @override
  Future<List<AuditEvent>> getAuditEvents({int limit = 100}) async {
    final query = _db.select(_db.auditEvents)
      ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
      ..limit(limit);
    final rows = await query.get();
    return rows.map(StorageMapper.toDomainAuditEvent).toList();
  }
}
