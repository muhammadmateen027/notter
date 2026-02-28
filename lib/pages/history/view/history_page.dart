import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/history/models/history_item.dart';
import 'package:notter/domain/history/repository/history_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/history/bloc/history_bloc.dart';

/// Page that displays a list of past audio recordings and their analyses.
class HistoryPage extends StatelessWidget {
  /// Creates a new instance of [HistoryPage].
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HistoryBloc(
        historyRepository: context.read<HistoryRepository>(),
      )..add(const HistoryLoadRequested()),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(context.l10n.historyTitle),
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          // Background gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.15),
                    colorScheme.surface,
                    colorScheme.secondary.withValues(alpha: 0.08),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) {
                if (state.status == HistoryStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<HistoryBloc>().add(
                      const HistoryLoadRequested(),
                    );
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        sliver: state.items.isEmpty
                            ? SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: 64,
                                    bottom: 32,
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.history_rounded,
                                          size: 64,
                                          color: colorScheme.primary.withValues(
                                            alpha: 0.35,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          context.l10n.noRecordingsFound,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.headlineSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : SliverList.builder(
                                itemCount: state.items.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _HistoryItemCard(
                                      item: state.items[index],
                                    ),
                                  );
                                },
                              ),
                      ),
                      const SliverPadding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 120),
                        sliver: _RawRecordingsList(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryItemCard extends StatefulWidget {
  const _HistoryItemCard({required this.item});
  final HistoryItem item;

  @override
  State<_HistoryItemCard> createState() => _HistoryItemCardState();
}

class _HistoryItemCardState extends State<_HistoryItemCard> {
  bool _expanded = false;

  static const Map<AnalysisType, IconData> _icons = {
    AnalysisType.transcript: Icons.text_snippet_outlined,
    AnalysisType.notesAndTodo: Icons.sticky_note_2_outlined,
    AnalysisType.tasks: Icons.checklist_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dateFormat = DateFormat('MMM d, yyyy • h:mm a');

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: DecoratedBox(
          decoration: GlassStyles.glass(context: context, opacity: 0.08),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                  child: Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(
                            Icons.mic_rounded,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateFormat.format(widget.item.startTime),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.analysesAttached(
                                widget.item.results.length,
                              ),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: colorScheme.onSurface.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: colorScheme.error,
                        ),
                        onPressed: () {
                          context.read<HistoryBloc>().add(
                            HistoryItemDeleted(widget.item.id),
                          );
                        },
                      ),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                ),
              ),
              // Expanded content showing each analysis result
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 250),
                crossFadeState: _expanded
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: widget.item.results.map((result) {
                      return _AnalysisResultSnippet(
                        result: result,
                        icon: _icons[result.type]!,
                      );
                    }).toList(),
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalysisResultSnippet extends StatelessWidget {
  const _AnalysisResultSnippet({
    required this.result,
    required this.icon,
  });

  final AnalysisResult result;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.onSurface.withValues(alpha: 0.05),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.type.label(context).toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  IconButton(
                    iconSize: 16,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: result.content),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.l10n.copiedFeedback(
                                result.type.label(context),
                              ),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Text(
                  result.content,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RawRecordingsList extends StatefulWidget {
  const _RawRecordingsList();

  @override
  State<_RawRecordingsList> createState() => _RawRecordingsListState();
}

class _RawRecordingsListState extends State<_RawRecordingsList> {
  bool _isDev = false;
  List<AudioRecording> _recordings = [];

  @override
  void initState() {
    super.initState();
    unawaited(_checkFlavor());
  }

  Future<void> _checkFlavor() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _isDev =
            info.packageName.contains('dev') ||
            info.packageName.contains('staging');
      });
      if (_isDev) {
        await _loadRecordings();
      }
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
          _AudioPlayerControl(filePath: rec.filePath),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isDev) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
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
            ],
          ),
        ),
        if (_recordings.isNotEmpty)
          SliverList.builder(
            itemCount: _recordings.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildRecordingItem(context, _recordings[index]),
              );
            },
          ),
      ],
    );
  }
}

class _AudioPlayerControl extends StatefulWidget {
  const _AudioPlayerControl({required this.filePath});
  final String filePath;

  @override
  State<_AudioPlayerControl> createState() => _AudioPlayerControlState();
}

class _AudioPlayerControlState extends State<_AudioPlayerControl> {
  late AudioPlayer _player;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state == PlayerState.playing);
      }
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) {
        setState(() => _duration = d);
      }
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) {
        setState(() => _position = p);
      }
    });
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: Icon(_isPlaying ? Icons.pause_circle : Icons.play_circle),
              onPressed: () {
                if (_isPlaying) {
                  unawaited(_player.pause());
                } else {
                  unawaited(_player.play(DeviceFileSource(widget.filePath)));
                }
              },
            ),
            Expanded(
              child: Slider(
                value: _position.inSeconds.toDouble(),
                max: _duration.inSeconds.toDouble() > 0
                    ? _duration.inSeconds.toDouble()
                    : 1.0,
                onChanged: (value) {
                  unawaited(_player.seek(Duration(seconds: value.toInt())));
                },
              ),
            ),
          ],
        ),
        Text(
          '${_position.inSeconds} / ${_duration.inSeconds}s',
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }
}
