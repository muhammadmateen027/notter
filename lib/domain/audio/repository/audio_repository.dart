import 'package:notter/domain/audio/models/audio_recording.dart';

/// Repository for managing audio recordings.
abstract class AudioRepository {
  /// Starts a new audio recording.
  Future<void> startRecording();

  /// Stops the current audio recording and returns it.
  Future<AudioRecording?> stopRecording();

  /// Retrieves a list of all audio recordings.
  Future<List<AudioRecording>> getRecordings();

  /// Deletes an audio recording by its file path.
  Future<void> deleteRecording(String filePath);
}
