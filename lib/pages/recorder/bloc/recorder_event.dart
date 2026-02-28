part of 'recorder_bloc.dart';

/// Base class for all recorder events.
sealed class RecorderEvent extends Equatable {
  /// Creates a new instance of [RecorderEvent].
  const RecorderEvent();

  @override
  List<Object?> get props => [];
}

/// Event triggered to start a new recording.
class RecorderStarted extends RecorderEvent {
  /// Creates a new instance of [RecorderStarted].
  const RecorderStarted();
}

/// Event triggered to stop the current recording.
class RecorderStopped extends RecorderEvent {
  /// Creates a new instance of [RecorderStopped].
  const RecorderStopped();
}

/// Event triggered to toggle an analysis type.
class RecorderTypeToggled extends RecorderEvent {
  /// Creates a new instance of [RecorderTypeToggled].
  const RecorderTypeToggled(
    this.type,
  );

  /// The analysis type to toggle.
  final AnalysisType type;

  @override
  List<Object?> get props => [
    type,
  ];
}

/// Event triggered to request analysis of the last recording.
class RecorderSendRequested extends RecorderEvent {
  /// Creates a new instance of [RecorderSendRequested].
  const RecorderSendRequested();
}

/// Event triggered to reset the recorder to its initial state.
class RecorderReset extends RecorderEvent {
  /// Creates a new instance of [RecorderReset].
  const RecorderReset();
}
