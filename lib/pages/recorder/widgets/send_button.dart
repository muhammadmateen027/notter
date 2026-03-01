import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';

/// A button to trigger the analysis process.
class SendButton extends StatelessWidget {
  /// Creates a new instance of [SendButton].
  const SendButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return BlocBuilder<RecorderBloc, RecorderState>(
      builder: (context, state) {
        final canSend = state.canSend;
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: canSend
                      ? [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.35),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
                ),
                child: FilledButton.icon(
                  onPressed: canSend
                      ? () => context.read<RecorderBloc>().add(
                          const RecorderSendRequested(),
                        )
                      : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    backgroundColor: colorScheme.primary,
                    disabledBackgroundColor: colorScheme.primary.withValues(
                      alpha: 0.3,
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded, size: 20),
                  label: Text(
                    canSend
                        ? context.l10n.sendForAnalysis
                        : context.l10n.selectAtLeastOneType,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () =>
                  context.read<RecorderBloc>().add(const RecorderReset()),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(context.l10n.recordAgain),
            ),
          ],
        );
      },
    );
  }
}
