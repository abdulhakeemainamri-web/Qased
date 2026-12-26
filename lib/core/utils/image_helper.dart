import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_semantic_colors.dart';

class ImageHelper {
  /// تحويل آمن لـ URL إلى ImageProvider
  static ImageProvider? getImageProvider(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }

    // تحقق من أن الـ URL صحيح
    if (!url.startsWith('http')) {
      return null;
    }

    try {
      Uri.parse(url);
      return CachedNetworkImageProvider(url);
    } catch (_) {
      return null;
    }
  }

  /// بناء صورة شبكة مع fallback
  static Widget buildNetworkImage({
    required String? imageUrl,
    required double width,
    required double height,
    BoxFit fit = BoxFit.cover,
    String? fallbackAsset,
  }) {
    // fallbackAsset is retained for API compatibility. The current bundled
    // fallback asset is not guaranteed to exist, so placeholders use a
    // themed neutral surface instead of a fragile DecorationImage lookup.

    if (imageUrl == null || imageUrl.isEmpty || !imageUrl.startsWith('http')) {
      return Builder(
        builder: (context) {
          final semantic = context.semanticColors;
          return Container(
            width: width,
            height: height,
            color: semantic.surfaceSubtle,
            child: Icon(
              Icons.image_outlined,
              size: 40,
              color: semantic.iconSecondary,
            ),
          );
        },
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Container(
        width: width,
        height: height,
        color: context.semanticColors.shimmerBase,
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        color: context.semanticColors.surfaceSubtle,
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: context.semanticColors.iconSecondary,
            size: 40,
          ),
        ),
      ),
    );
  }

  /// بناء صورة دائرية مع fallback
  static Widget buildCircleImage({
    required String? imageUrl,
    required double radius,
    required Color backgroundColor,
  }) {
    final iconColor =
        ThemeData.estimateBrightnessForColor(backgroundColor) ==
                Brightness.dark
            ? AppSemanticColors.dark.iconPrimary
            : AppSemanticColors.light.iconPrimary;
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      backgroundImage: getImageProvider(imageUrl),
      child: Icon(
        Icons.person_outline,
        size: radius,
        color: iconColor.withValues(alpha: 0.55),
      ),
    );
  }

  /// التحقق من صحة الـ URL
  static bool isValidImageUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    if (!url.startsWith('http')) return false;

    try {
      Uri.parse(url);
      return true;
    } catch (_) {
      return false;
    }
  }
}
