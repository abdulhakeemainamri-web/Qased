// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'app_colors.dart';

// /// ثيم التطبيق - تصميم عربي راقي
// class AppTheme {
//   // الثيم الفاتح - محسّن للوضع النهاري
//   static ThemeData lightTheme = ThemeData(
//     useMaterial3: true,
//     brightness: Brightness.light,

//     // الألوان الأساسية
//     primaryColor: AppColors.primaryGold,
//     scaffoldBackgroundColor: AppColors.backgroundLight,

//     // نظام الألوان
//     colorScheme: const ColorScheme.light(
//       primary: AppColors.primaryGold,
//       secondary: AppColors.secondaryGold,
//       surface: AppColors.cardBackground,
//       error: AppColors.error,
//       onPrimary: AppColors.textDark,
//       onSecondary: AppColors.textDark,
//       onSurface: AppColors.textPrimary,
//       onError: AppColors.textLight,
//     ),

//     // الخطوط العربية
//     textTheme: TextTheme(
//       // العناوين الكبيرة
//       displayLarge: GoogleFonts.amiri(
//         fontSize: 32,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textPrimary,
//         height: 1.8,
//       ),
//       displayMedium: GoogleFonts.amiri(
//         fontSize: 28,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textPrimary,
//         height: 1.7,
//       ),
//       displaySmall: GoogleFonts.amiri(
//         fontSize: 24,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textPrimary,
//         height: 1.6,
//       ),

//       // العناوين المتوسطة
//       headlineLarge: GoogleFonts.amiri(
//         fontSize: 22,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textPrimary,
//         height: 1.6,
//       ),
//       headlineMedium: GoogleFonts.amiri(
//         fontSize: 20,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textPrimary,
//         height: 1.5,
//       ),
//       headlineSmall: GoogleFonts.amiri(
//         fontSize: 18,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textPrimary,
//         height: 1.5,
//       ),

//       // العناوين الصغيرة
//       titleLarge: GoogleFonts.cairo(
//         fontSize: 18,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textPrimary,
//         height: 1.4,
//       ),
//       titleMedium: GoogleFonts.cairo(
//         fontSize: 16,
//         fontWeight: FontWeight.w500,
//         color: AppColors.textPrimary,
//         height: 1.4,
//       ),
//       titleSmall: GoogleFonts.cairo(
//         fontSize: 14,
//         fontWeight: FontWeight.w500,
//         color: AppColors.textSecondary,
//         height: 1.3,
//       ),

//       // النصوص العادية
//       bodyLarge: GoogleFonts.cairo(
//         fontSize: 16,
//         fontWeight: FontWeight.normal,
//         color: AppColors.textPrimary,
//         height: 1.8,
//       ),
//       bodyMedium: GoogleFonts.cairo(
//         fontSize: 14,
//         fontWeight: FontWeight.normal,
//         color: AppColors.textPrimary,
//         height: 1.6,
//       ),
//       bodySmall: GoogleFonts.cairo(
//         fontSize: 12,
//         fontWeight: FontWeight.normal,
//         color: AppColors.textSecondary,
//         height: 1.5,
//       ),

//       // التسميات
//       labelLarge: GoogleFonts.cairo(
//         fontSize: 14,
//         fontWeight: FontWeight.w500,
//         color: AppColors.textPrimary,
//       ),
//       labelMedium: GoogleFonts.cairo(
//         fontSize: 12,
//         fontWeight: FontWeight.w500,
//         color: AppColors.textSecondary,
//       ),
//       labelSmall: GoogleFonts.cairo(
//         fontSize: 10,
//         fontWeight: FontWeight.w400,
//         color: AppColors.textSecondary,
//       ),
//     ),

//     // شريط التطبيق
//     appBarTheme: AppBarTheme(
//       backgroundColor: AppColors.backgroundLight,
//       elevation: 0,
//       centerTitle: true,
//       titleTextStyle: GoogleFonts.amiri(
//         fontSize: 22,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textPrimary,
//       ),
//       iconTheme: const IconThemeData(
//         color: AppColors.textPrimary,
//       ),
//     ),

//     // الكروت
//     cardTheme: CardTheme(
//       color: AppColors.cardBackground,
//       elevation: 0,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       shadowColor: Colors.black.withValues(alpha: 0.08),
//     ),

//     // الأزرار المرتفعة
//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: AppColors.primaryGold,
//         foregroundColor: AppColors.textLight,
//         elevation: 0,
//         padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         textStyle: GoogleFonts.cairo(
//           fontSize: 16,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     ),

//     // الأزرار المحددة
//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: OutlinedButton.styleFrom(
//         foregroundColor: AppColors.primaryGold,
//         side: const BorderSide(color: AppColors.primaryGold, width: 2),
//         padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         textStyle: GoogleFonts.cairo(
//           fontSize: 16,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     ),

//     // حقول الإدخال
//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: AppColors.cardBackground,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: AppColors.dividerColor),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: AppColors.dividerColor),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: AppColors.primaryGold, width: 2),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: AppColors.error, width: 2),
//       ),
//       labelStyle: GoogleFonts.cairo(
//         fontSize: 14,
//         color: AppColors.textSecondary,
//       ),
//       hintStyle: GoogleFonts.cairo(
//         fontSize: 14,
//         color: AppColors.textSecondary.withValues(alpha: 0.6),
//       ),
//     ),

//     // أيقونات
//     iconTheme: const IconThemeData(
//       color: AppColors.iconColor,
//       size: 24,
//     ),
//   );

//   // الثيم الداكن - الوضع الليلي مع ألوان شعرية جذابة
//   static ThemeData darkTheme = ThemeData(
//     useMaterial3: true,
//     brightness: Brightness.dark,
//     primaryColor: AppColors.primaryGold,
//     scaffoldBackgroundColor: AppColors.backgroundDark,

//     // نظام الألوان محسّن
//     colorScheme: const ColorScheme.dark(
//       primary: AppColors.primaryGold,
//       secondary: AppColors.secondaryGold,
//       surface: AppColors.cardBackgroundDark,
//       error: Color(0xFFFF6B6B), // أحمر فاتح قليلاً للوضع الليلي
//       onPrimary: AppColors.textLight,
//       onSecondary: AppColors.textLight,
//       onSurface: AppColors.textLight,
//       onError: AppColors.textLight,
//     ),

//     // نظام الخطوط العربية محسّن للوضع الليلي
//     textTheme: TextTheme(
//       // العناوين الكبيرة
//       displayLarge: GoogleFonts.amiri(
//         fontSize: 32,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textLight,
//         height: 1.8,
//         letterSpacing: 0.5,
//       ),
//       displayMedium: GoogleFonts.amiri(
//         fontSize: 28,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textLight,
//         height: 1.7,
//         letterSpacing: 0.3,
//       ),
//       displaySmall: GoogleFonts.amiri(
//         fontSize: 24,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textLight,
//         height: 1.6,
//       ),

//       // العناوين المتوسطة
//       headlineLarge: GoogleFonts.amiri(
//         fontSize: 22,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textLight,
//         height: 1.6,
//       ),
//       headlineMedium: GoogleFonts.amiri(
//         fontSize: 20,
//         fontWeight: FontWeight.w600,
//         color: AppColors.primaryGold,
//         height: 1.5,
//       ),
//       headlineSmall: GoogleFonts.amiri(
//         fontSize: 18,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textLight,
//         height: 1.5,
//       ),

//       // النصوص العادية
//       bodyLarge: GoogleFonts.cairo(
//         fontSize: 16,
//         fontWeight: FontWeight.normal,
//         color: AppColors.textLight,
//         height: 1.8,
//       ),
//       bodyMedium: GoogleFonts.cairo(
//         fontSize: 14,
//         fontWeight: FontWeight.normal,
//         color: Color(0xFFE0E0E0), // رمادي فاتح للنصوص
//         height: 1.6,
//       ),
//       bodySmall: GoogleFonts.cairo(
//         fontSize: 12,
//         fontWeight: FontWeight.normal,
//         color: Color(0xFFB0B0B0), // رمادي متوسط
//         height: 1.5,
//       ),

//       // التسميات والعناوين الصغيرة
//       labelLarge: GoogleFonts.cairo(
//         fontSize: 14,
//         fontWeight: FontWeight.w500,
//         color: AppColors.primaryGold,
//       ),
//       labelMedium: GoogleFonts.cairo(
//         fontSize: 12,
//         fontWeight: FontWeight.w500,
//         color: Color(0xFFB0B0B0),
//       ),
//       labelSmall: GoogleFonts.cairo(
//         fontSize: 10,
//         fontWeight: FontWeight.w400,
//         color: Color(0xFF808080),
//       ),
//     ),

//     // شريط التطبيق
//     appBarTheme: AppBarTheme(
//       backgroundColor: const Color(0xFF0F0F1E),
//       elevation: 0,
//       centerTitle: true,
//       titleTextStyle: GoogleFonts.amiri(
//         fontSize: 22,
//         fontWeight: FontWeight.bold,
//         color: AppColors.textLight,
//         letterSpacing: 0.5,
//       ),
//       iconTheme: const IconThemeData(
//         color: AppColors.primaryGold,
//       ),
//     ),

//     // الكروت مع تدرج جميل
//     cardTheme: CardTheme(
//       color: const Color(0xFF1E1E2E),
//       elevation: 0,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       shadowColor: AppColors.primaryGold.withValues(alpha: 0.1),
//     ),

//     // الأزرار المرتفعة
//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         backgroundColor: AppColors.primaryGold,
//         foregroundColor: Colors.black87,
//         elevation: 4,
//         padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         textStyle: GoogleFonts.cairo(
//           fontSize: 16,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     ),

//     // الأزرار المحددة
//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: OutlinedButton.styleFrom(
//         foregroundColor: AppColors.primaryGold,
//         side: const BorderSide(color: AppColors.primaryGold, width: 2),
//         padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         textStyle: GoogleFonts.cairo(
//           fontSize: 16,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     ),

//     // حقول الإدخال
//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: const Color(0xFF2D2645),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(
//           color: Color(0xFF404060),
//           width: 1,
//         ),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(
//           color: Color(0xFF404060),
//           width: 1,
//         ),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(
//           color: AppColors.primaryGold,
//           width: 2,
//         ),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(
//           color: Color(0xFFFF6B6B),
//           width: 2,
//         ),
//       ),
//       labelStyle: GoogleFonts.cairo(
//         fontSize: 14,
//         color: const Color(0xFFB0B0B0),
//       ),
//       hintStyle: GoogleFonts.cairo(
//         fontSize: 14,
//         color: const Color(0xFF808080),
//       ),
//     ),

//     // الأيقونات
//     iconTheme: const IconThemeData(
//       color: AppColors.primaryGold,
//       size: 24,
//     ),
//   );
// }








import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// ثيم التطبيق - تصميم عربي راقي وموحد
class AppTheme {
  // الثيم الفاتح - الوضع النهاري
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    // الألوان الأساسية
    primaryColor: AppColors.primaryGold,
    scaffoldBackgroundColor: AppColors.backgroundLight,

    // نظام الألوان
    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryGold,
      primaryContainer: AppColors.primaryLight,
      secondary: AppColors.secondaryCream,
      secondaryContainer: AppColors.secondaryBeige,
      surface: AppColors.surfaceLight,
      surfaceContainerHighest: AppColors.cardBackground,
      error: AppColors.error,
      onPrimary: AppColors.textDark,
      onSecondary: AppColors.textDark,
      onSurface: AppColors.textPrimary,
      onError: AppColors.textLight,
    ),

    // الخطوط العربية
    textTheme: TextTheme(
      // العناوين الكبيرة
      displayLarge: GoogleFonts.amiri(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        height: 1.8,
      ),
      displayMedium: GoogleFonts.amiri(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        height: 1.7,
      ),
      displaySmall: GoogleFonts.amiri(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.6,
      ),

      // العناوين المتوسطة
      headlineLarge: GoogleFonts.amiri(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        height: 1.6,
      ),
      headlineMedium: GoogleFonts.amiri(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.5,
      ),
      headlineSmall: GoogleFonts.amiri(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.5,
      ),

      // العناوين الصغيرة
      titleLarge: GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.4,
      ),
      titleMedium: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        height: 1.4,
      ),
      titleSmall: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
        height: 1.3,
      ),

      // النصوص العادية
      bodyLarge: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: AppColors.textPrimary,
        height: 1.8,
      ),
      bodyMedium: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: AppColors.textPrimary,
        height: 1.6,
      ),
      bodySmall: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: AppColors.textSecondary,
        height: 1.5,
      ),

      // التسميات
      labelLarge: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      labelMedium: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
      labelSmall: GoogleFonts.cairo(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: AppColors.textTertiary,
      ),
    ),

    // شريط التطبيق
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.backgroundLight,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.amiri(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      iconTheme: IconThemeData(
        color: AppColors.iconColor,
      ),
      toolbarTextStyle: GoogleFonts.cairo(
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
    ),

    // الكروت
    cardTheme: CardTheme(
      color: AppColors.cardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      shadowColor: Colors.black.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
    ),

    // الأزرار المرتفعة
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGold,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // الأزرار النصية
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryGold,
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),

    // الأزرار المحددة
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryGold,
        side: const BorderSide(color: AppColors.primaryGold, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // حقول الإدخال
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.dividerColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryGold, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      labelStyle: GoogleFonts.cairo(
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
      hintStyle: GoogleFonts.cairo(
        fontSize: 14,
        color: AppColors.textSecondary.withValues(alpha: 0.6),
      ),
      errorStyle: GoogleFonts.cairo(
        fontSize: 12,
        color: AppColors.error,
      ),
      floatingLabelStyle: GoogleFonts.cairo(
        fontSize: 14,
        color: AppColors.primaryGold,
      ),
    ),

    // الأيقونات
    iconTheme: IconThemeData(
      color: AppColors.iconColor,
      size: 24,
    ),

    // التقسيم
    dividerTheme: DividerThemeData(
      color: AppColors.dividerColor,
      thickness: 1,
      space: 20,
    ),

    // القوائم
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(AppColors.cardBackground),
        elevation: WidgetStateProperty.all(2),
      ),
    ),

    // شريط التمرير
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.primaryGold.withValues(alpha: 0.3)),
      trackColor: WidgetStateProperty.all(AppColors.dividerColor.withValues(alpha: 0.1)),
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(3),
    ),

    // إشارة التقدم
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primaryGold,
      circularTrackColor: AppColors.dividerColor,
    ),
  );

  // الثيم الداكن - الوضع الليلي
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    // الألوان الأساسية
    primaryColor: AppColors.primaryGold,
    scaffoldBackgroundColor: AppColors.backgroundDark,

    // نظام الألوان
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryGold,
      primaryContainer: AppColors.primaryDark,
      secondary: AppColors.secondaryCream,
      secondaryContainer: AppColors.secondaryBeige,
      surface: AppColors.surfaceDark,
      surfaceContainerHighest: AppColors.cardBackgroundDark,
      error: AppColors.error,
      onPrimary: AppColors.textDark,
      onSecondary: AppColors.textLight,
      onSurface: AppColors.textLight,
      onError: AppColors.textLight,
    ),

    // نظام الخطوط العربية للوضع الليلي
    textTheme: TextTheme(
      // العناوين الكبيرة
      displayLarge: GoogleFonts.amiri(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.textLight,
        height: 1.8,
      ),
      displayMedium: GoogleFonts.amiri(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: AppColors.textLight,
        height: 1.7,
      ),
      displaySmall: GoogleFonts.amiri(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.textLight,
        height: 1.6,
      ),

      // العناوين المتوسطة
      headlineLarge: GoogleFonts.amiri(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppColors.textLight,
        height: 1.6,
      ),
      headlineMedium: GoogleFonts.amiri(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textGold,
        height: 1.5,
      ),
      headlineSmall: GoogleFonts.amiri(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textLight,
        height: 1.5,
      ),

      // العناوين الصغيرة
      titleLarge: GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textLight,
        height: 1.4,
      ),
      titleMedium: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textLight,
        height: 1.4,
      ),
      titleSmall: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textLight,
        height: 1.3,
      ),

      // النصوص العادية
      bodyLarge: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: AppColors.textLight,
        height: 1.8,
      ),
      bodyMedium: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: Color(0xFFE0E0E0),
        height: 1.6,
      ),
      bodySmall: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: Color(0xFFB0B0B0),
        height: 1.5,
      ),

      // التسميات
      labelLarge: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textGold,
      ),
      labelMedium: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Color(0xFFB0B0B0),
      ),
      labelSmall: GoogleFonts.cairo(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: Color(0xFF808080),
      ),
    ),

    // شريط التطبيق
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.neutralDark,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.amiri(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppColors.textLight,
      ),
      iconTheme: IconThemeData(
        color: AppColors.iconColorLight,
      ),
      toolbarTextStyle: GoogleFonts.cairo(
        fontSize: 16,
        color: AppColors.textLight,
      ),
    ),

    // الكروت
    cardTheme: CardTheme(
      color: AppColors.cardBackgroundDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      shadowColor: Colors.black.withValues(alpha: 0.3),
      surfaceTintColor: Colors.transparent,
    ),

    // الأزرار المرتفعة
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGold,
        foregroundColor: AppColors.textDark,
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // الأزرار النصية
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryGold,
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),

    // الأزرار المحددة
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryGold,
        side: const BorderSide(color: AppColors.primaryGold, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // حقول الإدخال
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardBackgroundDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.dividerColorDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.dividerColorDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryGold, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      labelStyle: GoogleFonts.cairo(
        fontSize: 14,
        color: Color(0xFFB0B0B0),
      ),
      hintStyle: GoogleFonts.cairo(
        fontSize: 14,
        color: Color(0xFF808080),
      ),
      errorStyle: GoogleFonts.cairo(
        fontSize: 12,
        color: AppColors.error,
      ),
      floatingLabelStyle: GoogleFonts.cairo(
        fontSize: 14,
        color: AppColors.primaryGold,
      ),
    ),

    // الأيقونات
    iconTheme: IconThemeData(
      color: AppColors.iconColorLight,
      size: 24,
    ),

    // التقسيم
    dividerTheme: DividerThemeData(
      color: AppColors.dividerColorDark,
      thickness: 1,
      space: 20,
    ),

    // القوائم
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(AppColors.cardBackgroundDark),
        elevation: WidgetStateProperty.all(2),
      ),
    ),

    // شريط التمرير
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.primaryGold.withValues(alpha: 0.5)),
      trackColor: WidgetStateProperty.all(AppColors.dividerColorDark.withValues(alpha: 0.1)),
      thickness: WidgetStateProperty.all(6),
      radius: const Radius.circular(3),
    ),

    // إشارة التقدم
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primaryGold,
      circularTrackColor: AppColors.dividerColorDark,
    ),

    // الزوايا الدائرية
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.neutralDark,
      contentTextStyle: GoogleFonts.cairo(
        color: AppColors.textLight,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );

  // طرق مساعدة - Helper Methods
  // ==============================================
  
  /// الحصول على الثيم المناسب حسب الوضع
  static ThemeData getTheme(bool isDarkMode) {
    return isDarkMode ? darkTheme : lightTheme;
  }

  /// الحصول على شريط التطبيق المناسب
  static AppBarTheme getAppBarTheme(bool isDarkMode) {
    return isDarkMode ? darkTheme.appBarTheme : lightTheme.appBarTheme;
  }

  /// الحصول على لون النص المناسب
  static Color getTextColor(bool isDarkMode, {bool isPrimary = true}) {
    if (isDarkMode) {
      return isPrimary ? AppColors.textLight : Color(0xFFB0B0B0);
    } else {
      return isPrimary ? AppColors.textPrimary : AppColors.textSecondary;
    }
  }

  /// الحصول على لون الخلفية للكروت
  static Color getCardColor(bool isDarkMode) {
    return isDarkMode ? AppColors.cardBackgroundDark : AppColors.cardBackground;
  }

  /// الحصول على التدرج المناسب للخلفية
  static Gradient getBackgroundGradient(bool isDarkMode) {
    return isDarkMode ? AppColors.darkGradient : AppColors.lightGradient;
  }
}
