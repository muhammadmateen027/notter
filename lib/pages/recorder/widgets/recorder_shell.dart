import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/history/view/history_page.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/recorder/widgets/recorder_view.dart';
import 'package:notter/pages/settings/view/settings_page.dart';

/// The main shell of the recorder application, providing navigation.
class MainShell extends StatefulWidget {
  /// Creates a new instance of [MainShell].
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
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
      bottomNavigationBar: BottomBar(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        isDark: isDark,
        colorScheme: colorScheme,
      ),
    );
  }
}

/// A glassmorphic bottom navigation bar.
class BottomBar extends StatelessWidget {
  /// Creates a new instance of [BottomBar].
  const BottomBar({
    required this.selectedIndex,
    required this.onTap,
    required this.isDark,
    required this.colorScheme,
    super.key,
  });

  /// The index of the currently selected item.
  final int selectedIndex;

  /// Callback when an item is tapped.
  final ValueChanged<int> onTap;

  /// Whether the current theme is dark.
  final bool isDark;

  /// The color scheme to use for styling.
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
                      child: NavItem(
                        icon: Icons.history_rounded,
                        label: context.l10n.historyTitle,
                        selected: selectedIndex == 0,
                        onTap: () => onTap(0),
                        colorScheme: colorScheme,
                      ),
                    ),
                    Expanded(
                      child: NavItem(
                        icon: Icons.home_rounded,
                        label: context.l10n.homeTitle,
                        selected: selectedIndex == 1,
                        onTap: () => onTap(1),
                        colorScheme: colorScheme,
                      ),
                    ),
                    Expanded(
                      child: NavItem(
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

/// An individual navigation item in the [BottomBar].
class NavItem extends StatelessWidget {
  /// Creates a new instance of [NavItem].
  const NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colorScheme,
    super.key,
  });

  /// The icon to display.
  final IconData icon;

  /// The label to display.
  final String label;

  /// Whether this item is selected.
  final bool selected;

  /// Callback when the item is tapped.
  final VoidCallback onTap;

  /// The color scheme to use for styling.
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
