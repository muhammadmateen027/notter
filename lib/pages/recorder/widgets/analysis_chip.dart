import 'package:flutter/material.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/l10n.dart';

/// An individual chip for an [AnalysisType].
class AnalysisChip extends StatelessWidget {
  /// Creates a new instance of [AnalysisChip].
  const AnalysisChip({
    required this.type,
    required this.icon,
    required this.selected,
    required this.disabled,
    required this.onTap,
    super.key,
  });

  /// The analysis type this chip represents.
  final AnalysisType type;

  /// The icon to display on the chip.
  final IconData icon;

  /// Whether the chip is currently selected.
  final bool selected;

  /// Whether the chip is disabled.
  final bool disabled;

  /// Callback when the chip is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected
            ? colorScheme.primary
            : colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: selected
              ? colorScheme.primary
              : colorScheme.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: disabled ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? Colors.white : colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  type.label(context),
                  style: TextStyle(
                    color: selected ? Colors.white : colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
