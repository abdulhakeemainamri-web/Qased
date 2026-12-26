import 'package:flutter/material.dart';

/// مكون موحّد لعرض شعار تطبيق «اتحاد الشعراء» بتناسق مع الوضع الليلي والنهاري.
///
/// يختار تلقائياً النسخة المناسبة للتباين البصري:
/// - الخلفيات الداكنة: `assets/brand/logo_dark_bg.png`
/// - الخلفيات الفاتحة: `assets/brand/logo_small.png` للأحجام الصغيرة (<= 64)،
///   أو `assets/brand/logo_light_bg.png` للأحجام الكبيرة.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 80,
    this.onDarkBackground,
    this.semanticLabel = 'شعار اتحاد الشعراء',
  });

  /// العرض والارتفاع المنطقي للشعار (يحافظ على نسبة الأبعاد عبر BoxFit.contain).
  final double size;

  /// تحديد صريح ما إذا كان الشعار معروضاً فوق خلفية داكنة.
  /// عند تركه `null` يُستنتج تلقائياً من `Theme.of(context).brightness`.
  final bool? onDarkBackground;

  final String semanticLabel;

  static const String transparentAsset = 'assets/brand/logo_transparent.png';
  static const String lightBgAsset = 'assets/brand/logo_light_bg.png';
  static const String darkBgAsset = 'assets/brand/logo_dark_bg.png';
  static const String smallAsset = 'assets/brand/logo_small.png';
  static const String appIconAsset = 'assets/brand/app_icon.png';

  @override
  Widget build(BuildContext context) {
    final isDark =
        onDarkBackground ?? Theme.of(context).brightness == Brightness.dark;

    final String assetPath;
    if (isDark) {
      assetPath = darkBgAsset;
    } else if (size <= 64) {
      assetPath = smallAsset;
    } else {
      assetPath = lightBgAsset;
    }

    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
