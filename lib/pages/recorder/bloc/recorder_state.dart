part of 'recorder_bloc.dart';

enum RecorderStatus { initial, recording, transcribing, success, failure }

class RecorderState extends Equatable {
  const RecorderState({
    this.status = RecorderStatus.initial,
    this.lastRecording,
    this.transcript,
    this.errorMessage,
  });

  final RecorderStatus status;
  final AudioRecording? lastRecording;
  final String? transcript;
  final String? errorMessage;

  RecorderState copyWith({
    RecorderStatus? status,
    AudioRecording? lastRecording,
    String? transcript,
    String? errorMessage,
    bool clearTranscript = false,
  }) {
    return RecorderState(
      status: status ?? this.status,
      lastRecording: lastRecording ?? this.lastRecording,
      transcript: clearTranscript ? null : (transcript ?? this.transcript),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, lastRecording, transcript, errorMessage];
}
