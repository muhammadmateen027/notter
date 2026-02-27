part of 'recorder_bloc.dart';

enum RecorderStatus { initial, recording, success, failure }

class RecorderState extends Equatable {
  const RecorderState({
    this.status = RecorderStatus.initial,
    this.lastRecording,
    this.errorMessage,
  });

  final RecorderStatus status;
  final AudioRecording? lastRecording;
  final String? errorMessage;

  RecorderState copyWith({
    RecorderStatus? status,
    AudioRecording? lastRecording,
    String? errorMessage,
  }) {
    return RecorderState(
      status: status ?? this.status,
      lastRecording: lastRecording ?? this.lastRecording,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, lastRecording, errorMessage];
}
