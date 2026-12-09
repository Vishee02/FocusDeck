import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/focus_model.dart';
import '../providers/focus_provider.dart';

/// Settings card allowing users to customize and persist Pomodoro durations.
///
/// Updates take effect immediately when idle, or apply cleanly to the next
/// session when a timer is currently running or paused.
class FocusSettingsCard extends StatefulWidget {
  const FocusSettingsCard({super.key});

  @override
  State<FocusSettingsCard> createState() => _FocusSettingsCardState();
}

class _FocusSettingsCardState extends State<FocusSettingsCard> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _focusController;
  late final TextEditingController _shortBreakController;
  late final TextEditingController _longBreakController;
  late FocusDurations _lastSyncedDurations;

  @override
  void initState() {
    super.initState();
    final durations = context.read<FocusProvider>().durations;
    _lastSyncedDurations = durations;
    _focusController = TextEditingController(
      text: durations.focusMinutes.toString(),
    );
    _shortBreakController = TextEditingController(
      text: durations.shortBreakMinutes.toString(),
    );
    _longBreakController = TextEditingController(
      text: durations.longBreakMinutes.toString(),
    );
  }

  @override
  void dispose() {
    _focusController.dispose();
    _shortBreakController.dispose();
    _longBreakController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focusProvider = context.watch<FocusProvider>();
    final current = focusProvider.durations;
    if (current.focusMinutes != _lastSyncedDurations.focusMinutes ||
        current.shortBreakMinutes != _lastSyncedDurations.shortBreakMinutes ||
        current.longBreakMinutes != _lastSyncedDurations.longBreakMinutes) {
      _lastSyncedDurations = current;
      _focusController.text = current.focusMinutes.toString();
      _shortBreakController.text = current.shortBreakMinutes.toString();
      _longBreakController.text = current.longBreakMinutes.toString();
    }

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Focus Timer Durations',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                focusProvider.isIdle
                    ? 'Customize session lengths in minutes.'
                    : 'An active session is in progress. Changes apply to your next session.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final focusField = _DurationInputField(
                    controller: _focusController,
                    label: 'Focus (min)',
                    min: FocusDurations.minMinutes,
                    max: FocusDurations.maxFocusMinutes,
                  );
                  final shortField = _DurationInputField(
                    controller: _shortBreakController,
                    label: 'Short Break',
                    min: FocusDurations.minMinutes,
                    max: FocusDurations.maxBreakMinutes,
                  );
                  final longField = _DurationInputField(
                    controller: _longBreakController,
                    label: 'Long Break',
                    min: FocusDurations.minMinutes,
                    max: FocusDurations.maxBreakMinutes,
                  );

                  if (constraints.maxWidth >= 520) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: focusField),
                        const SizedBox(width: 12),
                        Expanded(child: shortField),
                        const SizedBox(width: 12),
                        Expanded(child: longField),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      focusField,
                      const SizedBox(height: 12),
                      shortField,
                      const SizedBox(height: 12),
                      longField,
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: _saveDurations,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Save Durations'),
                  ),
                  OutlinedButton(
                    onPressed: _resetDefaults,
                    child: const Text('Reset Defaults'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveDurations() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final focusProvider = context.read<FocusProvider>();
    final wasActive = !focusProvider.isIdle;
    final newDurations = FocusDurations(
      focusMinutes: int.parse(_focusController.text.trim()),
      shortBreakMinutes: int.parse(_shortBreakController.text.trim()),
      longBreakMinutes: int.parse(_longBreakController.text.trim()),
    );

    await focusProvider.updateDurations(newDurations);
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasActive
                ? 'Durations saved. New lengths will apply to your next session.'
                : 'Focus timer durations updated.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _resetDefaults() async {
    const defaults = FocusDurations();
    _focusController.text = defaults.focusMinutes.toString();
    _shortBreakController.text = defaults.shortBreakMinutes.toString();
    _longBreakController.text = defaults.longBreakMinutes.toString();

    final focusProvider = context.read<FocusProvider>();
    final wasActive = !focusProvider.isIdle;
    await focusProvider.updateDurations(defaults);
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasActive
                ? 'Default durations restored for your next session.'
                : 'Default durations restored (25m / 5m / 15m).',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _DurationInputField extends StatelessWidget {
  const _DurationInputField({
    required this.controller,
    required this.label,
    required this.min,
    required this.max,
  });

  final TextEditingController controller;
  final String label;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, suffixText: 'min'),
      validator: (value) {
        final parsed = int.tryParse(value?.trim() ?? '');
        if (parsed == null || parsed < min || parsed > max) {
          return 'Enter $min–$max min';
        }
        return null;
      },
    );
  }
}
