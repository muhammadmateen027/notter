import 'dart:async';
import 'package:flutter/material.dart';

/// An animated waveform pulse to display during recording.
class WaveformPulse extends StatefulWidget {
  /// Creates a new instance of [WaveformPulse].
  const WaveformPulse({super.key});

  @override
  State<WaveformPulse> createState() => _WaveformPulseState();
}

class _WaveformPulseState extends State<WaveformPulse>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    unawaited(_controller.repeat(reverse: true));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 32, // Fixed height to prevent view shaking
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(7, (i) {
              final phase = (i / 7 + _controller.value) % 1.0;
              final height = 6.0 + 20.0 * (0.5 - (phase - 0.5).abs()) * 2;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: 5,
                  height: height,
                  decoration: BoxDecoration(
                    color: colorScheme.error.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
