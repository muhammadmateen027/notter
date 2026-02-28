part of 'recorder_bloc.dart';

/// Status of the recording process.
enum RecorderStatus {
  /// Initial state, ready to record.
  initial,

  /// Currently recording audio.
  recording,

  /// Recording stopped, waiting for analysis selection.
  stopped,

  /// Analysis is being performed.
  sending,

  /// Analysis completed successfully.
  success,

  /// An error occurred during recording or analysis.
  failure,
}

/// Represents the state of the recorder.
class RecorderState extends Equatable {
  /// Creates a new instance of [RecorderState].
  const RecorderState({
    this.status = RecorderStatus.initial,
    this.lastRecording,
    this.selectedTypes = const {AnalysisType.transcript},
    this.results = const [],
    this.errorMessage,
  });

  /// The current status of the recorder.
  final RecorderStatus status;

  /// The last audio recording made.
  final AudioRecording? lastRecording;

  /// The set of analysis types selected by the user.
  final Set<AnalysisType> selectedTypes;

  /// The results of the analysis.
  final List<AnalysisResult> results;

  /// An error message if something went wrong.
  final String? errorMessage;

  /// Whether the user can send the recording for analysis.
  bool get canSend =>
      status == RecorderStatus.stopped && selectedTypes.isNotEmpty;

  /// Creates a copy of this state with the given fields replaced.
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
