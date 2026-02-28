import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';

/// Implementation of [TranscriptionRepository] using Google Gemini Flash.
class GeminiAnalysisRepository implements TranscriptionRepository {
  /// gemini-2.5-flash-lite: fast & cost-effective
  static const _modelName = 'gemini-2.5-flash-lite';

  /// .m4a files are AAC in MPEG-4 container
  static const _mimeType = 'audio/mp4';

  static const _transcriptPrompt =
      'Please transcribe this audio recording verbatim. '
      'Preserve all spoken words, including filler words. '
      'Format it as clear, readable paragraphs. '
      'Output only the transcript text, no commentary.';

  static const _notesAndTodoPrompt =
      'Listen to this audio recording and produce two sections:\n\n'
      '## Meeting Notes\n'
      'Write concise bullet-point notes summarising the key discussion points, '
      'decisions made, and important information shared.\n\n'
      '## Todos\n'
      'List every action item or todo mentioned. '
      'Group them by speaker (use "Speaker 1", "Speaker 2", etc. if names are '
      'unknown). '
      'Format each todo as a checkbox: - [ ] <todo text>\n\n'
      'Output only these two sections with their headings, no other '
      'commentary.';

  static const _tasksPrompt =
      'Listen to this audio recording and extract all actionable tasks. '
      'For each task, output a line with:\n'
      '- [ ] <Task description> | Owner: <person name or Unknown> | Due: '
      '<deadline or Not mentioned>\n\n'
      'Group tasks under headings by owner if multiple owners are identified. '
      'Output only the task list, no commentary.';

  String _promptFor(AnalysisType type) {
    switch (type) {
      case AnalysisType.transcript:
        return _transcriptPrompt;
      case AnalysisType.notesAndTodo:
        return _notesAndTodoPrompt;
      case AnalysisType.tasks:
        return _tasksPrompt;
    }
  }

  String _resolveApiKey() {
    final rawKey = dotenv.env['GEMINI_API_KEY'];
    debugPrint('[Gemini] Key present: ${rawKey != null && rawKey.isNotEmpty}');

    if (rawKey != null && rawKey.isNotEmpty) {
      return rawKey.replaceAll('"', '').replaceAll("'", '').trim();
    }

    throw const TranscriptionException(
      'GEMINI_API_KEY is not set in .env file.',
    );
  }

  @override
  Future<AnalysisResult> analyze(
    String audioFilePath,
    AnalysisType type,
  ) async {
    final file = File(audioFilePath);
    if (!file.existsSync()) {
      throw TranscriptionException(
        'Audio file not found at path: $audioFilePath',
      );
    }

    final audioBytes = await file.readAsBytes();
    debugPrint(
      '[Gemini] type=${type.name}, '
      '${audioBytes.length} bytes, path: $audioFilePath',
    );

    final apiKey = _resolveApiKey();
    final model = GenerativeModel(model: _modelName, apiKey: apiKey);
    final prompt = _promptFor(type);

    try {
      final response = await model
          .generateContent([
            Content.multi([
              TextPart(prompt),
              DataPart(_mimeType, audioBytes),
            ]),
          ])
          .timeout(
            const Duration(seconds: 90),
            onTimeout: () => throw const TranscriptionException(
              'Gemini API timed out. Please try again.',
            ),
          );

      final text = response.text;
      debugPrint(
        '[Gemini] Response for ${type.name}: ${text?.length ?? 0} chars',
      );

      if (text == null || text.trim().isEmpty) {
        throw const TranscriptionException(
          'Gemini returned an empty response.',
        );
      }
      return AnalysisResult(type: type, content: text.trim());
    } on GenerativeAIException catch (e) {
      debugPrint('[Gemini] API Error: ${e.message}');
      throw TranscriptionException('Gemini API error: ${e.message}');
    } on TranscriptionException {
      rethrow;
    } on Object catch (e) {
      debugPrint('[Gemini] Unexpected error: $e');
      throw TranscriptionException('Analysis failed: $e');
    }
  }
}
