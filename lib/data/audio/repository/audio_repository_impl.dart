import 'dart:async';
import 'dart:io';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Implementation of [AudioRepository] using [FlutterBackgroundService] for
/// recording in the background.
class AudioRepositoryImpl implements AudioRepository {
  /// Creates a new instance of [AudioRepositoryImpl].
  AudioRepositoryImpl({
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid(),
       _service = FlutterBackgroundService();

  final Uuid _uuid;
  final FlutterBackgroundService _service;

  AudioRecording? _currentRecording;

  @override
  Future<void> startRecording() async {
    final id = _uuid.v4();
    // Start foreground service if not running
    if (!(await _service.isRunning())) {
      await _service.startService();
    }

    final docDir = await getApplicationDocumentsDirectory();
    final fileName = 'recording_$id.wav';
    final filePath = '${docDir.path}/$fileName';

    _currentRecording = AudioRecording(
      id: id,
      filePath: filePath,
      startTime: DateTime.now(),
    );

    // Give service a moment to start before sending event
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _service.invoke('startRecording', {'filePath': filePath});
  }

  @override
  Future<AudioRecording?> stopRecording() async {
    if (_currentRecording == null) {
      return null;
    }

    final completer = Completer<String?>();

    // Listen for the stop event from background service
    StreamSubscription<Map<String, dynamic>?>? subscription;
    subscription = _service.on('recordingStopped').listen((event) {
      final filePath = event?['filePath'] as String?;
      if (!completer.isCompleted) {
        completer.complete(filePath);
      }
      unawaited(subscription?.cancel());
    });

    _service.invoke('stopRecording');

    final filePath = await completer.future;

    if (filePath != null) {
      final endTime = DateTime.now();
      final duration = endTime.difference(_currentRecording!.startTime);

      final completedRecording = _currentRecording!.copyWith(
        filePath: filePath,
        endTime: endTime,
        duration: duration,
      );

      _currentRecording = null;

      return completedRecording;
    }
    return null;
  }

  @override
  Future<List<AudioRecording>> getRecordings() async {
    final docDir = await getApplicationDocumentsDirectory();
    final files = docDir.listSync();

    final recordings = <AudioRecording>[];
    for (final file in files) {
      if (file is File &&
          (file.path.endsWith('.wav') || file.path.endsWith('.m4a'))) {
        final stat = file.statSync();
        recordings.add(
          AudioRecording(
            id: file.path.split('/').last,
            filePath: file.path,
            startTime: stat.modified.isBefore(stat.changed)
                ? stat.modified
                : stat.changed,
            endTime: stat.modified,
          ),
        );
      }
    }

    // Sort by most recent
    recordings.sort((a, b) => b.startTime.compareTo(a.startTime));
    return recordings;
  }

  @override
  Future<void> deleteRecording(String filePath) async {
    final file = File(filePath);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
