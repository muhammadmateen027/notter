import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/history/repository/history_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/history/view/history_page.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/settings/view/settings_page.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Entry point — provides BLoC and wraps the main shell
// ─────────────────────────────────────────────────────────────────────────────
/// Main page for the recorder, which hosts the [RecorderView].
class RecorderPage extends StatelessWidget {
  /// Creates a new instance of [RecorderPage].
  const RecorderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecorderBloc(
        audioRepository: context.read<AudioRepository>(),
        transcriptionRepository: context.read<TranscriptionRepository>(),
        historyRepository: context.read<HistoryRepository>(),
      ),
      child: const _MainShell(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main shell — bottom nav + IndexedStack body
// ─────────────────────────────────────────────────────────────────────────────
class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _selectedIndex = 1; // 0=History | 1=Recorder | 2=Settings

  static const List<Widget> _pages = [
    HistoryPage(),
    RecorderView(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: _BottomBar(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        isDark: isDark,
        colorScheme: colorScheme,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Glass bottom bar
// ─────────────────────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.selectedIndex,
    required this.onTap,
    required this.isDark,
    required this.colorScheme,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isDark;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecorderBloc, RecorderState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                  color: (isDark ? Colors.white : Colors.black).withValues(
                    alpha: 0.08,
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: (isDark ? Colors.white : Colors.black).withValues(
                      alpha: 0.1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        icon: Icons.history_rounded,
                        label: context.l10n.historyTitle,
                        selected: selectedIndex == 0,
                        onTap: () => onTap(0),
                        colorScheme: colorScheme,
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.home_rounded,
                        label: context.l10n.homeTitle,
                        selected: selectedIndex == 1,
                        onTap: () => onTap(1),
                        colorScheme: colorScheme,
                      ),
                    ),
                    Expanded(
                      child: _NavItem(
                        icon: Icons.settings_rounded,
                        label: context.l10n.settingsTitle,
                        selected: selectedIndex == 2,
                        onTap: () => onTap(2),
                        colorScheme: colorScheme,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colorScheme,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const StadiumBorder(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.4),
            size: 24,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected
                  ? colorScheme.primary
                  : colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Recorder View
// ─────────────────────────────────────────────────────────────────────────────
/// The main view for the audio recorder and analysis status.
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
                          _StatusCard(state: state),
                          const SizedBox(height: 32),
                          _AnalysisChipsSection(state: state),
                          const SizedBox(height: 20),
                          if (state.status == RecorderStatus.stopped)
                            _SendButton(canSend: state.canSend),
                          if (state.status == RecorderStatus.success &&
                              state.results.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _ResultsSection(results: state.results),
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

// ─────────────────────────────────────────────────────────────────────────────
// Main Record Button (Inside page)
// ─────────────────────────────────────────────────────────────────────────────
class _MainRecordButton extends StatelessWidget {
  const _MainRecordButton();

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

// ─────────────────────────────────────────────────────────────────────────────
// Status card
// ─────────────────────────────────────────────────────────────────────────────
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state});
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
                const _WaveformPulse(),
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
              const _MainRecordButton(),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Analysis type chips section
// ─────────────────────────────────────────────────────────────────────────────
class _AnalysisChipsSection extends StatelessWidget {
  const _AnalysisChipsSection({required this.state});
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
            return _AnalysisChip(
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
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const SizedBox(width: 40, height: 4),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          _chipIcons[type],
                          color: colorScheme.primary,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      type.label(context),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  type.description(context),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      bloc.add(RecorderTypeToggled(type));
                      Navigator.pop(ctx);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: alreadySelected
                          ? colorScheme.error
                          : colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      alreadySelected
                          ? context.l10n.deselect
                          : context.l10n.select,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AnalysisChip extends StatelessWidget {
  const _AnalysisChip({
    required this.type,
    required this.icon,
    required this.selected,
    required this.disabled,
    required this.onTap,
  });

  final AnalysisType type;
  final IconData icon;
  final bool selected;
  final bool disabled;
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

// ─────────────────────────────────────────────────────────────────────────────
// Send Button
// ─────────────────────────────────────────────────────────────────────────────
class _SendButton extends StatelessWidget {
  const _SendButton({required this.canSend});
  final bool canSend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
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
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Results section
// ─────────────────────────────────────────────────────────────────────────────
class _ResultsSection extends StatelessWidget {
  const _ResultsSection({required this.results});
  final List<AnalysisResult> results;

  static const Map<AnalysisType, IconData> _icons = {
    AnalysisType.transcript: Icons.text_snippet_outlined,
    AnalysisType.notesAndTodo: Icons.sticky_note_2_outlined,
    AnalysisType.tasks: Icons.checklist_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: results
          .map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _ResultCard(result: r, icon: _icons[r.type]!),
            ),
          )
          .toList(),
    );
  }
}

class _ResultCard extends StatefulWidget {
  const _ResultCard({required this.result, required this.icon});
  final AnalysisResult result;
  final IconData icon;

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: DecoratedBox(
          decoration: GlassStyles.glass(context: context, opacity: 0.08),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          widget.icon,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.result.type.label(context).toUpperCase(),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        tooltip: context.l10n.copyTooltip,
                        onPressed: () async {
                          await _copyToClipboard(
                            context,
                            widget.result.content,
                          );
                        },
                      ),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: colorScheme.onSurface.withValues(alpha: 0.5),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              // Body
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 250),
                crossFadeState: _expanded
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      widget.result.content,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(height: 1.65),
                    ),
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyToClipboard(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.copiedFeedback(widget.result.type.label(context)),
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated waveform pulse during recording
// ─────────────────────────────────────────────────────────────────────────────
class _WaveformPulse extends StatefulWidget {
  const _WaveformPulse();

  @override
  State<_WaveformPulse> createState() => _WaveformPulseState();
}

class _WaveformPulseState extends State<_WaveformPulse>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    unawaited(_controller.repeat());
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
    return AnimatedBuilder(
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
    );
  }
}
