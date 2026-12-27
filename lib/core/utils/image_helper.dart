import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/media_storage_service.dart';
import '../theme/app_semantic_colors.dart';

class ImageHelper {
  /// تحويل آمن لمرجع صورة (رابط شبكة أو مسار ملف محلي دائم) إلى ImageProvider.
  ///
  /// الصور المحلية تُعرض حتى دون اتصال؛ والمرجع الفارغ/غير الصالح يعيد
  /// null ليظهر بديل الواجهة (أحرف افتتاحية/أيقونة) — لا صورة افتراضية
  /// موحدة بين المستخدمين أبداً.
  static ImageProvider? getImageProvider(String? url) {
    if (url == null || url.trim().isEmpty) {
      return null;
    }
    final kind = MediaStorageService.classifyRef(url);
    if (kind == MediaRefKind.localFile) {
      return FileImage(File(MediaStorageService.stripFileScheme(url.trim())));
    }
    if (kind != MediaRefKind.network) {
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

    final kind = MediaStorageService.classifyRef(imageUrl);
    if (kind == MediaRefKind.localFile) {
      return Image.file(
        File(MediaStorageService.stripFileScheme(imageUrl!.trim())),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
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
    if (kind != MediaRefKind.network) {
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

    // classifyRef == network ⇒ imageUrl غير null وغير فارغ (متحقق منه أعلاه)
    return CachedNetworkImage(
      imageUrl: imageUrl!,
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

  /// التحقق من صحة مرجع الصورة: رابط شبكة صالح أو مسار ملف محلي صالح.
  static bool isValidImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final kind = MediaStorageService.classifyRef(url);
    if (kind == MediaRefKind.network) {
      try {
        Uri.parse(url);
        return true;
      } catch (_) {
        return false;
      }
    }
    if (kind == MediaRefKind.localFile) {
      final path = MediaStorageService.stripFileScheme(url.trim()).toLowerCase();
      return path.endsWith('.jpg') ||
          path.endsWith('.jpeg') ||
          path.endsWith('.png') ||
          path.endsWith('.webp') ||
          path.endsWith('.gif');
    }
    return false;
  }
}
