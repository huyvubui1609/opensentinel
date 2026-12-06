import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import 'database_connection.dart';

part 'app_database.g.dart';

/// Table representing trusted and authenticated camera edge nodes (Task 3.1 & 3.3).
@DataClassName('TrustedNodeData')
class TrustedNodes extends Table {
  TextColumn get id => text()();
  TextColumn get deviceId => text()();
  TextColumn get nodeName => text()();
  TextColumn get ipAddress => text().nullable()();
  TextColumn get role => text().withDefault(const Constant('edgeNode'))();
  DateTimeColumn get lastSeenAt => dateTime()();
  BoolColumn get isAuthorized => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table representing captured MP4 recordings and PNG snapshots (Task 3.2 & 3.3).
@DataClassName('EvidenceLogData')
class EvidenceLogs extends Table {
  TextColumn get id => text()();
  TextColumn get nodeId => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get filePath => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  TextColumn get mediaType => text()(); // 'SNAPSHOT' | 'VIDEO'
  TextColumn get sha256Hash => text().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table representing security and operational audit logs (Task 3.3).
@DataClassName('AuditEventData')
class AuditEvents extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get eventType => text()();
  TextColumn get severity => text().withDefault(const Constant('INFO'))();
  TextColumn get description => text()();
  TextColumn get metadataJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Type-safe Reactive Local Database Engine powered by Drift ORM (Task 3.3 ADR).
@lazySingleton
@DriftDatabase(tables: [TrustedNodes, EvidenceLogs, AuditEvents])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(constructDbConnection());

  /// Constructor for in-memory testing or custom executors.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}
