import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_semantic_colors.dart';

/// Central Material theme for Qased.
///
/// Identity: warm parchment surfaces, deep bronze-gold brand color, deep
/// teal secondary accent, and espresso/ink dark surfaces. The light theme is
/// deliberately not pure white; the dark theme is deliberately not pure
/// black. Mode-specific values come from [AppSemanticColors], while standard
/// Material roles come from [ColorScheme].
class AppTheme {
  static final ThemeData lightTheme = _buildTheme(
    colorScheme: AppSemanticColors.lightColorScheme,
    semantic: AppSemanticColors.light,
  );

  static final ThemeData darkTheme = _buildTheme(
    colorScheme: AppSemanticColors.darkColorScheme,
    semantic: AppSemanticColors.dark,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppSemanticColors semantic,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final labelStyle = GoogleFonts.cairo(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: colorScheme.onSurface,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final inputRadius = BorderRadius.circular(14);

    TextStyle amiri(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
    }) {
      return GoogleFonts.amiri(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );
    }

    TextStyle cairo(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
    }) {
      return GoogleFonts.cairo(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );
    }

    final textTheme = TextTheme(
      displayLarge: amiri(
        32,
        FontWeight.bold,
        semantic.textPrimary,
        height: 1.8,
      ),
      displayMedium: amiri(
        28,
        FontWeight.bold,
        semantic.textPrimary,
        height: 1.75,
      ),
      displaySmall: amiri(
        24,
        FontWeight.w600,
        semantic.textPrimary,
        height: 1.65,
      ),
      headlineLarge: amiri(
        22,
        FontWeight.bold,
        semantic.textPrimary,
        height: 1.6,
      ),
      headlineMedium: amiri(
        20,
        FontWeight.w600,
        semantic.textPrimary,
        height: 1.55,
      ),
      headlineSmall: amiri(
        18,
        FontWeight.w600,
        semantic.textPrimary,
        height: 1.5,
      ),
      titleLarge: cairo(18, FontWeight.w700, semantic.textPrimary, height: 1.45),
      titleMedium: cairo(
        16,
        FontWeight.w600,
        semantic.textPrimary,
        height: 1.45,
      ),
      titleSmall: cairo(14, FontWeight.w600, semantic.textSecondary, height: 1.4),
      bodyLarge: cairo(16, FontWeight.normal, semantic.textPrimary, height: 1.85),
      bodyMedium: cairo(
        14,
        FontWeight.normal,
        semantic.textPrimary,
        height: 1.7,
      ),
      bodySmall: cairo(12, FontWeight.normal, semantic.textSecondary, height: 1.55),
      labelLarge: cairo(14, FontWeight.w600, semantic.textPrimary),
      labelMedium: cairo(12, FontWeight.w600, semantic.textSecondary),
      labelSmall: cairo(11, FontWeight.w500, semantic.textTertiary),
    );

    WidgetStateProperty<Color> stateColor(
      Color Function(Set<WidgetState> states) resolve,
    ) {
      return WidgetStateProperty.resolveWith<Color>(resolve);
    }

    WidgetStateProperty<T> stateValue<T>(
      T Function(Set<WidgetState> states) resolve,
    ) {
      return WidgetStateProperty.resolveWith<T>(resolve);
    }

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: semantic.scaffoldBackground,
      canvasColor: semantic.cardSurface,
      shadowColor: semantic.shadowColor,
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: semantic.textPrimary,
        displayColor: semantic.textPrimary,
      ),
      iconTheme: IconThemeData(color: semantic.iconPrimary, size: 24),
      primaryIconTheme: IconThemeData(
        color: colorScheme.onPrimary,
        size: 24,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: semantic.scaffoldBackground,
        foregroundColor: semantic.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: amiri(
          22,
          FontWeight.bold,
          semantic.textPrimary,
          height: 1.35,
        ),
        toolbarTextStyle: cairo(16, FontWeight.w600, semantic.textPrimary),
        iconTheme: IconThemeData(color: semantic.iconPrimary, size: 24),
        actionsIconTheme: IconThemeData(color: semantic.iconPrimary, size: 24),
      ),
      cardTheme: CardTheme(
        color: semantic.cardSurface,
        elevation: 0,
        shadowColor: semantic.shadowColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: semantic.borderSubtle),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.disabled)
                    ? colorScheme.surfaceContainerHighest
                    : colorScheme.primary,
          ),
          foregroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.disabled)
                    ? semantic.textDisabled
                    : colorScheme.onPrimary,
          ),
          overlayColor: stateColor(
            (states) => colorScheme.onPrimary.withValues(alpha: 0.12),
          ),
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          shape: WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(labelStyle),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.disabled)
                    ? colorScheme.surfaceContainerHighest
                    : colorScheme.primary,
          ),
          foregroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.disabled)
                    ? semantic.textDisabled
                    : colorScheme.onPrimary,
          ),
          overlayColor: stateColor(
            (states) => colorScheme.onPrimary.withValues(alpha: 0.12),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          shape: WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(labelStyle),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.disabled)
                    ? semantic.textDisabled
                    : semantic.brandText,
          ),
          overlayColor: stateColor(
            (states) => semantic.brandText.withValues(alpha: 0.08),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(48, 40)),
          shape: WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(labelStyle),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.disabled)
                    ? semantic.textDisabled
                    : semantic.brandText,
          ),
          side: stateValue<BorderSide>(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? semantic.borderSubtle
                  : colorScheme.primary,
              width: 1.5,
            ),
          ),
          overlayColor: stateColor(
            (states) => semantic.brandText.withValues(alpha: 0.08),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          shape: WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(labelStyle),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.disabled)
                    ? semantic.iconDisabled
                    : semantic.iconPrimary,
          ),
          overlayColor: stateColor(
            (states) => semantic.brandText.withValues(alpha: 0.08),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(40, 40)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        disabledBackgroundColor: colorScheme.surfaceContainerHighest,
        disabledForegroundColor: semantic.textDisabled,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: semantic.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: semantic.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: semantic.borderStrong),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: semantic.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
        labelStyle: cairo(14, FontWeight.w500, semantic.textSecondary),
        hintStyle: cairo(14, FontWeight.normal, semantic.textHint),
        helperStyle: cairo(12, FontWeight.normal, semantic.textSecondary),
        errorStyle: cairo(12, FontWeight.w500, colorScheme.error),
        floatingLabelStyle: cairo(14, FontWeight.w600, semantic.brandText),
        prefixIconColor: semantic.iconSecondary,
        suffixIconColor: semantic.iconSecondary,
        iconColor: semantic.iconSecondary,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: semantic.brandText,
        selectionColor: colorScheme.secondaryContainer.withValues(
          alpha: isDark ? 0.65 : 0.8,
        ),
        selectionHandleColor: semantic.brandText,
      ),
      dividerTheme: DividerThemeData(
        color: semantic.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: semantic.iconSecondary,
        textColor: semantic.textPrimary,
        selectedColor: semantic.brandText,
        titleTextStyle: cairo(16, FontWeight.w600, semantic.textPrimary),
        subtitleTextStyle: cairo(13, FontWeight.normal, semantic.textSecondary),
        minTileHeight: 56,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: semantic.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.horizontal(
            start: Radius.zero,
            end: Radius.circular(24),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: semantic.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: semantic.borderSubtle),
        ),
        titleTextStyle: cairo(20, FontWeight.w700, semantic.textPrimary),
        contentTextStyle: cairo(14, FontWeight.normal, semantic.textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: semantic.cardSurface,
        modalBackgroundColor: semantic.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        modalElevation: 3,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        dragHandleColor: semantic.borderStrong,
        dragHandleSize: const Size(40, 4),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: semantic.cardElevatedSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shadowColor: semantic.shadowColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: semantic.borderSubtle),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(semantic.cardElevatedSurface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(3),
          shadowColor: WidgetStatePropertyAll(semantic.shadowColor),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: semantic.borderSubtle),
            ),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.bodyMedium),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: semantic.surfaceSubtle,
        disabledColor: colorScheme.surfaceContainerHighest,
        selectedColor: semantic.brandContainer,
        secondarySelectedColor: semantic.brandContainer,
        labelStyle: cairo(13, FontWeight.w600, semantic.textPrimary),
        secondaryLabelStyle: cairo(
          13,
          FontWeight.w600,
          semantic.onBrandContainer,
        ),
        side: BorderSide(color: semantic.borderSubtle),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.selected)
                    ? semantic.brandContainer
                    : semantic.surfaceSubtle,
          ),
          foregroundColor: stateColor(
            (states) =>
                states.contains(WidgetState.selected)
                    ? semantic.onBrandContainer
                    : semantic.textSecondary,
          ),
          side: stateValue<BorderSide>(
            (states) => BorderSide(color: semantic.borderStrong),
          ),
          overlayColor: stateColor(
            (states) => semantic.brandText.withValues(alpha: 0.08),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
          textStyle: WidgetStatePropertyAll(
            cairo(13, FontWeight.w600, semantic.textPrimary),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        selectedIcon: const Icon(Icons.check_rounded, size: 18),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: stateColor(
          (states) =>
              states.contains(WidgetState.selected)
                  ? colorScheme.onPrimary
                  : states.contains(WidgetState.disabled)
                  ? semantic.textDisabled
                  : colorScheme.surface,
        ),
        trackColor: stateColor(
          (states) =>
              states.contains(WidgetState.selected)
                  ? colorScheme.primary
                  : states.contains(WidgetState.disabled)
                  ? colorScheme.surfaceContainerHighest
                  : colorScheme.surfaceContainerHighest,
        ),
        trackOutlineColor: stateColor(
          (states) =>
              states.contains(WidgetState.selected)
                  ? Colors.transparent
                  : semantic.borderStrong,
        ),
        overlayColor: stateColor(
          (states) => semantic.brandText.withValues(alpha: 0.10),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: stateColor(
          (states) =>
              states.contains(WidgetState.selected)
                  ? colorScheme.primary
                  : Colors.transparent,
        ),
        checkColor: colorScheme.onPrimary,
        overlayColor: stateColor(
          (states) => semantic.brandText.withValues(alpha: 0.08),
        ),
        side: BorderSide(color: semantic.borderStrong, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: stateColor(
          (states) =>
              states.contains(WidgetState.selected)
                  ? colorScheme.primary
                  : semantic.textSecondary,
        ),
        overlayColor: stateColor(
          (states) => semantic.brandText.withValues(alpha: 0.08),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: semantic.borderSubtle,
        thumbColor: colorScheme.primary,
        overlayColor: semantic.brandText.withValues(alpha: 0.12),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: semantic.brandText,
        unselectedLabelColor: semantic.textSecondary,
        indicatorColor: colorScheme.primary,
        dividerColor: semantic.borderSubtle,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: cairo(14, FontWeight.w700, semantic.brandText),
        unselectedLabelStyle: cairo(
          14,
          FontWeight.w600,
          semantic.textSecondary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: semantic.cardSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: semantic.brandContainer,
        iconTheme: stateValue<IconThemeData>(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? semantic.onBrandContainer
                : semantic.iconSecondary,
            size: 24,
          ),
        ),
        labelTextStyle: stateValue<TextStyle>(
          (states) => cairo(
            12,
            states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
            states.contains(WidgetState.selected)
                ? semantic.onBrandContainer
                : semantic.textSecondary,
          ),
        ),
        elevation: 0,
        height: 72,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: semantic.cardSurface,
        selectedItemColor: semantic.brandText,
        unselectedItemColor: semantic.textSecondary,
        selectedIconTheme: const IconThemeData(size: 24),
        unselectedIconTheme: const IconThemeData(size: 24),
        selectedLabelStyle: cairo(12, FontWeight.w700, semantic.brandText),
        unselectedLabelStyle: cairo(
          12,
          FontWeight.w600,
          semantic.textSecondary,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        circularTrackColor: colorScheme.surfaceContainerHighest,
        linearTrackColor: colorScheme.surfaceContainerHighest,
        refreshBackgroundColor: semantic.cardSurface,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          semantic.borderStrong.withValues(alpha: 0.55),
        ),
        trackColor: const WidgetStatePropertyAll(Colors.transparent),
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(3),
        crossAxisMargin: const WidgetStatePropertyAll(4),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colorScheme.inverseSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: cairo(12, FontWeight.w500, colorScheme.onInverseSurface),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        waitDuration: const Duration(milliseconds: 350),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: cairo(14, FontWeight.w500, colorScheme.onInverseSurface),
        actionTextColor: colorScheme.inversePrimary,
        closeIconColor: colorScheme.onInverseSurface,
        behavior: SnackBarBehavior.floating,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: semantic.borderSubtle),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[semantic],
    );
  }

  /// Compatibility helpers retained for existing call sites.
  static ThemeData getTheme(bool isDarkMode) {
    return isDarkMode ? darkTheme : lightTheme;
  }

  static ThemeData getThemeForMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => darkTheme,
      ThemeMode.light => lightTheme,
      ThemeMode.system => lightTheme,
    };
  }

  static AppBarTheme getAppBarTheme(bool isDarkMode) {
    return isDarkMode ? darkTheme.appBarTheme : lightTheme.appBarTheme;
  }

  static Color getTextColor(bool isDarkMode, {bool isPrimary = true}) {
    final semantic = isDarkMode ? AppSemanticColors.dark : AppSemanticColors.light;
    return isPrimary ? semantic.textPrimary : semantic.textSecondary;
  }

  static Color getCardColor(bool isDarkMode) {
    return isDarkMode
        ? AppSemanticColors.dark.cardSurface
        : AppSemanticColors.light.cardSurface;
  }

  static Gradient getBackgroundGradient(bool isDarkMode) {
    return isDarkMode
        ? AppSemanticColors.dark.backgroundGradient
        : AppSemanticColors.light.backgroundGradient;
  }
}
