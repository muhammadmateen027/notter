import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';

part 'recorder_event.dart';
part 'recorder_state.dart';

class RecorderBloc extends Bloc<RecorderEvent, RecorderState> {
  RecorderBloc({
    required AudioRepository audioRepository,
  }) : _audioRepository = audioRepository,
       super(const RecorderState()) {
    on<RecorderStarted>(_onRecorderStarted);
    on<RecorderStopped>(_onRecorderStopped);
  }

  final AudioRepository _audioRepository;

  Future<void> _onRecorderStarted(
    RecorderStarted event,
    Emitter<RecorderState> emit,
  ) async {
    try {
      emit(state.copyWith(status: RecorderStatus.recording));
      await _audioRepository.startRecording();
    } catch (e) {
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
      if (recording != null) {
        emit(
          state.copyWith(
            status: RecorderStatus.success,
            lastRecording: recording,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: RecorderStatus.failure,
            errorMessage: 'Failed to save recording',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: RecorderStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
