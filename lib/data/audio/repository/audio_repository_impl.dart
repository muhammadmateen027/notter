import 'package:notter/data/audio/datasource/audio_local_datasource.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:uuid/uuid.dart';

class AudioRepositoryImpl implements AudioRepository {
  AudioRepositoryImpl({
    required AudioLocalDataSource dataSource,
    Uuid? uuid,
  }) : _dataSource = dataSource,
       _uuid = uuid ?? const Uuid();

  final AudioLocalDataSource _dataSource;
  final Uuid _uuid;

  AudioRecording? _currentRecording;
  final List<AudioRecording> _recordings =
      []; // Temporary in-memory storage for now

  @override
  Future<void> startRecording() async {
    final String id = _uuid.v4();
    final fileName = 'recording_$id';

    await _dataSource.startRecording(fileName);

    _currentRecording = AudioRecording(
      id: id,
      filePath: '', // Will be updated on stop
      startTime: DateTime.now(),
    );
  }

  @override
  Future<AudioRecording?> stopRecording() async {
    final filePath = await _dataSource.stopRecording();

    if (filePath != null && _currentRecording != null) {
      final endTime = DateTime.now();
      final duration = endTime.difference(_currentRecording!.startTime);

      final completedRecording = _currentRecording!.copyWith(
        filePath: filePath,
        endTime: endTime,
        duration: duration,
      );

      _recordings.add(completedRecording);
      _currentRecording = null;

      return completedRecording;
    }
    return null;
  }

  @override
  Future<List<AudioRecording>> getRecordings() async {
    return _recordings;
  }

  @override
  Future<void> deleteRecording(String id) async {
    final recordIndex = _recordings.indexWhere((r) => r.id == id);
    if (recordIndex != -1) {
      // TODO: Delete actual file from device storage
      _recordings.removeAt(recordIndex);
    }
  }
}
