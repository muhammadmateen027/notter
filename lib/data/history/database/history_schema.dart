import 'package:drift/drift.dart';

/// Drift table definition for storing audio recordings.
@DataClassName('RecordingEntity')
class RecordingsTable extends Table {
  /// Unique identifier for the recording.
  TextColumn get id => text()();

  /// Path to the audio file on disk.
  TextColumn get filePath => text()();

  /// When the recording started.
  DateTimeColumn get startTime => dateTime()();

  /// When the recording ended.
  DateTimeColumn get endTime => dateTime().nullable()();

  /// Duration of the recording in milliseconds.
  IntColumn get durationMillis => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table definition for storing AI analysis results.
@DataClassName('AnalysisResultEntity')
class AnalysisResultsTable extends Table {
  /// Unique identifier (auto-increment).
  IntColumn get id => integer().autoIncrement()();

  /// Reference to the recording this analysis belongs to.
  TextColumn get recordingId => text().references(RecordingsTable, #id)();

  /// The type of analysis (as an enum string).
  TextColumn get type => text()(); // Stores the enum name

  /// The actual content of the analysis.
  TextColumn get content => text()();
}
