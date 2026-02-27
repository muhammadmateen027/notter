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
    on<RecorderTypeToggled>(_onTypeToggled);
    on<RecorderSendRequested>(_onSendRequested);
    on<RecorderReset>(_onReset);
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
        state.copyWith(
          status: RecorderStatus.recording,
          clearResults: true,
          clearError: true,
        ),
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

      // Stop → user manually picks types and taps Send
      emit(
        state.copyWith(
          status: RecorderStatus.stopped,
          lastRecording: recording,
        ),
      );
    } on Object catch (e) {
      emit(
        state.copyWith(
          status: RecorderStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onTypeToggled(
    RecorderTypeToggled event,
    Emitter<RecorderState> emit,
  ) {
    final updated = Set<AnalysisType>.from(state.selectedTypes);
    if (updated.contains(event.type)) {
      updated.remove(event.type);
    } else {
      updated.add(event.type);
    }
    emit(state.copyWith(selectedTypes: updated));
  }

  Future<void> _onSendRequested(
    RecorderSendRequested event,
    Emitter<RecorderState> emit,
  ) async {
    final recording = state.lastRecording;
    if (recording == null || state.selectedTypes.isEmpty) return;

    emit(state.copyWith(status: RecorderStatus.sending, clearResults: true));

    try {
      // Run all selected analyses in parallel
      final results = await Future.wait(
        state.selectedTypes.map(
          (type) => _transcriptionRepository.analyze(recording.filePath, type),
        ),
      );

      emit(
        state.copyWith(
          status: RecorderStatus.success,
          results: results,
          clearError: true,
        ),
      );
    } on TranscriptionException catch (e) {
      emit(
        state.copyWith(
          status: RecorderStatus.stopped,
          errorMessage: 'Analysis failed: ${e.message}',
        ),
      );
    } on Object catch (e) {
      emit(
        state.copyWith(
          status: RecorderStatus.stopped,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onReset(RecorderReset event, Emitter<RecorderState> emit) {
    emit(
      state.copyWith(
        status: RecorderStatus.initial,
        clearResults: true,
        clearError: true,
      ),
    );
  }
}
