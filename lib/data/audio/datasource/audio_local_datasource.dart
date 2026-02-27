import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioLocalDataSource {
  AudioLocalDataSource({AudioRecorder? audioRecorder})
    : _audioRecorder = audioRecorder ?? AudioRecorder();

  final AudioRecorder _audioRecorder;

  Future<void> startRecording(String fileName) async {
    if (await _audioRecorder.hasPermission()) {
      final Directory docDir = await getApplicationDocumentsDirectory();
      final String path = '${docDir.path}/$fileName.m4a';

      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
    } else {
      throw Exception('Microphone permission not granted');
    }
  }

  Future<String?> stopRecording() async {
    return await _audioRecorder.stop();
  }
}
