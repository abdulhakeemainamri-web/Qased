import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../media/media_dimensions.dart';
import 'media_storage_service.dart';

/// مولّد مصغرات الصور (≈480px JPEG) — يُنفذ في isolate منفصل (`compute`)
/// حتى لا تتجمّد الواجهة أثناء معالجة صور كاملة الحجم.
///
/// كل الفشل اختياري: أي خطأ يرجع null ويُتجاهل بأمان — المنشور لا يعتمد على المصغر.
class ImageThumbnailService {
  ImageThumbnailService._();

  static final ImageThumbnailService instance = ImageThumbnailService._();

  static const int thumbWidth = 480;
  static const int thumbQuality = 75;

  /// تقليص ملف صورة موجود إلى أطول ضلع ≤ [maxEdge] وإخراج JPEG دائم.
  /// يُستخدم لإطارات الفيديو المولّدة تلقائيًا (قد تكون بدقة الفيديو
  /// كاملة) قبل رفعها — توفر حجمًا وذاكرة دون المساس بوضوح الغلاف.
  Future<File?> downscaleToMaxEdgeDurable(
    File source, {
    int maxEdge = 720,
    int quality = 80,
    String? poemId,
    String kind = 'thumbnail',
  }) async {
    try {
      final bytes = await source.readAsBytes();
      final out = await compute(
        _downscaleIsolate,
        _DownscaleTask(bytes, maxEdge, quality),
      );
      if (out == null) return null;
      final tmpDir = await getTemporaryDirectory();
      final tmp = File(
          '${tmpDir.path}/cover_ds_${DateTime.now().microsecondsSinceEpoch}.jpg');
      await tmp.writeAsBytes(out, flush: true);
      final durable = await MediaStorageService.instance.importFile(
        tmp,
        kind: kind,
        poemId: poemId,
      );
      try {
        await tmp.delete();
      } catch (_) {}
      return durable.path == tmp.path ? null : durable;
    } catch (e) {
      debugPrint('⚠️ ImageThumbnailService.downscaleToMaxEdgeDurable: $e');
      return null;
    }
  }

  /// أبعاد الصورة بالبكسل من البايتات — عبر `compute` (لا تجميد).
  /// يعيد null عند تعذر الفك.
  Future<({int width, int height})?> probeDimensions(Uint8List bytes) async {
    try {
      final dims = await compute(_probeDimensionsIsolate, bytes);
      return dims == null ? null : (width: dims[0], height: dims[1]);
    } catch (_) {
      return null;
    }
  }

  /// تدوير بايتات الصورة بـ 0/90/180/270 — داخل `compute`.
  /// يعيد البايتات كما هي عند زوايا غير ربعية (لا تدوير).
  Future<Uint8List?> rotateBytes(Uint8List bytes, int degrees) async {
    final r = ((degrees % 360) + 360) % 360;
    if (r == 0) return bytes;
    try {
      return await compute(_rotateIsolate, _RotateTask(bytes, r));
    } catch (_) {
      return null;
    }
  }

  /// قص «قص المستخدم» إلى نسبة عرض محددة وإخراج غلاف دائم (JPEG).
  ///
  /// - [aspectRatio] نسبة العرض المطلوبة (عرض/ارتفاع) — تُشتق من نسبة
  ///   أبعاد الفيديو الفعالة في الشاشة المستدعية (الفيديو هو المرجع).
  /// - [viewportW/H] أبعاد إطار القص المعروضة بالبكسل المنطقي في الواجهة —
  ///   المعاملات [scale]/[offsetDx]/[offsetDy] يجب أن تأتي من **نفس** الإطار.
  /// - [scale] تكبير المستخدم فوق مقياس التغطية (1 = ملاءمة، ≥1 للقص).
  /// - الناتج ≤ [maxEdge] بكسل على أطول ضلع — حفظ للذاكرة والرفع.
  /// - الملف الناتج دائم عبر MediaStorageService (لا مسارات مؤقتة تُحفظ).
  Future<File?> cropToAspectDurable(
    Uint8List bytes, {
    required double aspectRatio,
    required double viewportW,
    required double viewportH,
    required double scale,
    required double offsetDx,
    required double offsetDy,
    int maxEdge = 1080,
    int quality = 85,
    String? poemId,
  }) async {
    try {
      final cropped = await compute(
        _cropIsolate,
        _CropTask(
          bytes: bytes,
          aspectRatio: aspectRatio,
          viewportW: viewportW,
          viewportH: viewportH,
          scale: scale,
          offsetDx: offsetDx,
          offsetDy: offsetDy,
          maxEdge: maxEdge,
          quality: quality,
        ),
      );
      if (cropped == null) return null;

      final tmpDir = await getTemporaryDirectory();
      final tmp = File(
          '${tmpDir.path}/cover_${DateTime.now().microsecondsSinceEpoch}.jpg');
      await tmp.writeAsBytes(cropped, flush: true);
      final durable = await MediaStorageService.instance.importFile(
        tmp,
        kind: 'thumbnail',
        poemId: poemId,
      );
      try {
        await tmp.delete();
      } catch (_) {}
      return durable.path == tmp.path ? null : durable;
    } catch (e) {
      debugPrint('⚠️ ImageThumbnailService.cropToAspectDurable: $e');
      return null;
    }
  }

  /// يولّد نسخة مصغرة دائمة للصورة (داخل qased_media/.../thumbnail/).
  /// [poemId] يُمرَّر لاشتقاق مسار منظم مرتبط بالمنشور.
  Future<File?> generateThumbnail(File source,
      {required String poemId}) async {
    try {
      final bytes = await source.readAsBytes();
      final task = _ThumbTask(bytes, thumbWidth, thumbQuality);
      final thumbBytes = await compute(_decodeResizeEncode, task);
      if (thumbBytes == null) return null;

      // ملف مؤقت ثم نسخة دائمة عبر مسار التخزين المنظم (idempotent)
      final tmpDir = await getTemporaryDirectory();
      final tmp = File(
          '${tmpDir.path}/thumb_${DateTime.now().microsecondsSinceEpoch}.jpg');
      await tmp.writeAsBytes(thumbBytes, flush: true);
      final durable = await MediaStorageService.instance.importFile(
        tmp,
        kind: 'thumbnail',
        poemId: poemId,
      );
      try {
        await tmp.delete();
      } catch (_) {}
      return durable.path == tmp.path // لا نسخ عند الفشل النهائي
          ? null
          : durable;
    } catch (e) {
      debugPrint('⚠️ ImageThumbnailService: $e');
      return null;
    }
  }
}

class _ThumbTask {
  const _ThumbTask(this.bytes, this.width, this.quality);

  final Uint8List bytes;
  final int width;
  final int quality;
}

/// دالة متوازية (isolate) — لا تلمس أي حالة واجهة.
Uint8List? _decodeResizeEncode(_ThumbTask task) {
  try {
    final decoded = img.decodeImage(task.bytes);
    if (decoded == null) return null;
    final resized =
        decoded.width > task.width ? img.copyResize(decoded, width: task.width) : decoded;
    return Uint8List.fromList(img.encodeJpg(resized, quality: task.quality));
  } catch (_) {
    return null;
  }
}

class _RotateTask {
  const _RotateTask(this.bytes, this.degrees);
  final Uint8List bytes;
  final int degrees;
}

class _CropTask {
  const _CropTask({
    required this.bytes,
    required this.aspectRatio,
    required this.viewportW,
    required this.viewportH,
    required this.scale,
    required this.offsetDx,
    required this.offsetDy,
    required this.maxEdge,
    required this.quality,
  });

  final Uint8List bytes;
  final double aspectRatio;
  final double viewportW;
  final double viewportH;
  final double scale;
  final double offsetDx;
  final double offsetDy;
  final int maxEdge;
  final int quality;
}

List<int>? _probeDimensionsIsolate(Uint8List bytes) {
  try {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    return [decoded.width, decoded.height];
  } catch (_) {
    return null;
  }
}

Uint8List? _rotateIsolate(_RotateTask task) {
  try {
    final decoded = img.decodeImage(task.bytes);
    if (decoded == null) return null;
    final rotated = img.copyRotate(decoded, angle: task.degrees);
    // PNG لا يفقد بالضغط المتكرر أثناء خطوات التحرير
    return Uint8List.fromList(img.encodePng(rotated));
  } catch (_) {
    return null;
  }
}

/// دالة متوازية (isolate) — القص الحقيقي حسب معاملات الواجهة.
Uint8List? _cropIsolate(_CropTask task) {
  assert(
    (task.viewportW / task.viewportH - task.aspectRatio).abs() < 0.05,
    'viewport ratio must match the target aspect ratio',
  );
  try {
    final decoded = img.decodeImage(task.bytes);
    if (decoded == null) return null;
    final rect = cropRect(
      imageWidth: decoded.width,
      imageHeight: decoded.height,
      viewportW: task.viewportW,
      viewportH: task.viewportH,
      scale: task.scale,
      offsetDx: task.offsetDx,
      offsetDy: task.offsetDy,
    );
    var cropped = img.copyCrop(
      decoded,
      x: rect.left,
      y: rect.top,
      width: rect.width,
      height: rect.height,
    );
    // سقف أطول ضلع — لا تُرفع صور > maxEdge (حجم رفع وذاكرة)
    final longest =
        cropped.width > cropped.height ? cropped.width : cropped.height;
    if (longest > task.maxEdge) {
      cropped = cropped.width >= cropped.height
          ? img.copyResize(cropped, width: task.maxEdge)
          : img.copyResize(cropped, height: task.maxEdge);
    }
    return Uint8List.fromList(img.encodeJpg(cropped, quality: task.quality));
  } catch (_) {
    return null;
  }
}


class _DownscaleTask {
  const _DownscaleTask(this.bytes, this.maxEdge, this.quality);
  final Uint8List bytes;
  final int maxEdge;
  final int quality;
}

Uint8List? _downscaleIsolate(_DownscaleTask task) {
  try {
    final decoded = img.decodeImage(task.bytes);
    if (decoded == null) return null;
    final longest =
        decoded.width > decoded.height ? decoded.width : decoded.height;
    final scaled = longest > task.maxEdge
        ? (decoded.width >= decoded.height
            ? img.copyResize(decoded, width: task.maxEdge)
            : img.copyResize(decoded, height: task.maxEdge))
        : decoded;
    return Uint8List.fromList(img.encodeJpg(scaled, quality: task.quality));
  } catch (_) {
    return null;
  }
}
