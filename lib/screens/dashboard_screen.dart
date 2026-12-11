import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/focus_provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/focus_overview_card.dart';
import '../widgets/quick_actions_card.dart';
import '../widgets/summary_stat_card.dart';
import '../widgets/task_form_dialog.dart';
import '../widgets/upcoming_deadlines_card.dart';

/// Main overview screen displaying live task statistics from `TaskProvider`
/// and live focus session metrics from `FocusProvider`.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigateToTab});

  /// Callback used by quick action buttons to switch navigation tabs.
  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final focusProvider = context.watch<FocusProvider>();
    final isDarkMode = themeProvider.isDarkActive(context);
    final brightness = Theme.of(context).brightness;

    final totalTasks = taskProvider.totalTasks;
    final completedTasks = taskProvider.completedTasks;
    final pendingTasks = taskProvider.pendingTasks;
    final overdueTasks = taskProvider.overdueTasks;
    final completionPercentage = taskProvider.completionPercentage;
    final upcomingDeadlines = taskProvider.upcomingDeadlines;
    final todayStudyTime = focusProvider.formattedTodayStudyTime;
    final completedSessionsToday = focusProvider.todayCompletedFocusCount;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 860;
        final isMobile = constraints.maxWidth < 600;
        final horizontalPadding = constraints.maxWidth >= 1100
            ? 28.0
            : (isDesktop ? 24.0 : 16.0);
        final sectionGap = isMobile ? 14.0 : 20.0;

        final focusOverviewCard = FocusOverviewCard(
          todayStudyTime: todayStudyTime,
          completedSessionsToday: completedSessionsToday,
          dailyGoalSessions: FocusProvider.dailyFocusGoal,
          streakDays: focusProvider.studyStreakDays,
          goalProgress: focusProvider.todayGoalProgress,
          timerStatus: focusProvider.status,
          activeSessionLabel: focusProvider.sessionType.label,
          formattedRemainingTime: focusProvider.formattedRemainingTime,
          onOpenFocusTimer: () => onNavigateToTab(2),
          compact: isMobile,
        );

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: isMobile ? 16 : 22,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WelcomeHeader(
                    pendingTasks: pendingTasks,
                    overdueTasks: overdueTasks,
                    totalTasks: totalTasks,
                    compact: isMobile,
                  ),
                  SizedBox(height: sectionGap),
                  _StatCardsGrid(
                    totalTasks: totalTasks,
                    completedTasks: completedTasks,
                    pendingTasks: pendingTasks,
                    overdueTasks: overdueTasks,
                    completionPercentage: completionPercentage,
                    todayStudyTime: todayStudyTime,
                    completedSessionsToday: completedSessionsToday,
                    dailyGoalSessions: FocusProvider.dailyFocusGoal,
                    brightness: brightness,
                  ),
                  SizedBox(height: sectionGap),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: Column(
                            children: [
                              DailyProgressCard(
                                completedTasks: completedTasks,
                                totalTasks: totalTasks,
                                overdueTasks: overdueTasks,
                              ),
                              const SizedBox(height: 20),
                              UpcomingDeadlinesSection(
                                deadlines: upcomingDeadlines,
                                totalTasks: totalTasks,
                                onViewAllTasks: () => onNavigateToTab(1),
                                onAddTask: () => showTaskFormModal(context),
                                onToggleTask: (task) =>
                                    taskProvider.toggleTaskStatus(task.id),
                                onEditTask: (task) => showTaskFormModal(
                                  context,
                                  existingTask: task,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              QuickActionsCard(
                                onAddTask: () => showTaskFormModal(context),
                                onStartFocus: () => onNavigateToTab(2),
                                onViewTasks: () => onNavigateToTab(1),
                                onToggleTheme: () =>
                                    themeProvider.toggleTheme(context),
                                isDarkMode: isDarkMode,
                              ),
                              const SizedBox(height: 20),
                              focusOverviewCard,
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        DailyProgressCard(
                          completedTasks: completedTasks,
                          totalTasks: totalTasks,
                          overdueTasks: overdueTasks,
                          compact: isMobile,
                        ),
                        SizedBox(height: sectionGap),
                        QuickActionsCard(
                          onAddTask: () => showTaskFormModal(context),
                          onStartFocus: () => onNavigateToTab(2),
                          onViewTasks: () => onNavigateToTab(1),
                          onToggleTheme: () =>
                              themeProvider.toggleTheme(context),
                          isDarkMode: isDarkMode,
                          compact: isMobile,
                        ),
                        SizedBox(height: sectionGap),
                        focusOverviewCard,
                        SizedBox(height: sectionGap + 4),
                        UpcomingDeadlinesSection(
                          deadlines: upcomingDeadlines,
                          totalTasks: totalTasks,
                          onViewAllTasks: () => onNavigateToTab(1),
                          onAddTask: () => showTaskFormModal(context),
                          onToggleTask: (task) =>
                              taskProvider.toggleTaskStatus(task.id),
                          onEditTask: (task) =>
                              showTaskFormModal(context, existingTask: task),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({
    required this.pendingTasks,
    required this.overdueTasks,
    required this.totalTasks,
    required this.compact,
  });

  final int pendingTasks;
  final int overdueTasks;
  final int totalTasks;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, MMMM d, y').format(now);
    final greeting = _greetingForHour(now.hour);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final String statusText;
    final Color pillBackground;
    final Color pillForeground;
    final IconData statusIcon;

    if (overdueTasks > 0) {
      final danger = AppColors.danger(theme.brightness);
      statusText = '$overdueTasks overdue';
      pillBackground = danger.withValues(alpha: 0.14);
      pillForeground = danger;
      statusIcon = Icons.warning_amber_rounded;
    } else if (totalTasks == 0) {
      statusText = 'Ready to plan';
      pillBackground = colorScheme.tertiaryContainer;
      pillForeground = colorScheme.onTertiaryContainer;
      statusIcon = Icons.school_outlined;
    } else if (pendingTasks == 0) {
      final success = AppColors.success(theme.brightness);
      statusText = 'All tasks done';
      pillBackground = success.withValues(alpha: 0.14);
      pillForeground = success;
      statusIcon = Icons.check_circle_outline_rounded;
    } else {
      statusText = '$pendingTasks due soon';
      pillBackground = colorScheme.primaryContainer;
      pillForeground = colorScheme.onPrimaryContainer;
      statusIcon = Icons.event_note_outlined;
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 20),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(compact ? 10 : 12),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _iconForHour(now.hour),
                      size: compact ? 20 : 24,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$greeting, Student',
                          style:
                              (compact
                                      ? textTheme.titleLarge
                                      : textTheme.headlineSmall)
                                  ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formattedDate,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: pillBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 17, color: pillForeground),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: textTheme.labelMedium?.copyWith(
                        color: pillForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greetingForHour(int hour) {
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  IconData _iconForHour(int hour) {
    if (hour < 12) {
      return Icons.wb_sunny_outlined;
    }
    if (hour < 17) {
      return Icons.light_mode_outlined;
    }
    return Icons.nights_stay_outlined;
  }
}

class _StatCardsGrid extends StatelessWidget {
  const _StatCardsGrid({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.completionPercentage,
    required this.todayStudyTime,
    required this.completedSessionsToday,
    required this.dailyGoalSessions,
    required this.brightness,
  });

  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int completionPercentage;
  final String todayStudyTime;
  final int completedSessionsToday;
  final int dailyGoalSessions;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        final gap = isCompact ? 10.0 : 14.0;

        final totalCard = SummaryStatCard(
          label: 'Total Tasks',
          value: '$totalTasks',
          subtitle: totalTasks == 0
              ? 'Ready to plan'
              : '$completionPercentage% completed',
          icon: Icons.assignment_outlined,
          accentColor: AppColors.info(brightness),
          compact: isCompact,
        );
        final completedCard = SummaryStatCard(
          label: 'Completed',
          value: '$completedTasks',
          subtitle: totalTasks == 0
              ? 'No tasks yet'
              : '$completedTasks of $totalTasks done',
          icon: Icons.check_circle_outline_rounded,
          accentColor: AppColors.success(brightness),
          compact: isCompact,
        );
        final pendingCard = SummaryStatCard(
          label: 'Pending',
          value: '$pendingTasks',
          subtitle: overdueTasks > 0 ? '$overdueTasks overdue' : 'On schedule',
          icon: Icons.pending_actions_rounded,
          accentColor: overdueTasks > 0
              ? AppColors.danger(brightness)
              : AppColors.warning(brightness),
          compact: isCompact,
        );
        final focusCard = SummaryStatCard(
          label: 'Study Today',
          value: todayStudyTime,
          subtitle: '$completedSessionsToday/$dailyGoalSessions focus goal',
          icon: Icons.timelapse_rounded,
          accentColor: colorScheme.tertiary,
          compact: isCompact,
        );

        // 4 cards in one row on wide desktop; 2x2 grid on tablet and mobile so
        // cards stay spacious and labels never get squeezed on small screens.
        if (constraints.maxWidth >= 900) {
          return Row(
            children: [
              Expanded(child: totalCard),
              SizedBox(width: gap),
              Expanded(child: completedCard),
              SizedBox(width: gap),
              Expanded(child: pendingCard),
              SizedBox(width: gap),
              Expanded(child: focusCard),
            ],
          );
        }

        if (constraints.maxWidth >= 300) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: totalCard),
                  SizedBox(width: gap),
                  Expanded(child: completedCard),
                ],
              ),
              SizedBox(height: gap),
              Row(
                children: [
                  Expanded(child: pendingCard),
                  SizedBox(width: gap),
                  Expanded(child: focusCard),
                ],
              ),
            ],
          );
        }

        return Column(
          children: [
            totalCard,
            const SizedBox(height: 10),
            completedCard,
            const SizedBox(height: 10),
            pendingCard,
            const SizedBox(height: 10),
            focusCard,
          ],
        );
      },
    );
  }
}
