import 'package:flutter/material.dart';

/// Semantic color tokens for Qased.
///
/// These values are the single source of truth for mode-dependent colors that
/// cannot be expressed by [ColorScheme] alone. Prefer [ThemeColorsExt]
/// getters in widgets (for example `context.cardSurfaceColor`) so screens do
/// not hard-code light/dark branches.
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.scaffoldBackground,
    required this.surfaceSubtle,
    required this.cardSurface,
    required this.cardElevatedSurface,
    required this.inputFill,
    required this.inputFillFocused,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textHint,
    required this.textDisabled,
    required this.textInverse,
    required this.brand,
    required this.brandText,
    required this.brandOnFilled,
    required this.brandOnGradient,
    required this.brandContainer,
    required this.onBrandContainer,
    required this.borderSubtle,
    required this.borderStrong,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconDisabled,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.like,
    required this.commentAction,
    required this.share,
    required this.poetrySurface,
    required this.poetryText,
    required this.poetrySecondaryText,
    required this.poetryAccent,
    required this.poetryBorder,
    required this.poetryHighlight,
    required this.poetryOnHighlight,
    required this.mediaScrim,
    required this.mediaForeground,
    required this.mediaAccent,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.offlineSurface,
    required this.offlineText,
    required this.offlineContainer,
    required this.onOfflineContainer,
    required this.shadowColor,
    required this.backgroundGradient,
    required this.cardGradient,
    required this.brandGradient,
    required this.poetryGradient,
    required this.headerGradient,
  });

  final Color scaffoldBackground;
  final Color surfaceSubtle;
  final Color cardSurface;
  final Color cardElevatedSurface;
  final Color inputFill;
  final Color inputFillFocused;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textHint;
  final Color textDisabled;
  final Color textInverse;

  final Color brand;
  final Color brandText;
  final Color brandOnFilled;
  final Color brandOnGradient;
  final Color brandContainer;
  final Color onBrandContainer;

  final Color borderSubtle;
  final Color borderStrong;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconDisabled;

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  final Color like;
  final Color commentAction;
  final Color share;

  final Color poetrySurface;
  final Color poetryText;
  final Color poetrySecondaryText;
  final Color poetryAccent;
  final Color poetryBorder;
  final Color poetryHighlight;
  final Color poetryOnHighlight;

  final Color mediaScrim;
  final Color mediaForeground;
  /// Bright brand gold reserved for controls over always-dark media
  /// surfaces (video scrims), where light-theme brand colors are too dark.
  final Color mediaAccent;
  final Color shimmerBase;
  final Color shimmerHighlight;

  final Color offlineSurface;
  final Color offlineText;
  final Color offlineContainer;
  final Color onOfflineContainer;
  final Color shadowColor;

  final LinearGradient backgroundGradient;
  final LinearGradient cardGradient;
  final LinearGradient brandGradient;
  final LinearGradient poetryGradient;
  final LinearGradient headerGradient;

  static const AppSemanticColors light = AppSemanticColors(
    scaffoldBackground: Color(0xFFF4EDDE),
    surfaceSubtle: Color(0xFFFBF8F0),
    cardSurface: Color(0xFFFFFEFA),
    cardElevatedSurface: Color(0xFFFFFFFF),
    inputFill: Color(0xFFFAF5E9),
    inputFillFocused: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF211A12),
    textSecondary: Color(0xFF52432F),
    textTertiary: Color(0xFF6E6250),
    textHint: Color(0xFF66573F),
    textDisabled: Color(0xFF978A75),
    textInverse: Color(0xFFFFF9EA),
    brand: Color(0xFF8C6414),
    brandText: Color(0xFF7A5410),
    brandOnFilled: Color(0xFFFFFFFF),
    brandOnGradient: Color(0xFF211A12),
    brandContainer: Color(0xFFEBD9A7),
    onBrandContainer: Color(0xFF3C2B07),
    borderSubtle: Color(0xFFCDB691),
    borderStrong: Color(0xFF8A7350),
    iconPrimary: Color(0xFF3B3124),
    iconSecondary: Color(0xFF52432F),
    iconDisabled: Color(0xFF978A75),
    success: Color(0xFF146C43),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD9F2E3),
    onSuccessContainer: Color(0xFF05301E),
    warning: Color(0xFF7A4A00),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFF0C2),
    onWarningContainer: Color(0xFF3A2400),
    info: Color(0xFF175CD3),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFDCE9FF),
    onInfoContainer: Color(0xFF071F4D),
    like: Color(0xFFC62F26),
    commentAction: Color(0xFF175CD3),
    share: Color(0xFF146C43),
    poetrySurface: Color(0xFFFFFEF9),
    poetryText: Color(0xFF2A2118),
    poetrySecondaryText: Color(0xFF665741),
    poetryAccent: Color(0xFF7A5410),
    poetryBorder: Color(0xFFCDB691),
    poetryHighlight: Color(0xFFF3DE9E),
    poetryOnHighlight: Color(0xFF2A2118),
    mediaScrim: Color(0xE6120E0A),
    mediaForeground: Color(0xFFFFF8E8),
    mediaAccent: Color(0xFFE7C46A),
    shimmerBase: Color(0xFFE7DCC4),
    shimmerHighlight: Color(0xFFFFF8E7),
    offlineSurface: Color(0xFF7A4A00),
    offlineText: Color(0xFFFFFFFF),
    offlineContainer: Color(0xFFFFF0C2),
    onOfflineContainer: Color(0xFF3A2400),
    shadowColor: Color(0x1A171008),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFFF9F4E9), Color(0xFFF2EADA), Color(0xFFFBF7EE)],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0xFFFFFEFA), Color(0xFFFBF8F1)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    brandGradient: LinearGradient(
      colors: [Color(0xFFDEBE63), Color(0xFFB8862A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    poetryGradient: LinearGradient(
      colors: [Color(0xFFFFFEF8), Color(0xFFFAF3E0)],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    ),
    headerGradient: LinearGradient(
      colors: [Color(0xFFFFFDF7), Color(0xFFF7F0DF)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    scaffoldBackground: Color(0xFF25201A),
    surfaceSubtle: Color(0xFF2B251E),
    cardSurface: Color(0xFF332C23),
    cardElevatedSurface: Color(0xFF40382C),
    inputFill: Color(0xFF2B251E),
    inputFillFocused: Color(0xFF332C23),
    textPrimary: Color(0xFFF7F0E1),
    textSecondary: Color(0xFFDCCDB2),
    textTertiary: Color(0xFFC0AF93),
    textHint: Color(0xFFC9B699),
    textDisabled: Color(0xFF9A8A70),
    textInverse: Color(0xFF2B2118),
    brand: Color(0xFFECC96E),
    brandText: Color(0xFFECC96E),
    brandOnFilled: Color(0xFF332303),
    brandOnGradient: Color(0xFF332303),
    brandContainer: Color(0xFF6E5513),
    onBrandContainer: Color(0xFFFCEFC0),
    borderSubtle: Color(0xFF6E5F47),
    borderStrong: Color(0xFFB39B74),
    iconPrimary: Color(0xFFF1E8D2),
    iconSecondary: Color(0xFFDCCDB2),
    iconDisabled: Color(0xFF9A8A70),
    success: Color(0xFF6FD3A0),
    onSuccess: Color(0xFF052E1B),
    successContainer: Color(0xFF1C5133),
    onSuccessContainer: Color(0xFFD9F2E3),
    warning: Color(0xFFFFC978),
    onWarning: Color(0xFF3A2400),
    warningContainer: Color(0xFF8A6116),
    onWarningContainer: Color(0xFFFFF0C2),
    info: Color(0xFF8FB6F5),
    onInfo: Color(0xFF071F4D),
    infoContainer: Color(0xFF2A4A75),
    onInfoContainer: Color(0xFFDCE9FF),
    like: Color(0xFFFF9D8F),
    commentAction: Color(0xFF8FB6F5),
    share: Color(0xFF6FD3A0),
    poetrySurface: Color(0xFF2E2820),
    poetryText: Color(0xFFF7F0E1),
    poetrySecondaryText: Color(0xFFDDCFB4),
    poetryAccent: Color(0xFFECC96E),
    poetryBorder: Color(0xFF6E5F47),
    poetryHighlight: Color(0xFF7A5F1E),
    poetryOnHighlight: Color(0xFFFFF3C4),
    mediaScrim: Color(0xE6161310),
    mediaForeground: Color(0xFFFFF8E8),
    mediaAccent: Color(0xFFE7C46A),
    shimmerBase: Color(0xFF3B342A),
    shimmerHighlight: Color(0xFF52483A),
    offlineSurface: Color(0xFF8A6116),
    offlineText: Color(0xFFFFFFFF),
    offlineContainer: Color(0xFF8A6116),
    onOfflineContainer: Color(0xFFFFF0C2),
    shadowColor: Color(0x59000000),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFF2E2820), Color(0xFF262019), Color(0xFF211C16)],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    ),
    cardGradient: LinearGradient(
      colors: [Color(0xFF3A332A), Color(0xFF322B23)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    brandGradient: LinearGradient(
      colors: [Color(0xFFF2D488), Color(0xFFD9A83F)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    poetryGradient: LinearGradient(
      colors: [Color(0xFF373023), Color(0xFF2E2820)],
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
    ),
    headerGradient: LinearGradient(
      colors: [Color(0xFF322B23), Color(0xFF25201A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF8C6414),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEBD9A7),
    onPrimaryContainer: Color(0xFF3C2B07),
    secondary: Color(0xFF175E54),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD6EDE7),
    onSecondaryContainer: Color(0xFF06332E),
    tertiary: Color(0xFF7A4A5E),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF3D9E3),
    onTertiaryContainer: Color(0xFF33101F),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFFFFCF5),
    onSurface: Color(0xFF211A12),
    surfaceVariant: Color(0xFFF4EDDE),
    onSurfaceVariant: Color(0xFF52432F),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFAF6EC),
    surfaceContainer: Color(0xFFF4EDDE),
    surfaceContainerHigh: Color(0xFFEDE3CF),
    surfaceContainerHighest: Color(0xFFE6DAC3),
    surfaceDim: Color(0xFFEFE7D7),
    surfaceBright: Color(0xFFFFFFFF),
    outline: Color(0xFF8A7350),
    outlineVariant: Color(0xFFCDB691),
    shadow: Color(0xFF171008),
    scrim: Color(0xFF171008),
    inverseSurface: Color(0xFF2B2118),
    onInverseSurface: Color(0xFFF7EFDF),
    inversePrimary: Color(0xFFECC96E),
    surfaceTint: Color(0xFF8C6414),
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFECC96E),
    onPrimary: Color(0xFF332303),
    primaryContainer: Color(0xFF6E5513),
    onPrimaryContainer: Color(0xFFFCEFC0),
    secondary: Color(0xFF84CDB8),
    onSecondary: Color(0xFF05332D),
    secondaryContainer: Color(0xFF265A4F),
    onSecondaryContainer: Color(0xFFD6EDE7),
    tertiary: Color(0xFFD8ACC4),
    onTertiary: Color(0xFF3A1428),
    tertiaryContainer: Color(0xFF6B4157),
    onTertiaryContainer: Color(0xFFF3D9E3),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF9C332A),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF2B251E),
    onSurface: Color(0xFFF7F0E1),
    surfaceVariant: Color(0xFF3A332A),
    onSurfaceVariant: Color(0xFFDCCDB2),
    surfaceContainerLowest: Color(0xFF1E1A14),
    surfaceContainerLow: Color(0xFF2B251E),
    surfaceContainer: Color(0xFF332C23),
    surfaceContainerHigh: Color(0xFF40382C),
    surfaceContainerHighest: Color(0xFF4C4335),
    surfaceDim: Color(0xFF211C16),
    surfaceBright: Color(0xFF3A332A),
    outline: Color(0xFFB39B74),
    outlineVariant: Color(0xFF6E5F47),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF7F0E1),
    onInverseSurface: Color(0xFF2B2118),
    inversePrimary: Color(0xFF8C6414),
    surfaceTint: Color(0xFFECC96E),
  );

  static AppSemanticColors forBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? dark : light;
  }

  static Color _lerpColor(Color a, Color b, double t) {
    return Color.lerp(a, b, t) ?? a;
  }

  static LinearGradient _lerpGradient(
    LinearGradient a,
    LinearGradient b,
    double t,
  ) {
    final length = a.colors.length > b.colors.length
        ? a.colors.length
        : b.colors.length;
    return LinearGradient(
      colors: List<Color>.generate(
        length,
        (index) => _lerpColor(
          a.colors[index % a.colors.length],
          b.colors[index % b.colors.length],
          t,
        ),
      ),
      begin: a.begin,
      end: a.end,
    );
  }

  @override
  AppSemanticColors copyWith({
    Color? scaffoldBackground,
    Color? surfaceSubtle,
    Color? cardSurface,
    Color? cardElevatedSurface,
    Color? inputFill,
    Color? inputFillFocused,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textHint,
    Color? textDisabled,
    Color? textInverse,
    Color? brand,
    Color? brandText,
    Color? brandOnFilled,
    Color? brandOnGradient,
    Color? brandContainer,
    Color? onBrandContainer,
    Color? borderSubtle,
    Color? borderStrong,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? iconDisabled,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? like,
    Color? commentAction,
    Color? share,
    Color? poetrySurface,
    Color? poetryText,
    Color? poetrySecondaryText,
    Color? poetryAccent,
    Color? poetryBorder,
    Color? poetryHighlight,
    Color? poetryOnHighlight,
    Color? mediaScrim,
    Color? mediaForeground,
    Color? mediaAccent,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? offlineSurface,
    Color? offlineText,
    Color? offlineContainer,
    Color? onOfflineContainer,
    Color? shadowColor,
    LinearGradient? backgroundGradient,
    LinearGradient? cardGradient,
    LinearGradient? brandGradient,
    LinearGradient? poetryGradient,
    LinearGradient? headerGradient,
  }) {
    return AppSemanticColors(
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      cardSurface: cardSurface ?? this.cardSurface,
      cardElevatedSurface:
          cardElevatedSurface ?? this.cardElevatedSurface,
      inputFill: inputFill ?? this.inputFill,
      inputFillFocused: inputFillFocused ?? this.inputFillFocused,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textHint: textHint ?? this.textHint,
      textDisabled: textDisabled ?? this.textDisabled,
      textInverse: textInverse ?? this.textInverse,
      brand: brand ?? this.brand,
      brandText: brandText ?? this.brandText,
      brandOnFilled: brandOnFilled ?? this.brandOnFilled,
      brandOnGradient: brandOnGradient ?? this.brandOnGradient,
      brandContainer: brandContainer ?? this.brandContainer,
      onBrandContainer: onBrandContainer ?? this.onBrandContainer,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      iconDisabled: iconDisabled ?? this.iconDisabled,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      like: like ?? this.like,
      commentAction: commentAction ?? this.commentAction,
      share: share ?? this.share,
      poetrySurface: poetrySurface ?? this.poetrySurface,
      poetryText: poetryText ?? this.poetryText,
      poetrySecondaryText:
          poetrySecondaryText ?? this.poetrySecondaryText,
      poetryAccent: poetryAccent ?? this.poetryAccent,
      poetryBorder: poetryBorder ?? this.poetryBorder,
      poetryHighlight: poetryHighlight ?? this.poetryHighlight,
      poetryOnHighlight: poetryOnHighlight ?? this.poetryOnHighlight,
      mediaScrim: mediaScrim ?? this.mediaScrim,
      mediaForeground: mediaForeground ?? this.mediaForeground,
      mediaAccent: mediaAccent ?? this.mediaAccent,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      offlineSurface: offlineSurface ?? this.offlineSurface,
      offlineText: offlineText ?? this.offlineText,
      offlineContainer: offlineContainer ?? this.offlineContainer,
      onOfflineContainer: onOfflineContainer ?? this.onOfflineContainer,
      shadowColor: shadowColor ?? this.shadowColor,
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      cardGradient: cardGradient ?? this.cardGradient,
      brandGradient: brandGradient ?? this.brandGradient,
      poetryGradient: poetryGradient ?? this.poetryGradient,
      headerGradient: headerGradient ?? this.headerGradient,
    );
  }

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      scaffoldBackground:
          _lerpColor(scaffoldBackground, other.scaffoldBackground, t),
      surfaceSubtle: _lerpColor(surfaceSubtle, other.surfaceSubtle, t),
      cardSurface: _lerpColor(cardSurface, other.cardSurface, t),
      cardElevatedSurface:
          _lerpColor(cardElevatedSurface, other.cardElevatedSurface, t),
      inputFill: _lerpColor(inputFill, other.inputFill, t),
      inputFillFocused:
          _lerpColor(inputFillFocused, other.inputFillFocused, t),
      textPrimary: _lerpColor(textPrimary, other.textPrimary, t),
      textSecondary: _lerpColor(textSecondary, other.textSecondary, t),
      textTertiary: _lerpColor(textTertiary, other.textTertiary, t),
      textHint: _lerpColor(textHint, other.textHint, t),
      textDisabled: _lerpColor(textDisabled, other.textDisabled, t),
      textInverse: _lerpColor(textInverse, other.textInverse, t),
      brand: _lerpColor(brand, other.brand, t),
      brandText: _lerpColor(brandText, other.brandText, t),
      brandOnFilled: _lerpColor(brandOnFilled, other.brandOnFilled, t),
      brandOnGradient:
          _lerpColor(brandOnGradient, other.brandOnGradient, t),
      brandContainer: _lerpColor(brandContainer, other.brandContainer, t),
      onBrandContainer:
          _lerpColor(onBrandContainer, other.onBrandContainer, t),
      borderSubtle: _lerpColor(borderSubtle, other.borderSubtle, t),
      borderStrong: _lerpColor(borderStrong, other.borderStrong, t),
      iconPrimary: _lerpColor(iconPrimary, other.iconPrimary, t),
      iconSecondary: _lerpColor(iconSecondary, other.iconSecondary, t),
      iconDisabled: _lerpColor(iconDisabled, other.iconDisabled, t),
      success: _lerpColor(success, other.success, t),
      onSuccess: _lerpColor(onSuccess, other.onSuccess, t),
      successContainer:
          _lerpColor(successContainer, other.successContainer, t),
      onSuccessContainer:
          _lerpColor(onSuccessContainer, other.onSuccessContainer, t),
      warning: _lerpColor(warning, other.warning, t),
      onWarning: _lerpColor(onWarning, other.onWarning, t),
      warningContainer:
          _lerpColor(warningContainer, other.warningContainer, t),
      onWarningContainer:
          _lerpColor(onWarningContainer, other.onWarningContainer, t),
      info: _lerpColor(info, other.info, t),
      onInfo: _lerpColor(onInfo, other.onInfo, t),
      infoContainer: _lerpColor(infoContainer, other.infoContainer, t),
      onInfoContainer:
          _lerpColor(onInfoContainer, other.onInfoContainer, t),
      like: _lerpColor(like, other.like, t),
      commentAction: _lerpColor(commentAction, other.commentAction, t),
      share: _lerpColor(share, other.share, t),
      poetrySurface: _lerpColor(poetrySurface, other.poetrySurface, t),
      poetryText: _lerpColor(poetryText, other.poetryText, t),
      poetrySecondaryText:
          _lerpColor(poetrySecondaryText, other.poetrySecondaryText, t),
      poetryAccent: _lerpColor(poetryAccent, other.poetryAccent, t),
      poetryBorder: _lerpColor(poetryBorder, other.poetryBorder, t),
      poetryHighlight:
          _lerpColor(poetryHighlight, other.poetryHighlight, t),
      poetryOnHighlight:
          _lerpColor(poetryOnHighlight, other.poetryOnHighlight, t),
      mediaScrim: _lerpColor(mediaScrim, other.mediaScrim, t),
      mediaForeground: _lerpColor(mediaForeground, other.mediaForeground, t),
      mediaAccent: _lerpColor(mediaAccent, other.mediaAccent, t),
      shimmerBase: _lerpColor(shimmerBase, other.shimmerBase, t),
      shimmerHighlight:
          _lerpColor(shimmerHighlight, other.shimmerHighlight, t),
      offlineSurface: _lerpColor(offlineSurface, other.offlineSurface, t),
      offlineText: _lerpColor(offlineText, other.offlineText, t),
      offlineContainer:
          _lerpColor(offlineContainer, other.offlineContainer, t),
      onOfflineContainer:
          _lerpColor(onOfflineContainer, other.onOfflineContainer, t),
      shadowColor: _lerpColor(shadowColor, other.shadowColor, t),
      backgroundGradient:
          _lerpGradient(backgroundGradient, other.backgroundGradient, t),
      cardGradient: _lerpGradient(cardGradient, other.cardGradient, t),
      brandGradient: _lerpGradient(brandGradient, other.brandGradient, t),
      poetryGradient:
          _lerpGradient(poetryGradient, other.poetryGradient, t),
      headerGradient:
          _lerpGradient(headerGradient, other.headerGradient, t),
    );
  }
}

/// Convenient semantic accessors for widgets.
///
/// The legacy getter names are retained for compatibility, while new names
/// (`cardSurfaceColor`, `poetryTextColor`, ...) should be preferred in new
/// and migrated code.
extension ThemeColorsExt on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ??
      AppSemanticColors.forBrightness(Theme.of(this).brightness);

  ColorScheme get scheme => Theme.of(this).colorScheme;
  bool get isDarkContent => Theme.of(this).brightness == Brightness.dark;
  Brightness get contentBrightness => Theme.of(this).brightness;

  // Backgrounds and surfaces.
  Color get primaryBackground => semanticColors.scaffoldBackground;
  Color get secondaryBackground => semanticColors.surfaceSubtle;
  Color get scaffoldBackgroundColor => semanticColors.scaffoldBackground;
  Color get scaffoldColor => semanticColors.scaffoldBackground;
  Color get surfaceColor => semanticColors.cardSurface;
  Color get subtleSurfaceColor => semanticColors.surfaceSubtle;
  Color get cardBackground => semanticColors.cardSurface;
  Color get cardSurfaceColor => semanticColors.cardSurface;
  Color get elevatedSurfaceColor => semanticColors.cardElevatedSurface;
  Color get appBarBackground => Theme.of(this).colorScheme.surface;
  Color get inputFillColor => semanticColors.inputFill;
  Color get inputFillFocusedColor => semanticColors.inputFillFocused;
  Color get avatarBackgroundColor => semanticColors.surfaceSubtle;

  // Text roles.
  Color get primaryText => semanticColors.textPrimary;
  Color get secondaryText => semanticColors.textSecondary;
  Color get tertiaryText => semanticColors.textTertiary;
  Color get hintText => semanticColors.textHint;
  Color get disabledText => semanticColors.textDisabled;
  Color get inverseText => semanticColors.textInverse;

  // Brand.
  Color get brandColor => Theme.of(this).colorScheme.primary;
  Color get brandTextColor => semanticColors.brandText;
  Color get brandOnFilledColor => semanticColors.brandOnFilled;
  Color get brandOnGradientColor => semanticColors.brandOnGradient;
  Color get brandContainerColor => semanticColors.brandContainer;
  Color get onBrandContainerColor => semanticColors.onBrandContainer;

  // Icons and borders.
  Color get iconColor => semanticColors.iconSecondary;
  Color get iconSecondary => semanticColors.iconSecondary;
  Color get shadowColor => semanticColors.shadowColor;
  Color get primaryIconColor => semanticColors.iconPrimary;
  Color get secondaryIconColor => semanticColors.iconSecondary;
  Color get disabledIconColor => semanticColors.iconDisabled;
  Color get primaryIcon => Theme.of(this).colorScheme.primary;
  Color get dividerColor => semanticColors.borderSubtle;
  Color get borderColor => semanticColors.borderStrong;
  Color get borderSubtleColor => semanticColors.borderSubtle;
  Color get borderStrongColor => semanticColors.borderStrong;
  Color get inputBorderColor => semanticColors.borderStrong;

  // Semantic states and actions.
  Color get disabledColor => semanticColors.textDisabled;
  Color get successColor => semanticColors.success;
  Color get successContainerColor => semanticColors.successContainer;
  Color get onSuccessContainerColor => semanticColors.onSuccessContainer;
  Color get errorColor => Theme.of(this).colorScheme.error;
  Color get errorContainerColor =>
      Theme.of(this).colorScheme.errorContainer;
  Color get onErrorContainerColor =>
      Theme.of(this).colorScheme.onErrorContainer;
  Color get warningColor => semanticColors.warning;
  Color get warningContainerColor => semanticColors.warningContainer;
  Color get onWarningContainerColor => semanticColors.onWarningContainer;
  Color get infoColor => semanticColors.info;
  Color get infoContainerColor => semanticColors.infoContainer;
  Color get onInfoContainerColor => semanticColors.onInfoContainer;
  Color get likeColor => semanticColors.like;
  Color get commentColor => semanticColors.commentAction;
  Color get shareColor => semanticColors.share;

  // Poetry-specific reading surfaces.
  Color get poetrySurfaceColor => semanticColors.poetrySurface;
  Color get poetryTextColor => semanticColors.poetryText;
  Color get poetrySecondaryTextColor => semanticColors.poetrySecondaryText;
  Color get poetryAccentColor => semanticColors.poetryAccent;
  Color get poetryBorderColor => semanticColors.poetryBorder;
  Color get poetryHighlightColor => semanticColors.poetryHighlight;
  Color get poetryOnHighlightColor => semanticColors.poetryOnHighlight;

  // Media, loading and connectivity states.
  Color get mediaScrimColor => semanticColors.mediaScrim;
  Color get mediaForegroundColor => semanticColors.mediaForeground;
  Color get mediaAccentColor => semanticColors.mediaAccent;
  Color get shimmerBaseColor => semanticColors.shimmerBase;
  Color get shimmerHighlightColor => semanticColors.shimmerHighlight;
  Color get offlineSurfaceColor => semanticColors.offlineSurface;
  Color get offlineTextColor => semanticColors.offlineText;
  Color get offlineContainerColor => semanticColors.offlineContainer;
  Color get onOfflineContainerColor => semanticColors.onOfflineContainer;

  // Legacy names retained for existing screens.
  bool get isDark => isDarkContent;
  Brightness get brightness => contentBrightness;

  LinearGradient get backgroundGradient => semanticColors.backgroundGradient;
  LinearGradient get cardGradient => semanticColors.cardGradient;
  LinearGradient get brandGradient => semanticColors.brandGradient;
  LinearGradient get goldGradient => semanticColors.brandGradient;
  LinearGradient get poetryGradient => semanticColors.poetryGradient;
  LinearGradient get headerGradient => semanticColors.headerGradient;

  BoxShadow get cardShadow => BoxShadow(
        color: semanticColors.shadowColor,
        blurRadius: 16,
        offset: const Offset(0, 4),
      );

  BoxShadow get subtleShadow => BoxShadow(
        color: semanticColors.shadowColor.withValues(alpha: 0.55),
        blurRadius: 8,
        offset: const Offset(0, 2),
      );
}
