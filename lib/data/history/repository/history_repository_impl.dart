import 'package:notter/data/history/data_sources/local_history_data_source.dart';
import 'package:notter/domain/history/models/history_item.dart';
import 'package:notter/domain/history/repository/history_repository.dart';

/// Implementation of [HistoryRepository] that delegates to a local data source.
class HistoryRepositoryImpl implements HistoryRepository {
  /// Creates a new instance of [HistoryRepositoryImpl].
  const HistoryRepositoryImpl(this._localDataSource);

  final LocalHistoryDataSource _localDataSource;

  @override
  Future<List<HistoryItem>> getAllHistory() {
    return _localDataSource.getAllHistory();
  }

  @override
  Future<void> saveHistoryItem(HistoryItem item) {
    return _localDataSource.saveHistoryItem(item);
  }

  @override
  Future<void> deleteHistoryItem(String id) {
    return _localDataSource.deleteHistoryItem(id);
  }
}
