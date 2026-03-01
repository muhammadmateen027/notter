import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';

/// The main record button widget.
class RecordButton extends StatelessWidget {
  /// Creates a new instance of [RecordButton].
  const RecordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecorderBloc, RecorderState>(
      builder: (context, state) {
        final colorScheme = Theme.of(context).colorScheme;
        final isRecording = state.status == RecorderStatus.recording;
        final isStopped = state.status == RecorderStatus.stopped;
        final isSending = state.status == RecorderStatus.sending;

        final color = isRecording ? colorScheme.error : colorScheme.primary;

        return GestureDetector(
          onTap: isSending
              ? null
              : () {
                  if (isRecording) {
                    context.read<RecorderBloc>().add(const RecorderStopped());
                  } else if (state.status == RecorderStatus.initial ||
                      state.status == RecorderStatus.success ||
                      state.status == RecorderStatus.failure) {
                    context.read<RecorderBloc>().add(const RecorderStarted());
                  }
                },
          child: Opacity(
            opacity: isSending ? 0.4 : 1.0,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                isRecording
                    ? Icons.stop_rounded
                    : isStopped
                    ? Icons.fiber_manual_record_rounded
                    : Icons.mic_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),
          ),
        );
      },
    );
  }
}
