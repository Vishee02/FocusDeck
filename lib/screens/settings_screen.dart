import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/focus_provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/focus_settings_card.dart';
import '../widgets/focusdeck_logo.dart';

/// Application settings screen powered by [ThemeProvider], [TaskProvider], and
/// [FocusProvider].
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final focusProvider = context.watch<FocusProvider>();
    final isDark = themeProvider.isDarkActive(context);
    final taskCount = taskProvider.totalTasks;
    final sessionCount = focusProvider.sessions.length;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final appearanceCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Appearance',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              ),
              title: const Text('Blueish Dark Theme'),
              subtitle: Text('Active mode: ${themeProvider.themeModeLabel}'),
              value: isDark,
              onChanged: (_) => themeProvider.toggleTheme(context),
            ),
            const Divider(height: 24),
            Text(
              'Theme Mode',
              style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('System'),
                  avatar: const Icon(Icons.brightness_auto_outlined, size: 18),
                  showCheckmark: false,
                  selected: themeProvider.themeMode == ThemeMode.system,
                  onSelected: (_) =>
                      themeProvider.setThemeMode(ThemeMode.system),
                ),
                ChoiceChip(
                  label: const Text('Light'),
                  avatar: const Icon(Icons.light_mode_outlined, size: 18),
                  showCheckmark: false,
                  selected: themeProvider.themeMode == ThemeMode.light,
                  onSelected: (_) =>
                      themeProvider.setThemeMode(ThemeMode.light),
                ),
                ChoiceChip(
                  label: const Text('Dark'),
                  avatar: const Icon(Icons.dark_mode_outlined, size: 18),
                  showCheckmark: false,
                  selected: themeProvider.themeMode == ThemeMode.dark,
                  onSelected: (_) => themeProvider.setThemeMode(ThemeMode.dark),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final storageCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Local Storage',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.save_outlined),
              title: const Text('Tasks Stored Locally'),
              subtitle: Text(
                '$taskCount ${taskCount == 1 ? 'task' : 'tasks'} persisted on this device',
              ),
            ),
            const Divider(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: const Text('Focus Sessions Logged'),
              subtitle: Text(
                '$sessionCount ${sessionCount == 1 ? 'session' : 'sessions'} saved on this device',
              ),
            ),
          ],
        ),
      ),
    );

    final aboutCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About Application',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const FocusDeckLogo(size: 46, borderRadius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FocusDeck',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Plan smarter. Focus better.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            const _InfoLine(label: 'App Name', value: 'FocusDeck'),
            const SizedBox(height: 8),
            const _InfoLine(
              label: 'Category',
              value: 'Productivity and Task Management',
            ),
            const SizedBox(height: 8),
            const _InfoLine(
              label: 'Developer',
              value: 'Vishesh Mani Tripathi',
            ),
            const SizedBox(height: 8),
            const _InfoLine(label: 'Version', value: '1.0.0'),
            const SizedBox(height: 8),
            const _InfoLine(label: 'Framework', value: 'Flutter'),
            const SizedBox(height: 8),
            const _InfoLine(label: 'Language', value: 'Dart'),
            const SizedBox(height: 8),
            const _InfoLine(label: 'State Management', value: 'Provider'),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTwoColumn = constraints.maxWidth >= 900;
        final isWide = constraints.maxWidth >= 600;
        final horizontalPadding = constraints.maxWidth >= 1100
            ? 28.0
            : (isWide ? 24.0 : 16.0);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isTwoColumn ? 1120 : 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Settings',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Customize appearance, focus timer durations, and view app details',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Two-column desktop layout keeps preferences and app details
                  // balanced; narrow viewports stack cards vertically.
                  if (isTwoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              appearanceCard,
                              const SizedBox(height: 16),
                              const FocusSettingsCard(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              storageCard,
                              const SizedBox(height: 16),
                              aboutCard,
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        appearanceCard,
                        const SizedBox(height: 16),
                        const FocusSettingsCard(),
                        const SizedBox(height: 16),
                        storageCard,
                        const SizedBox(height: 16),
                        aboutCard,
                      ],
                    ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      'Developed by Vishesh Mani Tripathi',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
