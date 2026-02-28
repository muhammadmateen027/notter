part of 'history_bloc.dart';

/// Base class for all history events.
abstract class HistoryEvent extends Equatable {
  /// Creates a new instance of [HistoryEvent].
  const HistoryEvent();

  @override
  List<Object> get props => [];
}

/// Event triggered to load the history of recordings.
class HistoryLoadRequested extends HistoryEvent {
  /// Creates a new instance of [HistoryLoadRequested].
  const HistoryLoadRequested();
}

/// Event triggered to delete a history item.
class HistoryItemDeleted extends HistoryEvent {
  /// Creates a new instance of [HistoryItemDeleted].
  const HistoryItemDeleted(this.id);

  /// The unique identifier of the recording to delete.
  final String id;

  @override
  List<Object> get props => [id];
}
