import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/focus_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/focusdeck_logo.dart';
import 'dashboard_screen.dart';
import 'focus_timer_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';

/// Root navigation shell that adapts automatically to mobile and desktop sizes.
///
/// Observes app lifecycle events via [WidgetsBindingObserver] so the Pomodoro
/// timer recalculates remaining time immediately when returning from background,
/// and surfaces completion alerts across any active tab.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  int _lastHandledCompletionCounter = 0;

  static const List<_NavDestination> _destinations = [
    _NavDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
    ),
    _NavDestination(
      label: 'Tasks',
      icon: Icons.checklist_outlined,
      selectedIcon: Icons.checklist_rounded,
    ),
    _NavDestination(
      label: 'Focus',
      icon: Icons.timer_outlined,
      selectedIcon: Icons.timer_rounded,
    ),
    _NavDestination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Recalculate remaining time against the target timestamp after resume.
      context.read<FocusProvider>().syncWithClock();
    }
  }

  void _onDestinationSelected(int index) {
    if (_selectedIndex == index) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  void _checkForSessionCompletion(FocusProvider focusProvider) {
    final counter = focusProvider.completionCounter;
    final completed = focusProvider.lastCompletedSession;
    if (counter <= _lastHandledCompletionCounter || completed == null) {
      return;
    }

    _lastHandledCompletionCounter = counter;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final message = completed.sessionType.countsAsStudyTime
          ? 'Focus session complete! ${completed.durationMinutes} min added to today\'s study time.'
          : '${completed.sessionType.label} complete! Ready for your next focus session.';

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final focusProvider = context.watch<FocusProvider>();
    _checkForSessionCompletion(focusProvider);

    final isDark = themeProvider.isDarkActive(context);
    final isTimerRunning = focusProvider.isRunning;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timerColor = isTimerRunning
        ? AppColors.success(theme.brightness)
        : AppColors.warning(theme.brightness);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 600;
        final isExtendedSidebar = constraints.maxWidth >= 960;

        return Scaffold(
          appBar: AppBar(
            title: _selectedIndex == 0 && !isExtendedSidebar
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FocusDeckLogo(size: 30, borderRadius: 8),
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'FocusDeck',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : Text(_destinations[_selectedIndex].label),
            actions: [
              // On tablet/desktop, show a clickable live timer pill outside the Focus tab.
              if (isDesktop && !focusProvider.isIdle && _selectedIndex != 2)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Tooltip(
                    message: 'Open active Focus Timer',
                    child: Material(
                      color: timerColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        onTap: () => _onDestinationSelected(2),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isTimerRunning
                                    ? Icons.timer_rounded
                                    : Icons.pause_circle_outline_rounded,
                                size: 16,
                                color: timerColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${focusProvider.sessionType.label} • ${focusProvider.formattedRemainingTime}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: timerColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: isDark
                      ? 'Switch to light theme'
                      : 'Switch to dark theme',
                  onPressed: () => themeProvider.toggleTheme(context),
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                thickness: 1,
                color: colorScheme.outlineVariant,
              ),
            ),
          ),
          body: isDesktop
              ? Row(
                  children: [
                    LayoutBuilder(
                      builder: (context, railConstraints) {
                        final isShortSidebar = railConstraints.maxHeight < 460;
                        final textScale = MediaQuery.textScalerOf(
                          context,
                        ).scale(1.0);
                        // Give NavigationRail a bounded minimum height and wrap
                        // it in a scroll view so short windows never overflow.
                        final baseMinHeight = isExtendedSidebar ? 404.0 : 416.0;
                        final minRailHeight =
                            baseMinHeight * (textScale > 1.0 ? textScale : 1.0);
                        final targetHeight = math.max(
                          railConstraints.maxHeight,
                          minRailHeight,
                        );

                        return SingleChildScrollView(
                          child: SizedBox(
                            height: targetHeight,
                            child: NavigationRail(
                              selectedIndex: _selectedIndex,
                              onDestinationSelected: _onDestinationSelected,
                              extended: isExtendedSidebar,
                              minWidth: 72,
                              minExtendedWidth: 244,
                              // Flutter requires NavigationRailLabelType.none when extended is true.
                              labelType: isExtendedSidebar
                                  ? NavigationRailLabelType.none
                                  : NavigationRailLabelType.all,
                              leading: _SidebarBrandHeader(
                                extended: isExtendedSidebar,
                                compact: isShortSidebar,
                              ),
                              destinations: _destinations.asMap().entries.map((
                                entry,
                              ) {
                                final index = entry.key;
                                final item = entry.value;
                                final showDot = index == 2 && isTimerRunning;
                                return NavigationRailDestination(
                                  icon: Badge(
                                    isLabelVisible: showDot,
                                    child: Icon(item.icon),
                                  ),
                                  selectedIcon: Badge(
                                    isLabelVisible: showDot,
                                    child: Icon(item.selectedIcon),
                                  ),
                                  label: Text(item.label),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: colorScheme.outlineVariant,
                    ),
                    Expanded(child: _buildScreenContainer()),
                  ],
                )
              : _buildScreenContainer(),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onDestinationSelected,
                  destinations: _destinations.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final showDot = index == 2 && isTimerRunning;
                    return NavigationDestination(
                      icon: Badge(
                        isLabelVisible: showDot,
                        child: Icon(item.icon),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: showDot,
                        child: Icon(item.selectedIcon),
                      ),
                      label: item.label,
                    );
                  }).toList(),
                ),
        );
      },
    );
  }

  /// Wraps the active screen in [AnimatedSwitcher] for smooth tab transitions
  /// while ensuring content fills the available height from the top.
  Widget _buildScreenContainer() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: SizedBox.expand(
        key: ValueKey<int>(_selectedIndex),
        child: _buildCurrentScreen(),
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return DashboardScreen(onNavigateToTab: _onDestinationSelected);
      case 1:
        return const TasksScreen();
      case 2:
        return const FocusTimerScreen();
      case 3:
        return const SettingsScreen();
      default:
        return DashboardScreen(onNavigateToTab: _onDestinationSelected);
    }
  }
}

class _SidebarBrandHeader extends StatelessWidget {
  const _SidebarBrandHeader({required this.extended, required this.compact});

  final bool extended;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final logoSize = compact ? 36.0 : 42.0;

    if (!extended) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 6 : 12),
        child: Tooltip(
          message: 'FocusDeck — Plan smarter. Focus better.',
          child: FocusDeckLogo(size: logoSize, borderRadius: 11),
        ),
      );
    }

    return SizedBox(
      width: 220,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              4,
              compact ? 4 : 8,
              4,
              compact ? 10 : 14,
            ),
            child: Row(
              children: [
                FocusDeckLogo(size: logoSize, borderRadius: 11),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FocusDeck',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Plan smarter. Focus better.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: colorScheme.outlineVariant),
          SizedBox(height: compact ? 4 : 8),
        ],
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
