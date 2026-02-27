part of 'recorder_bloc.dart';

sealed class RecorderEvent extends Equatable {
  const RecorderEvent();

  @override
  List<Object?> get props => [];
}

class RecorderStarted extends RecorderEvent {}

class RecorderStopped extends RecorderEvent {}

class RecorderTypeToggled extends RecorderEvent {
  const RecorderTypeToggled(this.type);
  final AnalysisType type;

  @override
  List<Object?> get props => [type];
}

class RecorderSendRequested extends RecorderEvent {}

class RecorderReset extends RecorderEvent {}
