import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/recorder/widgets/analysis_chips.dart';
import 'package:notter/pages/recorder/widgets/results_section.dart';
import 'package:notter/pages/recorder/widgets/send_button.dart';
import 'package:notter/pages/recorder/widgets/status_card.dart';

/// The main content of the recorder screen.
class RecorderView extends StatelessWidget {
  /// Creates a new instance of [RecorderView].
  const RecorderView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(context.l10n.appTitle),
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
          // Decorative orb top-right
          Positioned(
            top: -60,
            right: -60,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withValues(alpha: 0.18),
              ),
              child: const SizedBox(width: 220, height: 220),
            ),
          ),
          // Decorative orb bottom-left
          Positioned(
            bottom: 120,
            left: -40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.secondary.withValues(alpha: 0.14),
              ),
              child: const SizedBox(width: 160, height: 160),
            ),
          ),
          SafeArea(
            child: BlocConsumer<RecorderBloc, RecorderState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  final String message;
                  if (state.errorMessage == 'microphonePermissionDenied') {
                    message = context.l10n.microphonePermissionDenied;
                  } else if (state.errorMessage == 'failedToSaveRecording') {
                    message = context.l10n.failedToSaveRecording;
                  } else {
                    message = context.l10n.analysisFailed(state.errorMessage!);
                  }

                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: state.status == RecorderStatus.failure
                            ? colorScheme.error
                            : colorScheme.tertiary,
                        content: Text(message),
                      ),
                    );
                }
              },
              builder: (context, state) {
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          StatusCard(state: state),
                          const SizedBox(height: 32),
                          AnalysisChipsSection(state: state),
                          const SizedBox(height: 20),
                          if (state.status == RecorderStatus.stopped)
                            const SendButton(),
                          if (state.status == RecorderStatus.success &&
                              state.results.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            ResultsSection(results: state.results),
                          ],
                          const SizedBox(height: 120),
                        ]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
