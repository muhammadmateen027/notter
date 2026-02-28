import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/history/models/history_item.dart';
import 'package:notter/domain/history/repository/history_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:permission_handler/permission_handler.dart';

part 'recorder_event.dart';
part 'recorder_state.dart';

/// BLoC that manages the recording and analysis process.
class RecorderBloc extends Bloc<RecorderEvent, RecorderState> {
  /// Creates a new instance of [RecorderBloc].
  RecorderBloc({
    required AudioRepository audioRepository,
    required TranscriptionRepository transcriptionRepository,
    required HistoryRepository historyRepository,
  }) : _audioRepository = audioRepository,
       _transcriptionRepository = transcriptionRepository,
       _historyRepository = historyRepository,
       super(const RecorderState()) {
    on<RecorderStarted>(_onRecorderStarted);
    on<RecorderStopped>(_onRecorderStopped);
    on<RecorderTypeToggled>(_onTypeToggled);
    on<RecorderSendRequested>(_onSendRequested);
    on<RecorderReset>(_onReset);
  }

  final AudioRepository _audioRepository;
  final TranscriptionRepository _transcriptionRepository;
  final HistoryRepository _historyRepository;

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
            errorMessage: 'microphonePermissionDenied',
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
            errorMessage: 'failedToSaveRecording',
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
    if (recording == null || state.selectedTypes.isEmpty) {
      return;
    }

    emit(state.copyWith(status: RecorderStatus.sending, clearResults: true));

    try {
      // Run all selected analyses. We wrap each in a try-catch so that
      // if one fails (e.g. Gemini for Notes), we still get the others (e.g. Cactus transcript).
      final results = <AnalysisResult>[];
      for (final type in state.selectedTypes) {
        try {
          final result = await _transcriptionRepository.analyze(
            recording.filePath,
            type,
          );
          results.add(result);
        } catch (e) {
          log('[RecorderBloc] Analysis failed for $type: $e');
          // We provide a failure result for this specific type
          results.add(
            AnalysisResult(
              type: type,
              content: 'Analysis failed for ${type.name}: $e',
            ),
          );
        }
      }

      // Save to history before broadcasting success
      final historyItem = HistoryItem(
        id: recording.id,
        filePath: recording.filePath,
        startTime: recording.startTime,
        endTime: recording.endTime,
        duration: recording.duration,
        results: results,
      );
      try {
        await _historyRepository.saveHistoryItem(historyItem);
      } catch (e) {
        // Log the error but don't fail the whole operation
        log('[RecorderBloc] Failed to save history item: $e');
      }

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
