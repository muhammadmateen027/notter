part of 'history_bloc.dart';

/// Status of the history loading process.
enum HistoryStatus {
  /// Initial state.
  initial,

  /// Loading in progress.
  loading,

  /// Loading succeeded.
  success,

  /// Loading failed.
  failure,
}

/// Represents the state of the history page.
class HistoryState extends Equatable {
  /// Creates a new instance of [HistoryState].
  const HistoryState({
    this.status = HistoryStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  /// The current status of history loading.
  final HistoryStatus status;

  /// The list of history items loaded.
  final List<HistoryItem> items;

  /// An error message if something went wrong.
  final String? errorMessage;

  /// Creates a copy of this state with the given fields replaced.
  HistoryState copyWith({
    HistoryStatus? status,
    List<HistoryItem>? items,
    String? errorMessage,
  }) {
    return HistoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    errorMessage,
  ];
}
