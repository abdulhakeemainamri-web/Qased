/// رموز التصميم (Design Tokens) — مرجع موحد للمسافات ونصف القطر والأيقونات
/// والارتفاعات، تكمل `AppSemanticColors` (للألوان) ولا تحلها.
///
/// قواعد الاستخدام:
/// - لا تُكتب مسافات أو أنصاف أقطار رقمية داخل الشاشات — استهلك من هنا.
/// - لا تُعرّف ألوانًا هنا — الألوان تُقرأ دائمًا من `AppSemanticColors`
///   عبر `context.semanticColors.*`.
/// - كل القيم على شبكة 4pt.
library;

import 'package:flutter/widgets.dart';

/// المسافات على شبكة 4pt.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xl2 = 24;
  static const double xl3 = 32;
  static const double xl4 = 40;

  /// الهامش الأفقي الموحد لمحتوى الشاشات.
  static const double screenGutter = xl;

  /// الحشوة السفلية التي تتركها المحتويات خلف شريط التنقل العائم.
  static const double bottomNavClearance = 104;
}

/// نصف قطر الحواف (بروفايل Qased الموحد).
class AppRadius {
  AppRadius._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 22;
  static const double pill = 999;
}

/// ارتفاع/ظل البطاقات والنوافذ (بدون ابتكار قيم لكل شاشة).
class AppElevation {
  AppElevation._();

  static const double card = 1;
  static const double stickyHeader = 2;
  static const double navigationBar = 8;
  static const double sheet = 16;

  static List<BoxShadow> cardShadow(Color shadowColor) => [
        BoxShadow(
          color: shadowColor,
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> navShadow(Color shadowColor) => [
        BoxShadow(
          color: shadowColor,
          blurRadius: 24,
          offset: const Offset(0, 6),
        ),
      ];
}

/// أحجام الأيقونات الموحدة.
class AppIconSize {
  AppIconSize._();

  static const double small = 18;
  static const double defaultIcon = 22;
  static const double medium = 24;
  static const double large = 28;
  static const double avatarSmall = 36;
}
