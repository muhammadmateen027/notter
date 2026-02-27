import 'package:record/record.dart';

class AudioLocalDataSource {
  AudioLocalDataSource({AudioRecorder? audioRecorder})
    : _audioRecorder = audioRecorder ?? AudioRecorder();

  final AudioRecorder _audioRecorder;

  Future<void> startRecordingWithRawPath(String path) async {
    try {
      // Use explicit high-compatibility config for background sessions
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );
    } catch (e) {
      throw Exception('Failed to start recorder: $e');
    }
  }

  Future<String?> stopRecording() async {
    return _audioRecorder.stop();
  }
}
