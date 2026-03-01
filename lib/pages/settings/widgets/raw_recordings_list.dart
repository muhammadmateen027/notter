import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/app/app_environment.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/history/widgets/audio_player_control.dart';

/// A list of raw audio recordings, primarily for debugging and developer use.
class RawRecordingsList extends StatefulWidget {
  /// Creates a new instance of [RawRecordingsList].
  const RawRecordingsList({super.key});

  @override
  State<RawRecordingsList> createState() => _RawRecordingsListState();
}

class _RawRecordingsListState extends State<RawRecordingsList> {
  bool _isDev = false;
  List<AudioRecording> _recordings = [];

  @override
  void initState() {
    super.initState();
    _isDev = context.read<AppEnvironment>() == AppEnvironment.development;
    if (_isDev) {
      unawaited(_loadRecordings());
    }
  }

  Future<void> _loadRecordings() async {
    final repo = context.read<AudioRepository>();
    final list = await repo.getRecordings();
    if (mounted) {
      setState(() {
        _recordings = list;
      });
    }
  }

  Future<void> _transcribeRecording(AudioRecording rec) async {
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Transcribing...'),
            ],
          ),
        ),
      ),
    );

    try {
      final repo = context.read<TranscriptionRepository>();
      final result = await repo.analyze(rec.filePath, AnalysisType.transcript);
      if (mounted) {
        Navigator.pop(context); // close loading
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Transcription'),
            content: SingleChildScrollView(child: Text(result.content)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } on Object catch (e) {
      if (mounted) {
        Navigator.pop(context); // close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to transcribe: $e')),
        );
      }
    }
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: DecoratedBox(
          decoration: GlassStyles.glass(context: context, opacity: 0.05),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildRecordingItem(BuildContext context, AudioRecording rec) {
    return _buildGlassCard(
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.audio_file_outlined),
            onTap: () => unawaited(_transcribeRecording(rec)),
            title: Text(
              rec.id,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${rec.startTime.day}/${rec.startTime.month} '
              '${rec.startTime.hour}:${rec.startTime.minute}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () async {
                await context.read<AudioRepository>().deleteRecording(
                  rec.filePath,
                );
                await _loadRecordings();
              },
            ),
          ),
          AudioPlayerControl(filePath: rec.filePath),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isDev) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Text(
          context.l10n.developerSavedRecordings.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        if (_recordings.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(context.l10n.noRecordingsFound),
            ),
          ),
        ..._recordings.map(
          (rec) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildRecordingItem(context, rec),
          ),
        ),
      ],
    );
  }
}
