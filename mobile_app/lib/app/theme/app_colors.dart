import 'package:flutter/material.dart';

/// All colors used across the app live here, in ONE place.
///
/// Beginner note:
/// Instead of writing `Color(0xFF2E7D32)` scattered across dozens of
/// screens, every screen references `AppColors.primary` instead. This
/// means changing the app's look later (e.g. a different shade of
/// green) only requires editing this one file.
///
/// Color choices are deliberately agriculture-themed: greens for
/// health/growth, warm earthy brown for the secondary accent, and a
/// dedicated "severity" palette (healthy -> severe) that the disease
/// detection screens will reuse from Module 21 onward, so severity
/// colors stay consistent everywhere they appear.
class AppColors {
  // Private constructor: prevents anyone from accidentally doing
  // `AppColors()` — this class only ever provides static constants,
  // it is never meant to be instantiated.
  AppColors._();

  // ---- Brand colors (Light theme) ----
  static const Color primary = Color(0xFF2E7D32); // deep leaf green
  static const Color primaryLight = Color(0xFF60AD5E);
  static const Color primaryDark = Color(0xFF005005);

  static const Color secondary = Color(0xFF8D6E63); // warm earthy brown
  static const Color secondaryLight = Color(0xFFBE9C91);
  static const Color secondaryDark = Color(0xFF5F4339);

  // ---- Neutral / surface colors (Light theme) ----
  static const Color background = Color(
    0xFFF5F7F2,
  ); // soft off-white, easy on the eyes outdoors
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(
    0xFFFFFFFF,
  ); // text/icon color ON TOP OF primary color
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF1B1F1B);
  static const Color onSurface = Color(0xFF1B1F1B);

  // ---- Neutral / surface colors (Dark theme) ----
  static const Color backgroundDark = Color(0xFF121712);
  static const Color surfaceDark = Color(0xFF1E241E);
  static const Color onBackgroundDark = Color(0xFFE3E8E1);
  static const Color onSurfaceDark = Color(0xFFE3E8E1);

  // ---- Status colors ----
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF9A825);
  static const Color info = Color(0xFF1976D2);

  // ---- Disease severity palette ----
  // Used from the Prediction Result screen onward (later modules) so
  // "how bad is this disease" always LOOKS the same across the app.
  static const Color severityHealthy = Color(0xFF43A047);
  static const Color severityMild = Color(0xFFFBC02D);
  static const Color severityModerate = Color(0xFFFB8C00);
  static const Color severitySevere = Color(0xFFD32F2F);

  // ---- Text colors ----
  static const Color textPrimary = Color(0xFF1B1F1B);
  static const Color textSecondary = Color(0xFF5C6B5C);
  static const Color textHint = Color(0xFF9AA69A);
  static const Color textOnDark = Color(0xFFE3E8E1);

  // ---- Borders / dividers ----
  static const Color border = Color(0xFFDDE3DA);
  static const Color borderDark = Color(0xFF32392F);
}
