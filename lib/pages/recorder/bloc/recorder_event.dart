part of 'recorder_bloc.dart';

sealed class RecorderEvent extends Equatable {
  const RecorderEvent();

  @override
  List<Object?> get props => [];
}

class RecorderStarted extends RecorderEvent {}

class RecorderStopped extends RecorderEvent {}
