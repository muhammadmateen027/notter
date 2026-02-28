// ignore_for_file: one_member_abstracts, explanation: DI interface.
import 'package:json_annotation/json_annotation.dart';

part 'transcription_repository.g.dart';

/// The type of AI analysis to run on an audio recording.
@JsonEnum()
enum AnalysisType {
  /// Full verbatim transcript.
  transcript,

  /// Meeting notes and todos.
  notesAndTodo,

  /// Actionable tasks.
  tasks,
}

/// Result from a single AI analysis pass.
@JsonSerializable()
class AnalysisResult {
  /// Creates a new instance of [AnalysisResult].
  const AnalysisResult({required this.type, required this.content});

  /// Creates a new instance of [AnalysisResult] from a JSON object.
  factory AnalysisResult.fromJson(Map<String, dynamic> json) =>
      _$AnalysisResultFromJson(json);

  /// The type of analysis performed.
  final AnalysisType type;

  /// The produced content of the analysis.
  final String content;

  /// Converts this [AnalysisResult] to a JSON object.
  Map<String, dynamic> toJson() => _$AnalysisResultToJson(this);
}

/// Interface for analyzing audio files using AI.
abstract class TranscriptionRepository {
  /// Analyses the audio file at [audioFilePath] using the given [type].
  /// Returns an [AnalysisResult] with the content produced by Gemini.
  /// Throws a [TranscriptionException] on failure.
  Future<AnalysisResult> analyze(String audioFilePath, AnalysisType type);
}

/// Exception thrown when transcription or analysis fails.
class TranscriptionException implements Exception {
  /// Creates a new instance of [TranscriptionException].
  const TranscriptionException(this.message);

  /// The error message.
  final String message;

  @override
  String toString() => 'TranscriptionException: $message';
}
