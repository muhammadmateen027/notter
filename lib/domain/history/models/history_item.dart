import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';

part 'history_item.freezed.dart';
part 'history_item.g.dart';

/// Represents a history item, combining an audio recording with its results.
@freezed
abstract class HistoryItem with _$HistoryItem {
  /// Creates a new instance of [HistoryItem].
  const factory HistoryItem({
    /// Unique identifier.
    required String id,

    /// Path to the audio file.
    required String filePath,

    /// When the recording started.
    required DateTime startTime,

    /// When the recording ended.
    DateTime? endTime,

    /// The duration of the recording.
    Duration? duration,

    /// The results of AI analyses performed on the recording.
    @Default([]) List<AnalysisResult> results,
  }) = _HistoryItem;

  /// Creates a new instance of [HistoryItem] from a JSON object.
  factory HistoryItem.fromJson(Map<String, dynamic> json) =>
      _$HistoryItemFromJson(json);
}
