abstract class TranscriptionRepository {
  /// Transcribes the audio file at [audioFilePath].
  /// Returns the full transcript as a plain string.
  /// Throws a [TranscriptionException] on failure.
  Future<String> transcribe(String audioFilePath);
}

class TranscriptionException implements Exception {
  const TranscriptionException(this.message);
  final String message;

  @override
  String toString() => 'TranscriptionException: $message';
}
