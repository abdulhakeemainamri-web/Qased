import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../media/media_dimensions.dart';
import 'app_logger.dart';
import 'video_compression_service.dart';

/// مرشح غلاف مستخرج من الفيديو مع إحصاءات صلاحيته.
class VideoFrameCandidate {
  final String path;
  final int positionMs;

  /// متوسط اللمعان (0-255) والانحراف المعياري — أدنى من العتبات تُرفض.
  final double meanLuminance;
  final double stddev;

  const VideoFrameCandidate({
    required this.path,
    required this.positionMs,
    required this.meanLuminance,
    required this.stddev,
  });

  bool get isValid =>
      !isInvalidFrameStats(mean: meanLuminance, stddev: stddev);
}

/// خدمة استخراج إطارات غلاف الفيديو — تتحقق إحصائيًا من كل إطار وتقصي
/// الإطارات السوداء/الفارغة بدل عرضها كخيارات «صالحة».
///
/// التصميم:
/// - محطات توقيت [0.1 .. 0.9] من المدة (تجنب أول/آخر لحظة عشوائيًا).
/// - كل إطار يُفكّ على صورة صغيرة (maxSide≈96) فقط لغرض الإحصاء —
///   فالفحص رخيص ويُنفذ داخل `compute` (لا تجميد للواجهة).
/// - الإطار الفاشل يُعاد استخراجه بإزاحة ثابتة (±600ms أسود / ±6000ms مفقود) مرتين ثم يُستبعد.
/// - `generateThumbnail` في خدمة الضغط يعيد استخدام [bestFrame] —
///   نفس الضمانات لكل فيديو يُنشر (أيضًا عند الاستبدال التلقائي).
class VideoThumbnailService {
  VideoThumbnailService._();
  static final VideoThumbnailService instance = VideoThumbnailService._();

  /// استخرج [count] مرشحًا صالحًا (أو أقل لو تعذر) من [videoFile].
  /// تُستبعد المرشحات السوداء — القائمة المعادة لا تحتوي إطارات فاشلة.
  Future<List<VideoFrameCandidate>> extractFrames(
    File videoFile, {
    required int durationMs,
    int count = 6,
  }) async {
    final results = <VideoFrameCandidate>[];
    if (durationMs <= 0) return results;

    final fractions = const [0.08, 0.2, 0.35, 0.5, 0.65, 0.8, 0.92];
    final targets = [
      for (final f in fractions) (durationMs * f).round(),
    ].take(count);

    for (final positionMs in targets) {
      final candidate = await _extractValidated(videoFile, positionMs);
      if (candidate != null) results.add(candidate);
    }
    return results;
  }

  /// أول إطار صالح بدءًا من [atFraction] — للتوليد التلقائي (غلاف/مصغرة).
  /// يجرب محطات تصاعدية (15% ثم 5/35/60/80%) ويستسلم بـ null.
  Future<File?> bestFrame(File videoFile, {double atFraction = 0.18}) async {
    int? durationMs;
    try {
      final info = await VideoCompressionService().getMediaInfo(videoFile);
      durationMs = info?.durationMs;
    } catch (_) {
      durationMs = null;
    }
    if (durationMs == null || durationMs <= 0) {
      // مدة مجهولة: نجرب موضعًا مبكرًا — إن تعذر، لا شيء
      final fallback = await _extractValidated(videoFile, 1500);
      return fallback == null ? null : File(fallback.path);
    }
    final stations = <double>[atFraction, 0.05, 0.35, 0.6, 0.8];
    for (final f in stations) {
      final position = (durationMs * f).round().clamp(0, durationMs - 1);
      final candidate = await _extractValidated(videoFile, position);
      if (candidate != null) return File(candidate.path);
    }
    return null;
  }

  /// استخراج عند موضع محدد + تحقق إحصائي + إعادة بإزاحة ثابتة (±600ms أسود، ±6000ms مفقود).
  Future<VideoFrameCandidate?> _extractValidated(
    File videoFile,
    int positionMs, {
    int attempt = 0,
  }) async {
    final compression = VideoCompressionService();
    final frame = await compression.extractFrame(
      videoFile,
      positionMs: positionMs,
      quality: 80,
    );
    if (frame == null || !await frame.exists()) {
      if (attempt < 2) {
        final shifted = (positionMs + (attempt.isEven ? 6000 : -6000)).clamp(0, 1 << 30);
        return _extractValidated(videoFile, shifted, attempt: attempt + 1);
      }
      return null;
    }
    final stats = await _analyzeFrame(frame);
    if (stats == null) {
      // تعذر فك الصورة — الإطار غير موثوق
      if (attempt < 2) {
        return _extractValidated(videoFile, positionMs + 500, attempt: attempt + 1);
      }
      return null;
    }
    if (isInvalidFrameStats(mean: stats.mean, stddev: stats.stddev)) {
      if (attempt < 2) {
        // إزاحة +/−600ms من المدة الحالية للموضع
        final shifted =
            (positionMs + (attempt.isEven ? 600 : -600)).clamp(0, 1 << 30);
        return _extractValidated(videoFile, shifted, attempt: attempt + 1);
      }
      // أبلغ عن الإطار الفاشل واحذفه — لا يُعرض كخيار
      AppLogger.info(
          '🚫 Discarding invalid frame at ${positionMs}ms (mean=${stats.mean.toStringAsFixed(1)}, stddev=${stats.stddev.toStringAsFixed(1)})');
      try {
        await frame.delete();
      } catch (_) {}
      return null;
    }
    return VideoFrameCandidate(
      path: frame.path,
      positionMs: positionMs,
      meanLuminance: stats.mean,
      stddev: stats.stddev,
    );
  }

  /// إحصاءات اللمعان على نسخة صغيرة — داخل isolate عبر compute.
  Future<_FrameStats?> _analyzeFrame(File frame) async {
    try {
      final bytes = await frame.readAsBytes();
      if (bytes.isEmpty) return null;
      final result = await compute(_frameStatsIsolate, bytes);
      if (result == null || result.length < 2) return null;
      return _FrameStats(result[0], result[1]);
    } catch (_) {
      return null;
    }
  }
}

class _FrameStats {
  final double mean;
  final double stddev;
  const _FrameStats(this.mean, this.stddev);
}

/// دالة `compute` — بلا أي حالة؛ تفك على نسخة مصغرة وتحسب المتوسط
/// والانحراف المعياري لمتوسط قنوات RGB. تعيد [mean, stddev].
List<double>? _frameStatsIsolate(Uint8List bytes) {
  try {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final w = decoded.width;
    final h = decoded.height;
    if (w <= 0 || h <= 0) return null;
    // تصغير صارم للسرعة: أي بعد يتجاوز 96 يُقلص تناسبيًا
    final maxSide = w > h ? w : h;
    final small = maxSide > 96
        ? img.copyResize(decoded, width: (w * 96 / maxSide).round().clamp(1, 96),
            height: (h * 96 / maxSide).round().clamp(1, 96))
        : decoded;

    var sum = 0.0;
    var sumSq = 0.0;
    var n = 0;
    for (final pixel in small) {
      final r = pixel.r.toDouble();
      final g = pixel.g.toDouble();
      final b = pixel.b.toDouble();
      final lum = 0.2126 * r + 0.7152 * g + 0.0722 * b;
      sum += lum;
      sumSq += lum * lum;
      n++;
    }
    if (n == 0) return null;
    final mean = sum / n;
    final variance = (sumSq / n) - mean * mean;
    final stddev = variance <= 0 ? 0.0 : math.sqrt(variance).toDouble();
    return [mean, stddev];
  } catch (_) {
    return null;
  }
}
