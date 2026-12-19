// import 'package:flutter/material.dart';

// /// ألوان التطبيق - تصميم عربي راقي
// class AppColors {
//   // الألوان الأساسية - Primary Colors
//   /// اللون الأساسي الجديد للوضع النهاري (أصفر محسّن)
//   static const Color primaryGold = Color(0xFFF9C846); // أصفر محسّن وحديث
//   static const Color primary = Color.fromARGB(255, 207, 162, 38); // أصفر محسّن (alias)
//   static const Color primaryDark = Color(0xFF1A1A2E); // أزرق داكن عميق
//   static const Color primaryBrown = Color(0xFF3E2723); // بني داكن

//   // الألوان الثانوية - Secondary Colors
//   static const Color secondaryGold = Color(0xFFF9C846); // أصفر محسّن فاتح
//   static const Color secondaryCream = Color(0xFFF9C846); // أصفر محسّن
//   static const Color secondaryBeige = Color(0xFFF9C846); // أصفر محسّن
//   static const Color accent = Color.fromARGB(255, 173, 125, 36); // لون مميز

//   // ألوان الخلفية - Background Colors
//   static const Color backgroundLight = Color(0xFFFFFFFF); // خلفية بيضاء نقية
//   static const Color background = Color(0xFFFFFFFF); // خلفية (alias)
//   static const Color backgroundDark = Color(0xFF0F0F1E); // خلفية داكنة
//   static const Color cardBackground = Color(0xFFFFFFFF); // خلفية الكروت
//   static const Color cardBackgroundDark =
//       Color(0xFF1E1E2E); // خلفية الكروت الداكنة
//   static const Color cream = Color(0xFFFFFFFF); // أبيض نقي

//   // ألوان النصوص - Text Colors
//   static const Color textPrimary = Color(0xFF1A1A1A); // نص أساسي داكن
//   static const Color textSecondary = Color(0xFF4A4A4A); // نص ثانوي
//   static const Color textLight = Color(0xFFFFFFFF); // نص فاتح
//   static const Color textGold = Color(0xFFF9C846); // نص ذهبي محسّن
//   static const Color textDark = Color(0xFF1A1A1A); // نص داكن (alias)

//   // ألوان التفاعل - Interaction Colors
//   static const Color likeRed = Color(0xFFE74C3C); // أحمر الإعجاب
//   static const Color commentBlue = Color(0xFF3498DB); // أزرق التعليق
//   static const Color shareGreen = Color(0xFF27AE60); // أخضر المشاركة

//   // ألوان الحالة - Status Colors
//   static const Color success = Color(0xFF4CAF50); // نجاح
//   static const Color error = Color(0xFFE74C3C); // خطأ
//   static const Color warning = Color(0xFFF39C12); // تحذير
//   static const Color info = Color(0xFF3498DB); // معلومة

//   // ألوان إضافية للوضع النهاري
//   static const Color dividerColor = Color(0xFFE5E5E5); // حدود وخطوط فاتحة
//   static const Color iconColor = Color(0xFF3B3B3B); // أيقونات داكنة

//   // تدرجات لونية - Gradients
//   static const LinearGradient goldGradient = LinearGradient(
//     colors: [Color(0xFFF9C846), Color(0xFFFFB020)],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   static const LinearGradient darkGradient = LinearGradient(
//     colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//   );

//   static const LinearGradient poeticGradient = LinearGradient(
//     colors: [
//       Color(0xFF3E2723),
//       Color(0xFF5D4037),
//       Color(0xFFD4AF37),
//     ],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   // تدرجات لونية شعرية جذابة - Night Mode
//   static const LinearGradient darkPoeticGradient = LinearGradient(
//     colors: [
//       Color(0xFF0F0F1E), // نيلي داكن
//       Color(0xFF1A1A3E), // أرجواني داكن
//       Color(0xFF2D1B4E), // بنفسجي عميق
//     ],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   // تدرج للبطاقات في الوضع الليلي
//   static const LinearGradient darkCardGradient = LinearGradient(
//     colors: [
//       Color(0xFF1E1E2E),
//       Color(0xFF2D2645),
//       Color(0xFF1A1A2E),
//     ],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   // تدرج نهاري جميل
//   static const LinearGradient lightGradient = LinearGradient(
//     colors: [
//       Color(0xFFFFFFFF), // أبيض نقي
//       Color(0xFFFAF6F0), // أبيض دافئ فاتح
//       Color(0xFFF9F5EF), // أبيض دافئ جداً فاتح
//     ],
//     begin: Alignment.topRight,
//     end: Alignment.bottomLeft,
//   );

//   // ظلال - Shadows
//   static BoxShadow cardShadow = BoxShadow(
//     color: Colors.black.withValues(alpha: 0.08),
//     blurRadius: 20,
//     offset: const Offset(0, 4),
//   );

//   static BoxShadow goldShadow = BoxShadow(
//     color: primaryGold.withValues(alpha: 0.3),
//     blurRadius: 15,
//     offset: const Offset(0, 4),
//   );
// }









import 'package:flutter/material.dart';

/// ألوان التطبيق - تصميم عربي راقي وموحد
class AppColors {
  // نظام الألوان الأساسي - Color System
  // ==============================================
  
  // الألوان الأساسية - Primary Palette
  static const Color primaryGold = Color(0xFFD4AF37); // ذهبي كلاسيكي
  static const Color primary = Color(0xFFD4AF37); // اللون الأساسي
  static const Color primaryLight = Color(0xFFE8D282); // ذهبي فاتح
  static const Color primaryDark = Color(0xFF8B6914); // ذهبي داكن
  
  // الألوان المحايدة - Neutral Palette
  static const Color neutralDark = Color(0xFF1A1A2E); // أزرق داكن عميق
  static const Color neutralDarkVariant = Color(0xFF16213E); // أزرق داكن متغير
  static const Color neutralBrown = Color(0xFF3E2723); // بني داكن كلاسيكي
  static const Color neutralBrownLight = Color(0xFF5D4037); // بني فاتح

  // الألوان الثانوية - Secondary Palette
  static const Color secondaryCream = Color(0xFFFAF3E0); // كريمي ناعم
  static const Color secondaryBeige = Color(0xFFF5E6D3); // بيج دافئ
  static const Color secondarySand = Color(0xFFE8D8C4); // رملي فاتح
  static const Color accent = Color(0xFFB8860B); // ذهبي غامق مميز

  // ألوان الخلفية - Background Colors
  // ==============================================
  static const Color backgroundLight = Color(0xFFFAF8F2); // خلفية فاتحة دافئة
  static const Color background = Color(0xFFFAF8F2); // خلفية افتراضية
  static const Color backgroundDark = Color(0xFF0F0F1E); // خلفية داكنة
  static const Color cardBackground = Color(0xFFFFFFFF); // خلفية الكروت فاتحة
  static const Color cardBackgroundDark = Color(0xFF1E1E2E); // خلفية الكروت داكنة
  
  // ألوان السطوح - Surface Colors
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF252537);

  // ألوان النصوص - Text Colors
  // ==============================================
  static const Color textPrimary = Color(0xFF2C2C2C); // نص أساسي داكن
  static const Color textSecondary = Color(0xFF5A5A5A); // نص ثانوي متوسط
  static const Color textTertiary = Color(0xFF888888); // نص ثالثي فاتح
  static const Color textLight = Color(0xFFF5F5F5); // نص فاتح للخلفيات الداكنة
  static const Color textGold = Color(0xFFD4AF37); // نص ذهبي
  static const Color textDark = Color(0xFF1A1A1A); // نص داكن جداً

  // ألوان التفاعل - Interaction Colors
  // ==============================================
  static const Color likeRed = Color(0xFFE74C3C); // أحمر الإعجاب
  static const Color commentBlue = Color(0xFF3498DB); // أزرق التعليق
  static const Color shareGreen = Color(0xFF2ECC71); // أخضر المشاركة
  
  // ألوان الحالة - Status Colors
  static const Color success = Color(0xFF27AE60); // نجاح
  static const Color error = Color(0xFFE74C3C); // خطأ
  static const Color warning = Color(0xFFF39C12); // تحذير
  static const Color info = Color(0xFF2980B9); // معلومة

  // ألوان إضافية - Additional Colors
  // ==============================================
  static const Color dividerColor = Color(0xFFEAEAEA); // حدود وخطوط فاتحة
  static const Color dividerColorDark = Color(0xFF333344); // حدود داكنة
  static const Color iconColor = Color(0xFF4A4A4A); // أيقونات داكنة
  static const Color iconColorLight = Color(0xFFCCCCCC); // أيقونات فاتحة

  // تدرجات لونية - Gradients
  // ==============================================
  
  // تدرجات ذهبية - Gold Gradients
  static const LinearGradient goldGradient = LinearGradient(
    colors: [
      Color(0xFFD4AF37), // ذهبي أساسي
      Color(0xFFF9C846), // ذهبي فاتح
      Color(0xFFB8860B),  // ذهبي غامق
    ],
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

  // تدرجات داكنة - Dark Gradients
  static const LinearGradient darkGradient = LinearGradient(
    colors: [
      Color(0xFF0F0F1E),
      Color(0xFF1A1A2E),
      Color(0xFF16213E),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkPoeticGradient = LinearGradient(
    colors: [
      Color(0xFF1A1A2E), // أزرق داكن
      Color(0xFF2D1B4E), // بنفسجي داكن
      Color(0xFF3E2723), // بني داكن
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [
      Color(0xFF1E1E2E),
      Color(0xFF252537),
      Color(0xFF2A2A3E),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // تدرجات فاتحة - Light Gradients
  static const LinearGradient lightGradient = LinearGradient(
    colors: [
      Color(0xFFFAF8F2), // فاتح دافئ
      Color(0xFFFFFFFF), // أبيض نقي
      Color(0xFFF9F5EF), // أبيض دافئ
    ],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFAF8F2),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // تدرجات شعرية - Poetic Gradients
  static const LinearGradient poeticGradient = LinearGradient(
    colors: [
      Color(0xFF3E2723), // بني داكن
      Color(0xFF5D4037), // بني متوسط
      Color(0xFFD4AF37), // ذهبي
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ظلال - Shadows
  // ==============================================
  static BoxShadow cardShadow = BoxShadow(
    color: const Color(0x1A000000), // 10% opacity
    blurRadius: 16,
    offset: const Offset(0, 4),
    spreadRadius: 0,
  );

  static BoxShadow goldShadow = BoxShadow(
    color: const Color(0x4DD4AF37), // 30% opacity
    blurRadius: 12,
    offset: const Offset(0, 3),
    spreadRadius: 1,
  );

  static BoxShadow lightShadow = BoxShadow(
    color: const Color(0x0D000000), // 5% opacity
    blurRadius: 8,
    offset: const Offset(0, 2),
  );

  static BoxShadow darkShadow = BoxShadow(
    color: const Color(0x33000000), // 20% opacity
    blurRadius: 20,
    offset: const Offset(0, 6),
  );

  // طرق مساعدة - Helper Methods
  // ==============================================
  
  /// الحصول على لون الخلفية المناسب حسب الوضع
  static Color getBackgroundColor(bool isDarkMode) {
    return isDarkMode ? backgroundDark : backgroundLight;
  }

  /// الحصول على لون النص المناسب حسب الوضع
  static Color getTextColor(bool isDarkMode) {
    return isDarkMode ? textLight : textPrimary;
  }

  /// الحصول على لون الخلفية للكروت حسب الوضع
  static Color getCardColor(bool isDarkMode) {
    return isDarkMode ? cardBackgroundDark : cardBackground;
  }

  /// الحصول على التدرج المناسب حسب الوضع
  static Gradient getBackgroundGradient(bool isDarkMode) {
    return isDarkMode ? darkGradient : lightGradient;
  }

  /// الحصول على لون الحدود المناسب حسب الوضع
  static Color getDividerColor(bool isDarkMode) {
    return isDarkMode ? dividerColorDark : dividerColor;
  }
  
  /// الحصول على لون الأيقونات المناسب حسب الوضع
  static Color getIconColor(bool isDarkMode) {
    return isDarkMode ? iconColorLight : iconColor;
  }
}