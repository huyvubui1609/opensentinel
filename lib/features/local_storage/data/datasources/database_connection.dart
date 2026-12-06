import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Multiplatform connection factory for Drift Database using drift_flutter
/// (Official modern Drift runtime for Windows, Android, macOS, Linux, and Web).
QueryExecutor constructDbConnection({String dbName = 'opensentinel_v1'}) {
  return driftDatabase(name: dbName);
}
