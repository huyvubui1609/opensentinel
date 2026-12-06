import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/utils/app_logger.dart';

/// Multiplatform connection factory for Drift Database (Native FFI for Windows & Android).
LazyDatabase constructDbConnection({String dbName = 'opensentinel_v1.db'}) {
  return LazyDatabase(() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final sentinelDir = Directory(p.join(dbFolder.path, 'OpenSentinel'));
      if (!await sentinelDir.exists()) {
        await sentinelDir.create(recursive: true);
      }
      final file = File(p.join(sentinelDir.path, dbName));
      AppLogger.i('Drift Database location: ${file.path}');
      return NativeDatabase.createInBackground(file);
    } catch (e) {
      AppLogger.w('Failed to get app documents directory for Drift db ($e), falling back to local file.');
      final file = File(p.join(Directory.current.path, dbName));
      return NativeDatabase(file);
    }
  });
}
