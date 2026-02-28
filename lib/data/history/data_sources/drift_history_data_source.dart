import 'package:drift/drift.dart';
import 'package:notter/data/history/data_sources/local_history_data_source.dart';
import 'package:notter/data/history/database/app_database.dart';
import 'package:notter/domain/history/models/history_item.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';

/// Implementation of [LocalHistoryDataSource] using Drift/SQLite.
class DriftHistoryDataSource implements LocalHistoryDataSource {
  /// Creates a new instance of [DriftHistoryDataSource].
  const DriftHistoryDataSource(this._db);

  final AppDatabase _db;

  @override
  Future<List<HistoryItem>> getAllHistory() async {
    // 1. Fetch all recordings
    final recordingEntities = await _db.select(_db.recordingsTable).get();

    // 2. Fetch all analysis results
    final resultsEntities = await _db.select(_db.analysisResultsTable).get();

    // 3. Group results by recordingId
    final resultsMap = <String, List<AnalysisResult>>{};
    for (final entity in resultsEntities) {
      final type = AnalysisType.values.firstWhere(
        (e) => e.name == entity.type,
      );
      final result = AnalysisResult(type: type, content: entity.content);

      resultsMap.putIfAbsent(entity.recordingId, () => []).add(result);
    }

    // 4. Map to domain objects
    final historyItems = recordingEntities.map((entity) {
      return HistoryItem(
        id: entity.id,
        filePath: entity.filePath,
        startTime: entity.startTime,
        endTime: entity.endTime,
        duration: entity.durationMillis != null
            ? Duration(milliseconds: entity.durationMillis!)
            : null,
        results: resultsMap[entity.id] ?? [],
      );
    }).toList();

    // 5. Sort newest first
    return historyItems..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  @override
  Future<void> saveHistoryItem(HistoryItem item) async {
    await _db.transaction(() async {
      // 1. Insert or update the recording
      await _db
          .into(_db.recordingsTable)
          .insertOnConflictUpdate(
            RecordingsTableCompanion(
              id: Value(item.id),
              filePath: Value(item.filePath),
              startTime: Value(item.startTime),
              endTime: Value(item.endTime),
              durationMillis: Value(item.duration?.inMilliseconds),
            ),
          );

      // 2. Delete existing results for this recording to avoid duplicates
      await (_db.delete(
        _db.analysisResultsTable,
      )..where((t) => t.recordingId.equals(item.id))).go();

      // 3. Insert new results
      if (item.results.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.analysisResultsTable,
            item.results.map((r) {
              return AnalysisResultsTableCompanion.insert(
                recordingId: item.id,
                type: r.type.name,
                content: r.content,
              );
            }).toList(),
          );
        });
      }
    });
  }

  @override
  Future<void> deleteHistoryItem(String id) async {
    await _db.transaction(() async {
      // 1. Delete associated results
      await (_db.delete(
        _db.analysisResultsTable,
      )..where((t) => t.recordingId.equals(id))).go();

      // 2. Delete the recording
      await (_db.delete(
        _db.recordingsTable,
      )..where((t) => t.id.equals(id))).go();
    });
  }
}
