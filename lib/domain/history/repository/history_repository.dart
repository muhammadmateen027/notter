import 'package:notter/domain/history/models/history_item.dart';

/// Repository responsible for history items.
///
/// In the future, the data source behind this can be hot-swapped (e.g.,
/// Firebase).
abstract class HistoryRepository {
  /// Fetches all history items.
  Future<List<HistoryItem>> getAllHistory();

  /// Saves a history item.
  Future<void> saveHistoryItem(HistoryItem item);

  /// Deletes a history item by its ID.
  Future<void> deleteHistoryItem(String id);
}
