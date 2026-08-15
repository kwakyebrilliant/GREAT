import 'package:flutter/material.dart';

class AppColors {
  /// The platform colour. At 2.6:1 against white it is too light to carry
  /// white text or to be used as text on a light background, so the tones
  /// below are derived from it (same hue and saturation, varied lightness)
  /// for the roles that need contrast.
  static const Color brand = Color(0xFF88A3BA); // Slate blue

  // Primary Colors
  static const Color primary = Color(0xFF547591); // Slate, 4.9:1 on white
  static const Color primaryLight = brand;
  static const Color primaryDark = Color(0xFF435E74); // Deep slate
  static const Color primaryDeep = Color(0xFF253441); // Darkest slate

  // Secondary Colors
  static const Color secondary = Color(0xFF6B8CA9); // Muted slate
  static const Color secondaryLight = Color(0xFFA5B9CB); // Pale slate
  static const Color secondaryDark = Color(0xFF34495A); // Dark slate

  // Accent Colors
  static const Color accent = Color(0xFFDC2626); // Red
  static const Color accentLight = Color(0xFFEF4444); // Light red
  static const Color accentDark = Color(0xFFB91C1C); // Dark red

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Background Colors
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundDark =
      Color(0xFF0A0E1A); // Darker, more modern background

  // Surface Colors
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark =
      Color(0xFF1A1F2E); // Slightly lighter surface for better contrast

  // Text Colors
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // Border Colors
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderDark =
      Color(0xFF2D3748); // Lighter border for better visibility

  // Dark Mode Specific Colors
  static const Color darkAccent =
      Color(0xFF6366F1); // Indigo accent for dark mode
  static const Color darkSecondary =
      Color(0xFF06B6D4); // Cyan secondary for dark mode
  static const Color darkSurface = Color(0xFF1E293B); // Card surface color
  static const Color darkTextPrimary =
      Color(0xFFFFFFFF); // Primary text for dark mode - pure white
  static const Color darkTextSecondary =
      Color(0xFFFFFFFF); // Secondary text for dark mode - pure white

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Used behind white headings and body copy, so both ends stay dark enough
  /// to clear 4.5:1 against white.
  static const LinearGradient heroGradient = LinearGradient(
    colors: [primary, primaryDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
