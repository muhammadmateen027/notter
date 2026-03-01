import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/recorder/widgets/record_button.dart';
import 'package:notter/pages/recorder/widgets/waveform_pulse.dart';

/// A card that displays the current recording status and controls.
class StatusCard extends StatelessWidget {
  /// Creates a new instance of [StatusCard].
  const StatusCard({required this.state, super.key});

  /// The current state of the recorder.
  final RecorderState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isRecording = state.status == RecorderStatus.recording;
    final isStopped = state.status == RecorderStatus.stopped;
    final isSending = state.status == RecorderStatus.sending;
    final isSuccess = state.status == RecorderStatus.success;

    final String statusTitle;
    final String statusSubtitle;
    final IconData statusIcon;

    if (isRecording) {
      statusTitle = context.l10n.recordingStatusRecording;
      statusSubtitle = context.l10n.recordingStatusSubtitle;
      statusIcon = Icons.mic_rounded;
    } else if (isStopped) {
      statusTitle = context.l10n.recordingComplete;
      statusSubtitle = context.l10n.recordingCompleteSubtitle;
      statusIcon = Icons.check_circle_outline_rounded;
    } else if (isSending) {
      statusTitle = context.l10n.analysingStatus;
      statusSubtitle = context.l10n.analysingSubtitle;
      statusIcon = Icons.auto_awesome_rounded;
    } else if (isSuccess) {
      statusTitle = context.l10n.doneStatus;
      statusSubtitle = context.l10n.doneSubtitle;
      statusIcon = Icons.task_alt_rounded;
    } else {
      statusTitle = context.l10n.readyToRecordStatus;
      statusSubtitle = context.l10n.readyToRecordSubtitle;
      statusIcon = Icons.mic_none_rounded;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: GlassStyles.glass(context: context),
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  statusIcon,
                  key: ValueKey(statusIcon),
                  size: 60,
                  color: isRecording ? colorScheme.error : colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                statusTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                statusSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              if (isRecording) ...[
                const SizedBox(height: 24),
                const WaveformPulse(),
              ],
              if (isSending) ...[
                const SizedBox(height: 24),
                LinearProgressIndicator(
                  borderRadius: BorderRadius.circular(8),
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.15),
                ),
              ],
              const SizedBox(height: 32),
              const RecordButton(),
            ],
          ),
        ),
      ),
    );
  }
}
