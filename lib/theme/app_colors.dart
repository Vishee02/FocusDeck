import 'package:flutter/material.dart';

/// Centralized nature-inspired color palette for FocusDeck.
///
/// Defines the **Soft Botanical** light theme and **Forest Green** dark theme
/// tokens in one place so every screen, card, form, and navigation element
/// maintains calm visual harmony and accessible contrast.
class AppColors {
  // Private constructor prevents accidental instantiation of this utility class.
  const AppColors._();

  // ---------------------------------------------------------------------------
  // Named Source Palette Tokens
  // ---------------------------------------------------------------------------
  // Soft Botanical (Light)
  static const Color axolotl = Color(0xFF6A7A5A);
  static const Color morningBlue = Color(0xFF8DAF9B);
  static const Color jetStream = Color(0xFFBED2BA);
  static const Color darkVanilla = Color(0xFFD7CBB2);
  static const Color opal = Color(0xFFAAC4BC);

  // Forest Green (Dark)
  static const Color deepForest = Color(0xFF0F2F24);
  static const Color mossShadow = Color(0xFF1F4D3A);
  static const Color eucalyptus = Color(0xFF4F8F75);
  static const Color sageMist = Color(0xFF9FC3B2);
  static const Color paleLichen = Color(0xFFE7F1EC);

  // ---------------------------------------------------------------------------
  // Light Theme Palette — Soft Botanical
  // ---------------------------------------------------------------------------
  // Axolotl (#6A7A5A) provides ~4.6:1 contrast with white text on buttons.
  static const Color lightPrimary = axolotl;
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFDCE7D8);
  static const Color lightOnPrimaryContainer = Color(0xFF1A2E22);

  // Derived deeper shade of Morning Blue / Opal for accessible light-mode icons
  // and secondary progress indicators, paired with a soft Opal container.
  static const Color lightSecondary = Color(0xFF4F7564);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFDCE8E3);
  static const Color lightOnSecondaryContainer = Color(0xFF1A2E26);

  // Warm earth accent derived from Dark Vanilla (#D7CBB2) for subtle highlights.
  static const Color lightTertiary = Color(0xFF8A7652);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = darkVanilla;
  static const Color lightOnTertiaryContainer = Color(0xFF2E2618);

  static const Color lightBackground = Color(0xFFF3F6F0);
  static const Color lightSurface = Color(0xFFFAFBF8);
  static const Color lightSurfaceLow = Color(0xFFECEFE6);
  static const Color lightSurfaceHigh = Color(0xFFE1E8DC);
  static const Color lightSurfaceHighest = Color(0xFFD0DDD0);
  static const Color lightTextPrimary = Color(0xFF172920);
  static const Color lightTextSecondary = Color(0xFF4B5C4E);
  static const Color lightBorder = Color(0xFFD5DFD2);
  static const Color lightOutline = Color(0xFFAABBA8);

  // Darker Axolotl tint for text links on pale botanical backgrounds (~5.7:1).
  static const Color lightAccentText = Color(0xFF556447);

  // ---------------------------------------------------------------------------
  // Dark Theme Palette — Forest Green
  // ---------------------------------------------------------------------------
  static const Color darkPrimary = eucalyptus;
  // Deep derived forest shade ensures >= 4.5:1 contrast on Eucalyptus buttons.
  static const Color darkOnPrimary = Color(0xFF071B14);
  static const Color darkPrimaryContainer = Color(0xFF285E48);
  static const Color darkOnPrimaryContainer = paleLichen;

  static const Color darkSecondary = Color(0xFF72A88F);
  static const Color darkOnSecondary = Color(0xFF081F17);
  static const Color darkSecondaryContainer = Color(0xFF245441);
  static const Color darkOnSecondaryContainer = paleLichen;

  // Soft warm lichen-sand highlight harmonized with Deep Forest & Moss Shadow.
  static const Color darkTertiary = Color(0xFFCBB994);
  static const Color darkOnTertiary = Color(0xFF231D11);
  static const Color darkTertiaryContainer = Color(0xFF453D2C);
  static const Color darkOnTertiaryContainer = Color(0xFFF3ECE0);

  static const Color darkBackground = deepForest;
  static const Color darkSurface = mossShadow;
  static const Color darkSurfaceLow = mossShadow;
  static const Color darkSurfaceHigh = Color(0xFF275C46);
  static const Color darkSurfaceHighest = Color(0xFF306E54);
  static const Color darkTextPrimary = paleLichen;
  static const Color darkTextSecondary = sageMist;
  static const Color darkBorder = Color(0xFF2F6950);
  static const Color darkOutline = Color(0xFF47886E);

  // Lighter Eucalyptus tint for text buttons on Deep Forest / Moss Shadow.
  static const Color darkAccentText = Color(0xFF7EC0A4);

  // ---------------------------------------------------------------------------
  // Semantic Status Colors (Distinct and accessible across both themes)
  // ---------------------------------------------------------------------------
  static const Color lightError = Color(0xFFC93B3B);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color darkError = Color(0xFFE87872);
  static const Color darkOnError = Color(0xFF3E1010);

  static Color success(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF52C48A)
        : const Color(0xFF2E7D4F);
  }

  static Color warning(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFFF2B84B)
        : const Color(0xFFC2780A);
  }

  static Color danger(Brightness brightness) {
    return brightness == Brightness.dark ? darkError : lightError;
  }

  static Color info(Brightness brightness) {
    return brightness == Brightness.dark ? morningBlue : lightSecondary;
  }
}
