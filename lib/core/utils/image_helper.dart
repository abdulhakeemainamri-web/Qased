import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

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
    final fallback = fallbackAsset ?? 'assets/images/default_poem_image.png';

    if (imageUrl == null || imageUrl.isEmpty || !imageUrl.startsWith('http')) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(fallback),
            fit: fit,
          ),
        ),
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
        color: Colors.grey[300],
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(fallback),
            fit: fit,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Colors.grey[400],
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
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      backgroundImage: getImageProvider(imageUrl),
      child: Icon(
        Icons.person_outline,
        size: radius,
        color: Colors.white.withValues(alpha: 0.3),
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
