import 'package:flutter/material.dart';

export 'app_semantic_colors.dart';

/// Legacy/raw palette kept for compatibility with older call sites.
///
/// New and migrated widgets should prefer `Theme.of(context).colorScheme`
/// and the semantic context getters in `app_semantic_colors.dart`
/// (`context.cardSurfaceColor`, `context.poetryTextColor`, ...). The values
/// below are aligned with the light semantic palette; using them directly
/// for text/surfaces bypasses dark-mode adaptation.
class AppColors {
  // Brand palette.
  static const Color primaryGold = Color(0xFFC79A2E);
  static const Color primary = Color(0xFF8C6414);
  static const Color primaryLight = Color(0xFFECC96E);
  static const Color primaryDark = Color(0xFF6E5513);
  static const Color secondaryGold = Color(0xFFDEBE63);

  // Warm neutral palette.
  static const Color neutralDark = Color(0xFF25201A);
  static const Color neutralDarkVariant = Color(0xFF2E2820);
  static const Color neutralBrown = Color(0xFF40382C);
  static const Color neutralBrownLight = Color(0xFF6B4A32);

  // Secondary warm surfaces.
  static const Color secondaryCream = Color(0xFFFAF3E0);
  static const Color secondaryBeige = Color(0xFFF5E6D3);
  static const Color secondarySand = Color(0xFFE8D8C4);
  static const Color accent = Color(0xFF7A5410);

  // Light surfaces (legacy aliases only).
  static const Color backgroundLight = Color(0xFFF4EDDE);
  static const Color background = Color(0xFFF4EDDE);
  static const Color backgroundDark = Color(0xFF25201A);
  static const Color cardBackground = Color(0xFFFFFEFA);
  static const Color cardBackgroundDark = Color(0xFF332C23);
  static const Color surfaceLight = Color(0xFFFFFCF5);
  static const Color surfaceDark = Color(0xFF2E2820);

  // Light-mode text colors (legacy aliases only).
  static const Color textPrimary = Color(0xFF211A12);
  static const Color textSecondary = Color(0xFF52432F);
  static const Color textTertiary = Color(0xFF6E6250);
  static const Color textLight = Color(0xFFF7F0E1);
  static const Color textGold = Color(0xFF7A5410);
  static const Color textDark = Color(0xFF211A12);

  // Action and status colors aligned with the semantic palette.
  static const Color likeRed = Color(0xFFC62F26);
  static const Color commentBlue = Color(0xFF175CD3);
  static const Color shareGreen = Color(0xFF146C43);
  static const Color success = Color(0xFF146C43);
  static const Color error = Color(0xFFB3261E);
  static const Color warning = Color(0xFF7A4A00);
  static const Color info = Color(0xFF175CD3);

  // Borders and icons (light-mode legacy aliases).
  static const Color dividerColor = Color(0xFFCDB691);
  static const Color dividerColorDark = Color(0xFF6E5F47);
  static const Color iconColor = Color(0xFF3B3124);
  static const Color iconColorLight = Color(0xFFF1E8D2);

  // Gradients. Prefer semantic gradients from BuildContext in widgets.
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFDEBE63), Color(0xFFB8862A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGoldGradient = LinearGradient(
    colors: [
      Color(0xFFFAF3E0),
      Color(0xFFF5E6D3),
      Color(0xFFE8D8C4),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [
      Color(0xFF2E2820),
      Color(0xFF262019),
      Color(0xFF25201A),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkPoeticGradient = LinearGradient(
    colors: [
      Color(0xFF2E2820),
      Color(0xFF25201A),
      Color(0xFF40382C),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [
      Color(0xFF2E2720),
      Color(0xFF2E2820),
      Color(0xFF332C23),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lightGradient = LinearGradient(
    colors: [
      Color(0xFFF8F3E8),
      Color(0xFFF1EAD8),
      Color(0xFFFAF6EC),
    ],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFEFA), Color(0xFFFBF8F1)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient poeticGradient = LinearGradient(
    colors: [
      Color(0xFFFFFEF8),
      Color(0xFFFAF3E0),
    ],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  // Shadows (light-mode legacy aliases; semantic context shadows are preferred).
  static BoxShadow cardShadow = BoxShadow(
    color: const Color(0x1A171008),
    blurRadius: 16,
    offset: const Offset(0, 4),
  );

  static BoxShadow goldShadow = BoxShadow(
    color: const Color(0x338C6414),
    blurRadius: 12,
    offset: const Offset(0, 3),
    spreadRadius: 1,
  );

  static BoxShadow lightShadow = BoxShadow(
    color: const Color(0x0D171008),
    blurRadius: 8,
    offset: const Offset(0, 2),
  );

  static BoxShadow darkShadow = BoxShadow(
    color: const Color(0x73000000),
    blurRadius: 20,
    offset: const Offset(0, 6),
  );

  /// Legacy helpers retained for compatibility. Prefer semantic context
  /// getters inside widgets.
  static Color getBackgroundColor(bool isDarkMode) {
    return isDarkMode ? backgroundDark : backgroundLight;
  }

  static Color getTextColor(bool isDarkMode) {
    return isDarkMode ? textLight : textPrimary;
  }

  static Color getCardColor(bool isDarkMode) {
    return isDarkMode ? cardBackgroundDark : cardBackground;
  }

  static Gradient getBackgroundGradient(bool isDarkMode) {
    return isDarkMode ? darkGradient : lightGradient;
  }

  static Color getDividerColor(bool isDarkMode) {
    return isDarkMode ? dividerColorDark : dividerColor;
  }

  static Color getIconColor(bool isDarkMode) {
    return isDarkMode ? iconColorLight : iconColor;
  }
}
