import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:notter/data/history/database/history_schema.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

part 'app_database.g.dart';

/// The main database class using Drift/SQLite for local storage.
@DriftDatabase(tables: [RecordingsTable, AnalysisResultsTable])
class AppDatabase extends _$AppDatabase {
  /// Creates a [AppDatabase] instance.
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Convenience methods are defined in the data source class instead of here
  // to keep the database purely as a schema definition.
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'notter_history.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
