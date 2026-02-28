import 'package:flutter/foundation.dart';
import 'package:notter/data/transcription/cactus_transcription_repository.dart';
import 'package:notter/data/transcription/gemini_transcription_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';

/// A [TranscriptionRepository] that delegates to other repositories based on
/// the [AnalysisType].
class CompositeTranscriptionRepository implements TranscriptionRepository {
  /// Creates a new instance of [CompositeTranscriptionRepository].
  CompositeTranscriptionRepository({
    required CactusTranscriptionRepository cactusRepository,
    required GeminiAnalysisRepository geminiRepository,
  }) : _cactusRepository = cactusRepository,
       _geminiRepository = geminiRepository;

  final CactusTranscriptionRepository _cactusRepository;
  final GeminiAnalysisRepository _geminiRepository;

  @override
  Future<AnalysisResult> analyze(
    String audioFilePath,
    AnalysisType type,
  ) async {
    // We use Cactus for verbatim transcription (offline/local).
    if (type == AnalysisType.transcript) {
      try {
        return await _cactusRepository.analyze(audioFilePath, type);
      } catch (e) {
        debugPrint('[Composite] Cactus transcription failed: $e');
        rethrow; // Don't fall back to Gemini for transcript
      }
    }

    // For other types (notes, tasks), we use Gemini as they require more
    // reasoning capabilities than what a small local whisper model provides.
    return _geminiRepository.analyze(audioFilePath, type);
  }

  /// Disposes the underlying repositories.
  void dispose() {
    _cactusRepository.dispose();
  }
}
