import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';

class GeminiTranscriptionRepository implements TranscriptionRepository {
  // gemini-2.5-flash: confirmed working for this API key
  static const _modelName = 'gemini-2.5-flash-lite';
  // Use audio/mp4 — this is the correct MIME type for .m4a files (AAC in MPEG-4 container)
  static const _mimeType = 'audio/mp4';
  static const _prompt =
      'Please transcribe this audio recording verbatim. '
      'Preserve all spoken words, including filler words. '
      'Format it as clear, readable paragraphs. '
      'Output only the transcript text, no commentary.';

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
  Future<String> transcribe(String audioFilePath) async {
    final file = File(audioFilePath);
    if (!file.existsSync()) {
      throw TranscriptionException(
        'Audio file not found at path: $audioFilePath',
      );
    }

    final audioBytes = await file.readAsBytes();
    debugPrint(
      '[Gemini] Sending ${audioBytes.length} bytes, '
      'path: $audioFilePath, mime: $_mimeType',
    );

    final apiKey = _resolveApiKey();
    final model = GenerativeModel(model: _modelName, apiKey: apiKey);

    try {
      // Add a 60 second timeout — Gemini can be slow with large audio
      final response = await model
          .generateContent([
            Content.multi([
              TextPart(_prompt),
              DataPart(_mimeType, audioBytes),
            ]),
          ])
          .timeout(
            const Duration(seconds: 60),
            onTimeout: () => throw const TranscriptionException(
              'Gemini API timed out. Please try again.',
            ),
          );

      final text = response.text;
      debugPrint('[Gemini] Response received, length: ${text?.length ?? 0}');

      if (text == null || text.trim().isEmpty) {
        throw const TranscriptionException(
          'Gemini returned an empty transcript.',
        );
      }
      return text.trim();
    } on GenerativeAIException catch (e) {
      debugPrint('[Gemini] API Error: ${e.message}');
      throw TranscriptionException('Gemini API error: ${e.message}');
    } on TranscriptionException {
      rethrow;
    } on Object catch (e) {
      debugPrint('[Gemini] Unexpected error: $e');
      throw TranscriptionException('Transcription failed: $e');
    }
  }
}
