import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'migrations.dart';

/// Opens the SQLite file and brings it up to the latest schema.
class AppDatabase {
  /// [path] defaults to the app support directory; tests pass
  /// [inMemoryDatabasePath].
  static Future<Database> open({String? path}) async {
    sqfliteFfiInit();
    final factory = databaseFactoryFfi;
    path ??= await _defaultPath();
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: migrations.length,
        onCreate: (db, version) => migrate(db, 0, version),
        onUpgrade: migrate,
      ),
    );
  }

  /// Runs migrations (oldVersion, newVersion] in one transaction-per-call
  /// (sqflite wraps onCreate/onUpgrade in a transaction).
  static Future<void> migrate(Database db, int from, int to) async {
    for (var i = from; i < to; i++) {
      await db.execute(migrations[i]);
    }
  }

  static Future<String> _defaultPath() async {
    final dir = await getApplicationSupportDirectory();
    await Directory(dir.path).create(recursive: true);
    return p.join(dir.path, 'skimmer.db');
  }
}
