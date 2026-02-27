import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:permission_handler/permission_handler.dart';

part 'recorder_event.dart';
part 'recorder_state.dart';

class RecorderBloc extends Bloc<RecorderEvent, RecorderState> {
  RecorderBloc({
    required AudioRepository audioRepository,
    required TranscriptionRepository transcriptionRepository,
  }) : _audioRepository = audioRepository,
       _transcriptionRepository = transcriptionRepository,
       super(const RecorderState()) {
    on<RecorderStarted>(_onRecorderStarted);
    on<RecorderStopped>(_onRecorderStopped);
  }

  final AudioRepository _audioRepository;
  final TranscriptionRepository _transcriptionRepository;

  Future<void> _onRecorderStarted(
    RecorderStarted event,
    Emitter<RecorderState> emit,
  ) async {
    try {
      final micStatus = await Permission.microphone.request();
      if (!micStatus.isGranted) {
        emit(
          state.copyWith(
            status: RecorderStatus.failure,
            errorMessage: 'Microphone permission denied',
          ),
        );
        return;
      }

      // Needed for Foreground Service notification on Android 13+
      await Permission.notification.request();

      emit(
        state.copyWith(status: RecorderStatus.recording, clearTranscript: true),
      );
      await _audioRepository.startRecording();
    } on Object catch (e) {
      emit(
        state.copyWith(
          status: RecorderStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onRecorderStopped(
    RecorderStopped event,
    Emitter<RecorderState> emit,
  ) async {
    try {
      final recording = await _audioRepository.stopRecording();

      if (recording == null) {
        emit(
          state.copyWith(
            status: RecorderStatus.failure,
            errorMessage: 'Failed to save recording',
          ),
        );
        return;
      }

      // Show transcribing status while we process with Gemini
      emit(
        state.copyWith(
          status: RecorderStatus.transcribing,
          lastRecording: recording,
        ),
      );

      try {
        final transcript = await _transcriptionRepository.transcribe(
          recording.filePath,
        );
        emit(
          state.copyWith(
            status: RecorderStatus.success,
            transcript: transcript,
          ),
        );
      } on TranscriptionException catch (e) {
        // Transcription failed but the file was saved — don't lose the recording
        emit(
          state.copyWith(
            status: RecorderStatus.success,
            errorMessage: 'Transcription failed: ${e.message}',
          ),
        );
      }
    } on Object catch (e) {
      emit(
        state.copyWith(
          status: RecorderStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
