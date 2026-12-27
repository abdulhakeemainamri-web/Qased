import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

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
