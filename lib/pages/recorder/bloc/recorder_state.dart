part of 'recorder_bloc.dart';

enum RecorderStatus { initial, recording, stopped, sending, success, failure }

class RecorderState extends Equatable {
  const RecorderState({
    this.status = RecorderStatus.initial,
    this.lastRecording,
    this.selectedTypes = const {AnalysisType.transcript},
    this.results = const [],
    this.errorMessage,
  });

  final RecorderStatus status;
  final AudioRecording? lastRecording;
  final Set<AnalysisType> selectedTypes;
  final List<AnalysisResult> results;
  final String? errorMessage;

  bool get canSend =>
      status == RecorderStatus.stopped && selectedTypes.isNotEmpty;

  RecorderState copyWith({
    RecorderStatus? status,
    AudioRecording? lastRecording,
    Set<AnalysisType>? selectedTypes,
    List<AnalysisResult>? results,
    String? errorMessage,
    bool clearResults = false,
    bool clearError = false,
  }) {
    return RecorderState(
      status: status ?? this.status,
      lastRecording: lastRecording ?? this.lastRecording,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      results: clearResults ? [] : (results ?? this.results),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    lastRecording,
    selectedTypes,
    results,
    errorMessage,
  ];
}
