import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/recorder/widgets/analysis_chip.dart';
import 'package:notter/pages/recorder/widgets/analysis_details_sheet.dart';

/// A section that allows the user to select analysis types.
class AnalysisChipsSection extends StatelessWidget {
  /// Creates a new instance of [AnalysisChipsSection].
  const AnalysisChipsSection({required this.state, super.key});

  /// The current state of the recorder.
  final RecorderState state;

  static const Map<AnalysisType, IconData> _chipIcons = {
    AnalysisType.transcript: Icons.text_snippet_outlined,
    AnalysisType.notesAndTodo: Icons.sticky_note_2_outlined,
    AnalysisType.tasks: Icons.checklist_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isBusy = state.status == RecorderStatus.sending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.analysisTypeHeader,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.4,
            color: colorScheme.onSurface.withValues(alpha: 0.5),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: AnalysisType.values.map((type) {
            final selected = state.selectedTypes.contains(type);
            return AnalysisChip(
              type: type,
              icon: _chipIcons[type]!,
              selected: selected,
              disabled: isBusy,
              onTap: () => _showChipContext(context, type, selected),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _showChipContext(
    BuildContext context,
    AnalysisType type,
    bool alreadySelected,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final bloc = context.read<RecorderBloc>();

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (ctx) {
          return AnalysisDetailsSheet(
            type: type,
            icon: _chipIcons[type]!,
            alreadySelected: alreadySelected,
            onToggle: () {
              bloc.add(RecorderTypeToggled(type));
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }
}
