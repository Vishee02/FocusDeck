import 'package:flutter/material.dart';

/// Renders the FocusDeck square application icon cleanly in both light and
/// dark themes, with a subtle built-in fallback if the asset is unavailable.
class FocusDeckLogo extends StatelessWidget {
  const FocusDeckLogo({super.key, this.size = 40, this.borderRadius = 11});

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final innerRadius = (borderRadius - 1).clamp(0.0, borderRadius);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        // Thin border keeps the dark-navy icon crisp against both light and
        // dark surfaces without altering the original icon artwork.
        border: Border.all(
          color: isDark
              ? colorScheme.primary.withValues(alpha: 0.35)
              : colorScheme.outlineVariant,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: Image.asset(
          'assets/icons/focusdeck_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: colorScheme.primaryContainer,
              alignment: Alignment.center,
              child: Icon(
                Icons.timer_outlined,
                size: size * 0.56,
                color: colorScheme.onPrimaryContainer,
              ),
            );
          },
        ),
      ),
    );
  }
}
