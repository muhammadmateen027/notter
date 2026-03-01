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
    } on Object catch (e) {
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

    // Cactus primarily supports verbatim transcription.
    if (type != AnalysisType.transcript) {
      throw const TranscriptionException(
        'Cactus only supports verbatim transcription. '
        'For notes and tasks, please use a cloud-based provider.',
      );
    }

    final engine = await _getOrInitCactus();

    // Determine prompt based on model
    String? prompt;
    if (modelPath.toLowerCase().contains('whisper')) {
      prompt = '<|startoftranscript|><|en|><|transcribe|><|notimestamps|>';
      debugPrint('[Cactus] Using Whisper prompt: $prompt');
    }

    try {
      final result = await Isolate.run(() {
        // Reset engine before a new transcription session
        try {
          engine.reset();
        } on Object catch (_) {
          debugPrint('[Cactus Isolate] engine.reset() error');
        }

        debugPrint('[Cactus Isolate] Transcribing file: $audioFilePath');
        return engine.transcribe(
          audioFilePath,
          prompt: prompt,
        );
      });

      if (result.error != null) {
        throw TranscriptionException(result.error!);
      }

      final content = result.text.trim();
      if (content.isEmpty) {
        throw const TranscriptionException(
          'Transcription engine produced NO TEXT for this file.',
        );
      }

      debugPrint(
        '[Cactus] Transcription completed: ${content.length} characters',
      );
      return AnalysisResult(type: type, content: content);
    } on Object catch (e) {
      debugPrint('[Cactus] Transcription error: $e');
      if (e is TranscriptionException) {
        rethrow;
      }
      throw TranscriptionException('Cactus transcription failed: $e');
    }
  }

  /// Disposes the Cactus engine.
  void dispose() {
    _cactus?.dispose();
    _cactus = null;
  }
}
