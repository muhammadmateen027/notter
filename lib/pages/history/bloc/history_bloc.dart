import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:notter/domain/history/models/history_item.dart';
import 'package:notter/domain/history/repository/history_repository.dart';

part 'history_event.dart';
part 'history_state.dart';

/// BLoC that manages the history of recordings.
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  /// Creates a new instance of [HistoryBloc].
  HistoryBloc({
    required HistoryRepository historyRepository,
  }) : _historyRepository = historyRepository,
       super(const HistoryState()) {
    on<HistoryLoadRequested>(_onLoadRequested);
    on<HistoryItemDeleted>(_onItemDeleted);
  }

  final HistoryRepository _historyRepository;

  /// Handles the [HistoryLoadRequested] event.
  Future<void> _onLoadRequested(
    HistoryLoadRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(state.copyWith(status: HistoryStatus.loading));
    try {
      final items = await _historyRepository.getAllHistory();
      emit(
        state.copyWith(
          status: HistoryStatus.success,
          items: items,
        ),
      );
    } on Object catch (e) {
      emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onItemDeleted(
    HistoryItemDeleted event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      await _historyRepository.deleteHistoryItem(event.id);
      add(const HistoryLoadRequested());
    } on Object catch (e) {
      emit(
        state.copyWith(
          status: HistoryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
