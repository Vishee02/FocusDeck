import 'package:flutter/material.dart';

/// Centralized color palette for FocusDeck.
///
/// Keeping colors in one file ensures consistent branding across both the
/// clean light theme and the blueish dark theme.
class AppColors {
  // Private constructor prevents accidental instantiation of this utility class.
  const AppColors._();

  // ---------------------------------------------------------------------------
  // Light Theme Palette (Clean, crisp, high readability)
  // ---------------------------------------------------------------------------
  static const Color lightPrimary = Color(0xFF2563EB);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFDBEAFE);
  static const Color lightOnPrimaryContainer = Color(0xFF1E3A8A);

  static const Color lightSecondary = Color(0xFF0284C7);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFE0F2FE);
  static const Color lightOnSecondaryContainer = Color(0xFF0C4A6E);

  static const Color lightTertiary = Color(0xFF4F46E5);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);

  static const Color lightBackground = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF1F5F9);
  static const Color lightSurfaceHigh = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // ---------------------------------------------------------------------------
  // Blueish Dark Theme Palette (Midnight navy surfaces + sky-blue accents)
  // ---------------------------------------------------------------------------
  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkOnPrimary = Color(0xFF061B3A);
  static const Color darkPrimaryContainer = Color(0xFF1E4478);
  static const Color darkOnPrimaryContainer = Color(0xFFF0F6FF);

  static const Color darkSecondary = Color(0xFF38BDF8);
  static const Color darkOnSecondary = Color(0xFF052236);
  static const Color darkSecondaryContainer = Color(0xFF164A70);
  static const Color darkOnSecondaryContainer = Color(0xFFE0F2FE);

  static const Color darkTertiary = Color(0xFF818CF8);
  static const Color darkOnTertiary = Color(0xFF111844);

  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF111B2E);
  static const Color darkSurfaceLow = Color(0xFF16233B);
  static const Color darkSurfaceHigh = Color(0xFF1E2F4D);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF263859);

  // ---------------------------------------------------------------------------
  // Semantic Status Colors (Adapts per brightness for clear contrast)
  // ---------------------------------------------------------------------------
  static Color success(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF34D399)
        : const Color(0xFF059669);
  }

  static Color warning(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFFBBF24)
        : const Color(0xFFD97706);
  }

  static Color danger(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFF87171)
        : const Color(0xFFDC2626);
  }

  static Color info(Brightness brightness) {
    return brightness == Brightness.dark ? darkPrimary : lightPrimary;
  }
}
