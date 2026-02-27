import 'package:freezed_annotation/freezed_annotation.dart';

part 'audio_recording.freezed.dart';
part 'audio_recording.g.dart';

@freezed
abstract class AudioRecording with _$AudioRecording {
  const factory AudioRecording({
    required String id,
    required String filePath,
    required DateTime startTime,
    DateTime? endTime,
    @Default(false) bool isTranscribed,
    String? transcript,
    Duration? duration,
  }) = _AudioRecording;

  factory AudioRecording.fromJson(Map<String, dynamic> json) =>
      _$AudioRecordingFromJson(json);
}
