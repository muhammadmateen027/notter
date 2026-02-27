import 'package:notter/domain/audio/models/audio_recording.dart';

abstract class AudioRepository {
  Future<void> startRecording();
  Future<AudioRecording?> stopRecording();
  Future<List<AudioRecording>> getRecordings();
  Future<void> deleteRecording(String filePath);
}
