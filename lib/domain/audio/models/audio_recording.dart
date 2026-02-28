import 'package:freezed_annotation/freezed_annotation.dart';

part 'audio_recording.freezed.dart';
part 'audio_recording.g.dart';

/// Represents an audio recording.
@freezed
abstract class AudioRecording with _$AudioRecording {
  /// Creates a new instance of [AudioRecording].
  const factory AudioRecording({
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
  }) = _AudioRecording;

  /// Creates a new instance of [AudioRecording] from a JSON object.
  factory AudioRecording.fromJson(Map<String, dynamic> json) =>
      _$AudioRecordingFromJson(json);
}
