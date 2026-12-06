import 'dart:ffi';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/local_storage/data/datasources/app_database.dart';
import 'package:opensentinel/features/local_storage/data/repositories/drift_evidence_repository_impl.dart';
import 'package:opensentinel/features/local_storage/domain/entities/audit_event.dart';
import 'package:opensentinel/features/local_storage/domain/entities/evidence_log.dart';
import 'package:opensentinel/features/local_storage/domain/entities/trusted_node.dart';
import 'package:path/path.dart' as p;

void main() {
  setUpAll(() {
    if (Platform.isWindows) {
      final dllPath = p.join(Directory.current.path, 'sqlite3.dll');
      DynamicLibrary.open(dllPath);
    }
  });

  late AppDatabase db;
  late DriftEvidenceRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftEvidenceRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftEvidenceRepositoryImpl Tests (ADR Drift ORM)', () {
    test('saveEvidence, getIncidentHistory, and deleteEvidence work correctly', () async {
      final log = EvidenceLog(
        id: 'ev-001',
        nodeId: 'node-android-01',
        timestamp: DateTime(2026, 12, 6, 12, 0, 0),
        filePath: 'C:/OpenSentinel/Snapshots/snap_01.png',
        fileSize: 102400,
        mediaType: 'SNAPSHOT',
        sha256Hash: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        isSynced: false,
      );

      // Save
      await repository.saveEvidence(log);

      // Retrieve
      final list = await repository.getIncidentHistory();
      expect(list.length, equals(1));
      expect(list.first.id, equals('ev-001'));
      expect(list.first.nodeId, equals('node-android-01'));
      expect(list.first.mediaType, equals('SNAPSHOT'));
      expect(list.first.fileSize, equals(102400));

      // Delete
      await repository.deleteEvidence('ev-001');
      final afterDelete = await repository.getIncidentHistory();
      expect(afterDelete, isEmpty);
    });

    test('watchEvidenceLogs provides reactive updates on change', () async {
      final stream = repository.watchEvidenceLogs();

      final emissions = <List<EvidenceLog>>[];
      final sub = stream.listen(emissions.add);

      await repository.saveEvidence(
        EvidenceLog(
          id: 'ev-1',
          nodeId: 'node-01',
          timestamp: DateTime.now(),
          filePath: '/path/1.png',
          fileSize: 1000,
          mediaType: 'SNAPSHOT',
          sha256Hash: 'hash1',
        ),
      );

      await pumpEventQueue();

      await repository.saveEvidence(
        EvidenceLog(
          id: 'ev-2',
          nodeId: 'node-02',
          timestamp: DateTime.now().add(const Duration(seconds: 1)),
          filePath: '/path/2.mp4',
          fileSize: 5000,
          mediaType: 'VIDEO',
          sha256Hash: 'hash2',
        ),
      );

      await pumpEventQueue();
      await sub.cancel();

      expect(emissions.isNotEmpty, isTrue);
      expect(emissions.last.length, equals(2));
      expect(emissions.last.first.id, equals('ev-2'));
    });

    test('TrustedNode CRUD and authorization management', () async {
      final node = TrustedNode(
        id: 'node-alpha',
        deviceId: 'dev-001',
        nodeName: 'Front Porch Camera',
        ipAddress: '192.168.1.100',
        role: 'edgeNode',
        lastSeenAt: DateTime(2026, 12, 6, 10, 0, 0),
        isAuthorized: true,
      );

      // Save
      await repository.saveTrustedNode(node);

      // Get by ID
      final retrieved = await repository.getTrustedNode('node-alpha');
      expect(retrieved, isNotNull);
      expect(retrieved!.nodeName, equals('Front Porch Camera'));
      expect(retrieved.isAuthorized, isTrue);

      // List
      final allNodes = await repository.getTrustedNodes();
      expect(allNodes.length, equals(1));

      // Delete
      await repository.deleteTrustedNode('node-alpha');
      final afterDelete = await repository.getTrustedNode('node-alpha');
      expect(afterDelete, isNull);
    });

    test('recordAuditEvent and getAuditEvents log security and system events', () async {
      final event = AuditEvent(
        id: 'audit-001',
        timestamp: DateTime(2026, 12, 6, 14, 30, 0),
        eventType: 'BLE_PROXIMITY_PAIRED',
        severity: 'INFO',
        description: 'Camera paired via BLE proximity at -55 dBm',
        metadataJson: '{"rssi": -55, "distance": 0.8}',
      );

      await repository.recordAuditEvent(event);

      final events = await repository.getAuditEvents();
      expect(events.length, equals(1));
      expect(events.first.eventType, equals('BLE_PROXIMITY_PAIRED'));
      expect(events.first.severity, equals('INFO'));
      expect(events.first.metadataJson, contains('-55'));
    });
  });
}
