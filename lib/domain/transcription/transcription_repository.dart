/// The type of AI analysis to run on an audio recording.
enum AnalysisType {
  transcript,
  notesAndTodo,
  tasks
  ;

  /// Human-readable label for UI chips.
  String get label {
    switch (this) {
      case AnalysisType.transcript:
        return 'Transcript';
      case AnalysisType.notesAndTodo:
        return 'Notes & Todo';
      case AnalysisType.tasks:
        return 'Tasks';
    }
  }

  /// Short description shown to the user when they tap a chip.
  String get description {
    switch (this) {
      case AnalysisType.transcript:
        return 'Full verbatim transcript of everything spoken in the recording.';
      case AnalysisType.notesAndTodo:
        return 'Concise meeting notes summarising key points, followed by a list of todos grouped by speaker.';
      case AnalysisType.tasks:
        return 'Actionable tasks extracted from the conversation, with owner and deadline where mentioned.';
    }
  }

  /// Icon code-point for the chip (Material Icons).
  String get iconName {
    switch (this) {
      case AnalysisType.transcript:
        return 'transcript';
      case AnalysisType.notesAndTodo:
        return 'notes';
      case AnalysisType.tasks:
        return 'tasks';
    }
  }
}

/// Result from a single AI analysis pass.
class AnalysisResult {
  const AnalysisResult({required this.type, required this.content});

  final AnalysisType type;
  final String content;
}

abstract class TranscriptionRepository {
  /// Analyses the audio file at [audioFilePath] using the given [type].
  /// Returns an [AnalysisResult] with the content produced by Gemini.
  /// Throws a [TranscriptionException] on failure.
  Future<AnalysisResult> analyze(String audioFilePath, AnalysisType type);
}

class TranscriptionException implements Exception {
  const TranscriptionException(this.message);
  final String message;

  @override
  String toString() => 'TranscriptionException: $message';
}
