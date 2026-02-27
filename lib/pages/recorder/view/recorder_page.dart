import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/settings/view/settings_page.dart';

class RecorderPage extends StatelessWidget {
  const RecorderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecorderBloc(
        audioRepository: context.read<AudioRepository>(),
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
              Navigator.of(context).push(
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
          // Animated Background Circles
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
          // Main UI
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: BlocConsumer<RecorderBloc, RecorderState>(
                listener: (context, state) {
                  if (state.status == RecorderStatus.failure) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: colorScheme.error,
                          content: Text(state.errorMessage ?? 'Error'),
                        ),
                      );
                  } else if (state.status == RecorderStatus.success) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text('Recording saved successfully'),
                        ),
                      );
                  }
                },
                builder: (context, state) {
                  final isRecording = state.status == RecorderStatus.recording;

                  return Column(
                    children: [
                      const Spacer(),
                      // Glassmorphic Card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(32),
                            decoration: GlassStyles.glass(
                              context: context,
                              opacity: 0.1,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  isRecording
                                      ? Icons.mic_rounded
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
                                      : 'Ready to Record',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isRecording
                                      ? 'Your voice is being saved in high fidelity'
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
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Control Button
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
                  );
                },
              ),
            ),
          ),
        ],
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
