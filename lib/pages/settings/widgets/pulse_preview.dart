import 'dart:async';
import 'package:flutter/material.dart';

/// A simple pulsing animation widget to preview recording status.
class RecordingPulsePreview extends StatefulWidget {
  /// Creates a new instance of [RecordingPulsePreview].
  const RecordingPulsePreview({super.key});

  @override
  State<RecordingPulsePreview> createState() => _RecordingPulsePreviewState();
}

class _RecordingPulsePreviewState extends State<RecordingPulsePreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    unawaited(_controller.repeat().catchError((Object e) {}));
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
