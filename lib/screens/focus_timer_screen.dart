import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/focus_model.dart';
import '../providers/focus_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/focus_session_tile.dart';
import '../widgets/section_header.dart';

/// Pomodoro Focus Timer and Session History screen powered by [FocusProvider].
///
/// Using a [StatelessWidget] backed by [FocusProvider] ensures the countdown
/// keeps running smoothly even when the user switches to other tabs.
class FocusTimerScreen extends StatelessWidget {
  const FocusTimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final focusProvider = context.watch<FocusProvider>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 820;
        final horizontalPadding = constraints.maxWidth >= 1100
            ? 28.0
            : (isDesktop ? 24.0 : 16.0);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _TimerControlCard(focusProvider: focusProvider),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 4,
                          child: _FocusStatsPanel(focusProvider: focusProvider),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _TimerControlCard(focusProvider: focusProvider),
                        const SizedBox(height: 16),
                        _FocusStatsPanel(focusProvider: focusProvider),
                      ],
                    ),
                  const SizedBox(height: 24),
                  const SectionHeader(
                    title: 'Recent Sessions',
                    subtitle:
                        'Completed study and break sessions stored on this device',
                  ),
                  const SizedBox(height: 12),
                  if (focusProvider.recentSessions.isEmpty)
                    _buildEmptySessionsState(focusProvider)
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: focusProvider.recentSessions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return FocusSessionTile(
                          session: focusProvider.recentSessions[index],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptySessionsState(FocusProvider focusProvider) {
    if (!focusProvider.isIdle) {
      return EmptyStateCard(
        icon: Icons.hourglass_bottom_rounded,
        title: 'Session in progress',
        message:
            'Your active ${focusProvider.sessionType.label.toLowerCase()} session will appear here automatically as soon as it finishes.',
      );
    }

    return EmptyStateCard(
      icon: Icons.history_toggle_off_rounded,
      title: 'No completed sessions yet',
      message:
          'Start a focus or break session to record it in your study log. Cancelled or reset runs are not saved.',
      actionLabel: 'Start ${focusProvider.sessionType.label}',
      actionIcon: Icons.play_arrow_rounded,
      onActionPressed: focusProvider.start,
    );
  }
}

class _TimerControlCard extends StatelessWidget {
  const _TimerControlCard({required this.focusProvider});

  final FocusProvider focusProvider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final activeType = focusProvider.sessionType;

    final Color statusColor;
    switch (focusProvider.status) {
      case FocusTimerStatus.running:
        statusColor = AppColors.success(theme.brightness);
      case FocusTimerStatus.paused:
        statusColor = AppColors.warning(theme.brightness);
      case FocusTimerStatus.idle:
        statusColor = colorScheme.primary;
    }

    final String primaryLabel;
    final IconData primaryIcon;
    final VoidCallback onPrimaryPressed;

    if (focusProvider.isRunning) {
      primaryLabel = 'Pause';
      primaryIcon = Icons.pause_rounded;
      onPrimaryPressed = () => focusProvider.pause();
    } else if (focusProvider.isPaused) {
      primaryLabel = 'Resume';
      primaryIcon = Icons.play_arrow_rounded;
      onPrimaryPressed = focusProvider.resume;
    } else {
      primaryLabel = 'Start';
      primaryIcon = Icons.play_arrow_rounded;
      onPrimaryPressed = focusProvider.start;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ringSize = constraints.maxWidth < 340
                ? 184.0
                : (constraints.maxWidth >= 460 ? 220.0 : 204.0);

            return Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: FocusSessionType.values.map((type) {
                    final minutes = focusProvider.durations.minutesFor(type);
                    return ChoiceChip(
                      label: Text('${type.label} • ${minutes}m'),
                      selected: type == activeType,
                      onSelected: (_) => focusProvider.selectSessionType(type),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    focusProvider.status.label,
                    style: textTheme.labelMedium?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: ringSize,
                  height: ringSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: ringSize,
                        height: ringSize,
                        child: CircularProgressIndicator(
                          value: focusProvider.progress,
                          strokeWidth: 12,
                          strokeCap: StrokeCap.round,
                          color: statusColor,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            focusProvider.formattedRemainingTime,
                            style: textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activeType.label,
                            style: textTheme.labelLarge?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  activeType.subtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: onPrimaryPressed,
                      icon: Icon(primaryIcon),
                      label: Text(primaryLabel),
                    ),
                    OutlinedButton.icon(
                      onPressed: focusProvider.isIdle
                          ? null
                          : focusProvider.reset,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FocusStatsPanel extends StatelessWidget {
  const _FocusStatsPanel({required this.focusProvider});

  final FocusProvider focusProvider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final streak = focusProvider.studyStreakDays;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Focus Summary',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _StatRow(
              icon: Icons.schedule_rounded,
              label: 'Study Time',
              value: focusProvider.formattedTodayStudyTime,
            ),
            const Divider(height: 24),
            _StatRow(
              icon: Icons.check_circle_outline_rounded,
              label: 'Focus Sessions',
              value:
                  '${focusProvider.todayCompletedFocusCount} / ${FocusProvider.dailyFocusGoal}',
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: focusProvider.todayGoalProgress,
                minHeight: 7,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: colorScheme.secondary,
              ),
            ),
            const Divider(height: 24),
            _StatRow(
              icon: Icons.coffee_outlined,
              label: 'Breaks Taken',
              value: '${focusProvider.todayCompletedBreakCount}',
            ),
            const Divider(height: 24),
            _StatRow(
              icon: Icons.local_fire_department_outlined,
              label: 'Study Streak',
              value: '$streak ${streak == 1 ? 'day' : 'days'}',
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Only completed Focus sessions count toward your daily study time. Breaks are tracked separately.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
