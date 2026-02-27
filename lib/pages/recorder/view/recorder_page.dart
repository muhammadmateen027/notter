import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/settings/view/settings_page.dart';

class RecorderPage extends StatelessWidget {
  const RecorderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecorderBloc(
        audioRepository: context.read<AudioRepository>(),
        transcriptionRepository: context.read<TranscriptionRepository>(),
      ),
      child: const RecorderView(),
    );
  }
}

class RecorderView extends StatelessWidget {
  const RecorderView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Notter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withOpacity(0.2),
                    colorScheme.surface,
                    colorScheme.secondary.withOpacity(0.1),
                  ],
                ),
              ),
            ),
          ),
          // Decorative circles
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withOpacity(0.3),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.secondary.withOpacity(0.2),
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: BlocConsumer<RecorderBloc, RecorderState>(
              listener: (context, state) {
                if (state.status == RecorderStatus.failure ||
                    (state.status == RecorderStatus.success &&
                        state.errorMessage != null)) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: state.status == RecorderStatus.failure
                            ? colorScheme.error
                            : colorScheme.tertiary,
                        content: Text(
                          state.errorMessage ?? 'An error occurred',
                        ),
                      ),
                    );
                }
              },
              builder: (context, state) {
                final isRecording = state.status == RecorderStatus.recording;
                final isTranscribing =
                    state.status == RecorderStatus.transcribing;
                final hasTranscript =
                    state.status == RecorderStatus.success &&
                    state.transcript != null;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    children: [
                      const Spacer(),
                      // Glassmorphic status card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(32),
                            decoration: GlassStyles.glass(context: context),
                            child: Column(
                              children: [
                                Icon(
                                  isRecording
                                      ? Icons.mic_rounded
                                      : isTranscribing
                                      ? Icons.auto_awesome_rounded
                                      : Icons.mic_none_rounded,
                                  size: 64,
                                  color: isRecording
                                      ? colorScheme.error
                                      : colorScheme.primary,
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  isRecording
                                      ? 'Capturing Audio...'
                                      : isTranscribing
                                      ? 'Transcribing...'
                                      : hasTranscript
                                      ? 'Transcript Ready'
                                      : 'Ready to Record',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isRecording
                                      ? 'Your voice is being saved in high fidelity'
                                      : isTranscribing
                                      ? 'Gemini AI is reading your recording...'
                                      : hasTranscript
                                      ? 'Review your notes below'
                                      : 'Tap the button below to start your session',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: colorScheme.onSurface
                                            .withOpacity(0.7),
                                      ),
                                ),
                                if (isRecording) ...[
                                  const SizedBox(height: 32),
                                  const _RecordingPulse(),
                                ],
                                if (isTranscribing) ...[
                                  const SizedBox(height: 32),
                                  CircularProgressIndicator(
                                    color: colorScheme.primary,
                                    strokeWidth: 2,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Transcript Card
                      if (hasTranscript) ...[
                        const SizedBox(height: 16),
                        _TranscriptCard(transcript: state.transcript!),
                      ],

                      const Spacer(),

                      // Control button (hidden during transcription)
                      if (!isTranscribing)
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (isRecording
                                            ? colorScheme.error
                                            : colorScheme.primary)
                                        .withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              if (isRecording) {
                                context.read<RecorderBloc>().add(
                                  RecorderStopped(),
                                );
                              } else {
                                context.read<RecorderBloc>().add(
                                  RecorderStarted(),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              shape: const CircleBorder(),
                              backgroundColor: isRecording
                                  ? colorScheme.error
                                  : colorScheme.primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.zero,
                            ),
                            child: Icon(
                              isRecording
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                              size: 40,
                            ),
                          ),
                        ),
                      const SizedBox(height: 48),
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

class _TranscriptCard extends StatelessWidget {
  const _TranscriptCard({required this.transcript});

  final String transcript;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 260),
          decoration: GlassStyles.glass(context: context, opacity: 0.08),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
                child: Row(
                  children: [
                    Icon(
                      Icons.text_snippet_outlined,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'TRANSCRIPT',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      tooltip: 'Copy transcript',
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: transcript),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Transcript copied!'),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    transcript,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.6,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordingPulse extends StatefulWidget {
  const _RecordingPulse();

  @override
  State<_RecordingPulse> createState() => _RecordingPulseState();
}

class _RecordingPulseState extends State<_RecordingPulse>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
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
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.red.withOpacity(1.0 - _controller.value),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.5),
                blurRadius: 20 * _controller.value,
                spreadRadius: 10 * _controller.value,
              ),
            ],
          ),
        );
      },
    );
  }
}
