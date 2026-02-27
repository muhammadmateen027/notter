import 'package:record/record.dart';

class AudioLocalDataSource {
  AudioLocalDataSource({AudioRecorder? audioRecorder})
    : _audioRecorder = audioRecorder ?? AudioRecorder();

  final AudioRecorder _audioRecorder;

  Future<void> startRecordingWithRawPath(String path) async {
    // Rely on permissions from the main isolate to avoid background
    // channel issues
    await _audioRecorder.start(
      const RecordConfig(),
      path: path,
    );
  }

  Future<String?> stopRecording() async {
    return _audioRecorder.stop();
  }
}
