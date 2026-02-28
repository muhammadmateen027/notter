import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

/// Local data source for audio recording using the 'record' package.
class AudioLocalDataSource {
  /// Creates a new instance of [AudioLocalDataSource].
  AudioLocalDataSource();

  AudioRecorder? _audioRecorder;

  /// Starts recording audio to the specified [path].
  Future<void> startRecordingWithRawPath(String path) async {
    try {
      // Re-initialize to ensure clean state
      if (_audioRecorder != null) {
        await _audioRecorder!.dispose();
      }
      _audioRecorder = AudioRecorder();

      // Use explicit high-compatibility config for background sessions
      await _audioRecorder!.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );
    } catch (e) {
      throw Exception('Failed to start recorder: $e');
    }
  }

  /// Stops the current recording and returns the path to the recorded file.
  Future<String?> stopRecording() async {
    if (_audioRecorder == null) return null;

    final path = await _audioRecorder!.stop();
    await _audioRecorder!.dispose();
    _audioRecorder = null;
    debugPrint('[Recorder] Stopped. File: $path');
    if (path != null) {
      final file = File(path);
      if (file.existsSync()) {
        debugPrint('[Recorder] File size: ${file.lengthSync()} bytes');
      } else {
        debugPrint('[Recorder] File does NOT exist at stop!');
      }
    }
    return path;
  }
}
