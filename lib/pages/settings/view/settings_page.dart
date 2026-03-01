import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/core/theme/theme_cubit.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/widgets/waveform_pulse.dart';
import 'package:notter/pages/settings/widgets/pulse_preview.dart';
import 'package:notter/pages/settings/widgets/raw_recordings_list.dart';

/// Page for application settings and developer tools.
class SettingsPage extends StatefulWidget {
  /// Creates a new instance of [SettingsPage].
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(context.l10n.settingsTitle),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.1),
                    colorScheme.surface,
                    colorScheme.secondary.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildSectionTitle(context, context.l10n.styleAndAppearance),
                const SizedBox(height: 16),
                _buildGlassCard(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: Text(context.l10n.themeModeLabel),
                        trailing: BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (context, mode) {
                            return DropdownButton<ThemeMode>(
                              value: mode,
                              underline: const SizedBox(),
                              items: [
                                DropdownMenuItem(
                                  value: ThemeMode.system,
                                  child: Text(context.l10n.systemTheme),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.light,
                                  child: Text(context.l10n.lightTheme),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.dark,
                                  child: Text(context.l10n.darkTheme),
                                ),
                              ],
                              onChanged: (newMode) {
                                if (newMode != null) {
                                  context.read<ThemeCubit>().updateTheme(
                                    newMode,
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                _buildSectionTitle(context, context.l10n.animationPreview),
                const SizedBox(height: 16),
                _buildGlassCard(
                  child: const Column(
                    children: [
                      SizedBox(height: 32),
                      WaveformPulse(),
                      SizedBox(height: 32),
                    ],
                  ),
                ),
                const RawRecordingsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        letterSpacing: 1.2,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: DecoratedBox(
          decoration: GlassStyles.glass(context: context, opacity: 0.05),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}
