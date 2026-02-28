import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/core/theme/theme_cubit.dart';
import 'package:notter/domain/audio/models/audio_recording.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Page for application settings and developer tools.
class SettingsPage extends StatefulWidget {
  /// Creates a new instance of [SettingsPage].
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(context.l10n.settingsTitle),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.1),
                    colorScheme.surface,
                    colorScheme.secondary.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildSectionTitle(context, context.l10n.styleAndAppearance),
                const SizedBox(height: 16),
                _buildGlassCard(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: Text(context.l10n.themeModeLabel),
                        trailing: BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (context, mode) {
                            return DropdownButton<ThemeMode>(
                              value: mode,
                              underline: const SizedBox(),
                              items: [
                                DropdownMenuItem(
                                  value: ThemeMode.system,
                                  child: Text(context.l10n.systemTheme),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.light,
                                  child: Text(context.l10n.lightTheme),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.dark,
                                  child: Text(context.l10n.darkTheme),
                                ),
                              ],
                              onChanged: (newMode) {
                                if (newMode != null) {
                                  context.read<ThemeCubit>().updateTheme(
                                    newMode,
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                _buildSectionTitle(context, context.l10n.animationPreview),
                const SizedBox(height: 16),
                _buildGlassCard(
                  child: Column(
                    children: [
                      Text(
                        context.l10n.animationPreviewSubtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 32),
                      const _RecordingPulsePreview(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
                if (_isDev) ...[
                  const SizedBox(height: 32),
                  _buildSectionTitle(
                    context,
                    context.l10n.developerSavedRecordings,
                  ),
                  const SizedBox(height: 16),
                  if (_recordings.isEmpty)
                    Center(child: Text(context.l10n.noRecordingsFound))
                  else
                    ..._recordings.map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildRecordingItem(context, rec),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        letterSpacing: 1.2,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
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
}

class _RecordingPulsePreview extends StatefulWidget {
  const _RecordingPulsePreview();

  @override
  State<_RecordingPulsePreview> createState() => _RecordingPulsePreviewState();
}

class _RecordingPulsePreviewState extends State<_RecordingPulsePreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    unawaited(_controller.repeat());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.red.withValues(alpha: 1.0 - _controller.value),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withValues(alpha: 0.5),
                blurRadius: 30 * _controller.value,
                spreadRadius: 15 * _controller.value,
              ),
            ],
          ),
          child: const SizedBox(width: 12, height: 12),
        );
      },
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
