import 'package:notter/domain/history/models/history_item.dart';

/// Defines the contract for fetching and saving history items locally.
abstract class LocalHistoryDataSource {
  /// Fetches all history items stored locally, ordered by most recent first.
  Future<List<HistoryItem>> getAllHistory();

  /// Saves or updates a [HistoryItem] in local storage.
  Future<void> saveHistoryItem(HistoryItem item);

  /// Deletes a specific history item by its ID.
  Future<void> deleteHistoryItem(String id);
}
