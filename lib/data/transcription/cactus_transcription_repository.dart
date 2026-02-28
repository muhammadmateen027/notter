import 'dart:io';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:notter/data/transcription/cactus.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Implementation of [TranscriptionRepository] using Cactus Engine.
class CactusTranscriptionRepository implements TranscriptionRepository {
  /// Creates a new instance of [CactusTranscriptionRepository].
  CactusTranscriptionRepository({required this.modelPath});

  /// Path to the Cactus model directory or .gguf file.
  final String modelPath;

  Cactus? _cactus;

  Future<Cactus> _getOrInitCactus() async {
    if (_cactus != null) {
      return _cactus!;
    }

    var resolvedPath = modelPath;
    if (!Directory(resolvedPath).existsSync() &&
        !File(resolvedPath).existsSync()) {
      // If hardcoded path fails (e.g. on mobile), try documents directory
      final docsDir = await getApplicationDocumentsDirectory();
      final mobilePath = p.join(docsDir.path, 'cactus', 'whisper-small');
      if (Directory(mobilePath).existsSync() || File(mobilePath).existsSync()) {
        resolvedPath = mobilePath;
      } else {
        throw TranscriptionException(
          'Cactus model not found. \n'
          'Expected at: $modelPath\n'
          'Or at: $mobilePath',
        );
      }
    }

    try {
      final modelDir = Directory(resolvedPath);
      if (modelDir.existsSync()) {
        final contents = modelDir
            .listSync()
            .map((e) => p.basename(e.path))
            .toList();
        debugPrint('[Cactus] Model dir contents: $contents');
        final hasConfig = contents.contains('config.txt');
        debugPrint('[Cactus] Has config.txt: $hasConfig');
      }

      _cactus = Cactus.create(resolvedPath);
      debugPrint('[Cactus] Initialized with model: $resolvedPath');
      return _cactus!;
    } catch (e) {
      debugPrint('[Cactus] Initialization error: $e');
      throw TranscriptionException('Failed to initialize Cactus: $e');
    }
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

    // Cactus currently primary supports verbatim transcription.
    // We only handle transcript type for now.
    if (type != AnalysisType.transcript) {
      throw const TranscriptionException(
        'Cactus only supports verbatim transcription. '
        'For notes and tasks, please use a cloud-based provider.',
      );
    }

    // Whisper requires specific tokens to start transcription correctly
    String? prompt;
    if (modelPath.toLowerCase().contains('whisper')) {
      prompt = '<|startoftranscript|><|en|><|transcribe|><|notimestamps|>';
      debugPrint('[Cactus] Using Whisper prompt: $prompt');
    }
    final bytes = await file.readAsBytes();
    if (bytes.length > 44) {
      // Basic WAV inspection
      final isWav =
          bytes[0] == 0x52 &&
          bytes[1] == 0x49 &&
          bytes[2] == 0x46 &&
          bytes[3] == 0x46; // RIFF
      if (isWav) {
        final sampleRate =
            bytes[24] |
            (bytes[25] << 8) |
            (bytes[26] << 16) |
            (bytes[27] << 24);
        final channels = bytes[22] | (bytes[23] << 8);
        final bitsPerSample = bytes[34] | (bytes[35] << 8);
        debugPrint(
          '[Cactus] WAV: $sampleRate Hz, $channels channels, $bitsPerSample bits',
        );
      }
    }

    final pcmData = bytes.length > 44 ? bytes.sublist(44) : bytes;
    final engine = await _getOrInitCactus();

    try {
      engine.reset();
    } catch (e) {
      debugPrint('[Cactus] engine.reset() error: $e');
    }

    // Whisper requires specific tokens to start transcription correctly.
    // We only provide it for the very first chunk.
    String? initialPrompt;
    if (modelPath.toLowerCase().contains('whisper')) {
      initialPrompt =
          '<|startoftranscript|><|en|><|transcribe|><|notimestamps|>';
      debugPrint('[Cactus] Using initial Whisper prompt: $initialPrompt');
    }

    try {
      final statusText = await Isolate.run(() {
        // 30 seconds of 16kHz, 16-bit mono PCM is 30 * 16000 * 2 = 960,000 bytes.
        const chunkSize = 960000;
        final fullContent = StringBuffer();

        for (var offset = 0; offset < pcmData.length; offset += chunkSize) {
          final end = (offset + chunkSize < pcmData.length)
              ? offset + chunkSize
              : pcmData.length;

          final chunk = pcmData.sublist(offset, end);
          final chunkIndex = (offset / chunkSize).floor() + 1;
          final totalChunks = (pcmData.length / chunkSize).ceil();

          debugPrint(
            '[Cactus Isolate] Transcribing chunk $chunkIndex/$totalChunks...',
          );

          // Use prompt for EVERY chunk to satisfy Whisper requirement
          final currentPrompt = initialPrompt;

          // Always enable VAD so we don't accidentally silence legitimate chunks
          const useVad = true;

          final result = engine.transcribePcm(
            chunk,
            prompt: currentPrompt,
            options: const TranscriptionOptions(useVad: useVad),
          );

          if (result.text.trim().isNotEmpty) {
            fullContent.write(result.text.trim());
            fullContent.write(' ');
            debugPrint(
              '[Cactus Isolate] Chunk $chunkIndex OK: '
              '${result.text.length} chars (success: ${result.success})',
            );
          } else if (result.error != null) {
            debugPrint(
              '[Cactus Isolate] Chunk $chunkIndex ERROR: ${result.error}',
            );
          } else {
            debugPrint('[Cactus Isolate] Chunk $chunkIndex produced NO TEXT');
          }
        }

        final statusStr = fullContent.toString().trim();
        if (statusStr.isEmpty) {
          throw const TranscriptionException(
            'Transcription engine provided NO TEXT for this entire file '
            '(likely all silence or undetectable speech).',
          );
        }
        return statusStr;
      });

      return AnalysisResult(type: type, content: statusText);
    } catch (e) {
      debugPrint('[Cactus] Unified transcription error: $e');
      throw TranscriptionException('Cactus transcription failed: $e');
    }
  }

  /// Disposes the Cactus engine.
  void dispose() {
    _cactus?.dispose();
    _cactus = null;
  }
}
