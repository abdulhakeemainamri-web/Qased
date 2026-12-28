import 'dart:io';
import 'package:video_compress/video_compress.dart';
import 'logger_service.dart';

enum CompressionQuality {
  low,
  medium,
  high,
}

/// معلومات ملف فيديو مقروءة من النظام (لا تُخزَّن — للعرض في المحرر).
class VideoMediaInfo {
  final int? width;
  final int? height;
  final int? durationMs;
  final int? fileSizeBytes;
  final int? orientation;

  const VideoMediaInfo({
    this.width,
    this.height,
    this.durationMs,
    this.fileSizeBytes,
    this.orientation,
  });

  double? get aspectRatio =>
      (width != null && height != null && height! > 0) ? width! / height! : null;

  /// نسبة العرض بعد مراعاة Rotation Metadata (اتجاه 90/270 يقلب الأبعاد) —
  /// نسبة العرض الفعلية كما سيعرضها المشغّل، لا نسبة البايتات الخام.
  double? get effectiveAspectRatio {
    var w = width;
    var h = height;
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    final o = orientation ?? 0;
    if (o % 180 == 90) {
      final t = w;
      w = h;
      h = t;
    }
    return w / h;
  }
}

class CompressionResult {
  final File compressedFile;
  final int originalSizeBytes;
  final int compressedSizeBytes;
  final String duration;

  CompressionResult({
    required this.compressedFile,
    required this.originalSizeBytes,
    required this.compressedSizeBytes,
    required this.duration,
  });

  double get compressionRatio =>
      (1 - (compressedSizeBytes / originalSizeBytes)) * 100;

  String get originalSizeString => _formatBytes(originalSizeBytes);
  String get compressedSizeString => _formatBytes(compressedSizeBytes);

  static String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }
}

class VideoCompressionService {
  static final VideoCompressionService _instance =
      VideoCompressionService._internal();

  /// معدل الإطارات المفروض للمخرج الذهبي للنشر (قرار F23 — موثق لا تخمين):
  /// 30 إطارًا كافية للتلاوة الشعرية/الفيديو العادي وتُبقي الحجم مضبوطًا.
  /// **ينتظر فحص سلوك video_compress 3.1.4 على الجهاز** قبل حذفه والاعتماد على مصدر الفيديو.
  static const int _targetFrameRate = 30;

  factory VideoCompressionService() {
    return _instance;
  }

  VideoCompressionService._internal();

  final LoggerService _logger = LoggerService();

  Future<CompressionResult?> compressVideo(
    File videoFile, {
    CompressionQuality quality = CompressionQuality.medium,
    Function(double)? onProgress,

    /// قص اختياري (بالميلي ثانية) — يُمرَّر مباشرة إلى `compressVideo`
    /// في حزمة video_compress؛ الناتج = الجزء [startTimeMs, startTimeMs+durationMs].
    int? startTimeMs,
    int? durationMs,
  }) async {
    try {
      _logger.info('🔄 Starting video compression: ${videoFile.path}');

      final originalSize = await videoFile.length();
      _logger.debug('📊 Original size: ${_formatBytes(originalSize)}');

      // الاشتراك يُلغى في finally — النسخة السابقة كانت تسرّبه فيبقى
      // يستدعي onProgress حتى بعد انتهاء العملية/الشاشة.
      final progressSub = VideoCompress.compressProgress$.subscribe((progress) {
        _logger.debug('⏳ Compression progress: $progress%');
        onProgress?.call(progress / 100);
      });

      final MediaInfo? mediaInfo;
      try {
        // قص اختياري: قيم سالبة/فارغة = كامل المدة (حارس إدخال بسيط)
        final start = (startTimeMs != null && startTimeMs > 0) ? startTimeMs : null;
        final dur = (durationMs != null && durationMs > 0) ? durationMs : null;
        mediaInfo = await VideoCompress.compressVideo(
          videoFile.path,
          quality: _getCompressionQuality(quality),
          deleteOrigin: false,
          includeAudio: true,
          frameRate: _targetFrameRate,
          startTime: start,
          duration: dur,
        );
      } finally {
        progressSub.unsubscribe();
      }

      if (mediaInfo == null) {
        _logger.error('❌ Compression failed: mediaInfo is null');
        return null;
      }

      final compressedFile = File(mediaInfo.path!);

      // تحقق من الناتج قبل اعتماده: الوجود + حجم فعلي + مدة منطقية.
      // فشل التحقق → null ⇒ المستدعي يتراجع للأصل (لا حذف إلا بعد نجاح).
      final valid = await _validateCompressedOutput(compressedFile);
      if (!valid) {
        _logger.error('❌ Compression output failed validation: ${compressedFile.path}');
        try {
          await compressedFile.delete();
        } catch (_) {}
        return null;
      }
      final compressedSize = await compressedFile.length();

      // تراجع تلقائي: لو لم يتحقق توفير فعلي للحجم (ولم يُطلب قص)،
      // يُستخدم الملف الأصلي ويُلغى مخرج الكاش — فلا ندفع كلفة جودة
      // أدنى بلا فائدة تخزينية. القص وحده يقلص المدة دائماً، فلا يُراجع.
      final trimRequested = (startTimeMs != null && startTimeMs > 0) ||
          (durationMs != null && durationMs > 0);
      if (compressedSize >= originalSize && !trimRequested) {
        _logger.info(
            'ℹ️ Compressed output not smaller (${_formatBytes(compressedSize)} ≥ ${_formatBytes(originalSize)}) — keeping original');
        try {
          await compressedFile.delete();
        } catch (_) {}
        return CompressionResult(
          compressedFile: videoFile,
          originalSizeBytes: originalSize,
          compressedSizeBytes: originalSize,
          duration: mediaInfo.duration?.toString() ?? '00:00',
        );
      }

      _logger.info(
        '✅ Compression completed: ${_formatBytes(compressedSize)} '
        '(${((1 - (compressedSize / originalSize)) * 100).toStringAsFixed(1)}% reduction)',
      );

      return CompressionResult(
        compressedFile: compressedFile,
        originalSizeBytes: originalSize,
        compressedSizeBytes: compressedSize,
        duration: mediaInfo.duration?.toString() ?? '00:00',
      );
    } catch (e) {
      _logger.error('❌ Video compression error', e);
      rethrow;
    }
  }

  VideoQuality _getCompressionQuality(CompressionQuality quality) {
    switch (quality) {
      case CompressionQuality.low:
        return VideoQuality.LowQuality;
      case CompressionQuality.medium:
        return VideoQuality.MediumQuality;
      case CompressionQuality.high:
        return VideoQuality.HighestQuality;
    }
  }

  /// معلومات الوسائط الفعلية (الأبعاد/المدة/الحجم/الاتجاه) — للمُحرر
  /// قبل النشر. تعيد null عند فشل أي خطوة بلا إسقاط للنشر.
  Future<VideoMediaInfo?> getMediaInfo(File videoFile) async {
    try {
      final info = await VideoCompress.getMediaInfo(videoFile.path);
      return VideoMediaInfo(
        width: info.width,
        height: info.height,
        durationMs: info.duration?.round(),
        fileSizeBytes: info.filesize,
        orientation: info.orientation,
      );
    } catch (e) {
      _logger.warning('⚠️ getMediaInfo failed: $e');
      return null;
    }
  }

  /// إطار عند موضع محدد (بالميلي ثانية) لاختيار الغلاف — الجودة 1-100.
  /// يعيد الملف الخام كما تعيده الحزمة (كاش مؤقت)؛ النسخ الدائم مسؤولية
  /// المستدعي (MediaStorageService.importFile).
  Future<File?> extractFrame(File videoFile, {required int positionMs, int quality = 80}) async {
    try {
      final frame = await VideoCompress.getFileThumbnail(
        videoFile.path,
        quality: quality,
        position: positionMs.clamp(0, 1 << 31),
      );
      return await frame.exists() ? frame : null;
    } catch (e) {
      _logger.warning('⚠️ extractFrame failed at $positionMs ms: $e');
      return null;
    }
  }

  /// تحقق سريع من ناتج الضغط: وجود الملف + حجم غير صفري + مدة قابلة
  /// للقراءة وأكبر من الصفر عند نجاح الفحص. الفحص لا يُسقط على
  /// أي فشل في قراءة المعلومات (الوسائط قد تُقرأ بمشغّل آخر لاحقًا).
  Future<bool> _validateCompressedOutput(File outFile) async {
    try {
      if (!await outFile.exists()) return false;
      final size = await outFile.length();
      if (size < 1024) return false;
      final probe = await getMediaInfo(outFile);
      if (probe != null) {
        final d = probe.durationMs;
        if (d != null && d <= 0) return false;
      }
      return true;
    } catch (e) {
      _logger.warning('⚠️ Output validation probe failed (accepting file): $e');
      return true;
    }
  }

  /// صورة مصغرة لإطار من الفيديو (لعرضها قبل التشغيل في البطاقة).
  ///
  /// فشل الاستخراج لا يُسقط النشر: يُعاد null ويعرض المشغّل بديله الحالي.
  /// الواجهة الفعلية في video_compress 3.1.4: `getFileThumbnail` تعيد
  /// `File` مباشرة — أما `getThumbnailUri` فغير موجودة في هذا الإصدار
  /// (تحقق بأول بناء حقيقي؛ انظر docs/publishing/COMPILE_FIX_REPORT.md).
  Future<File?> generateThumbnail(File videoFile) async {
    // استراتيجية الإطار: نتجنب الإطار الصفري (غالبًا أسود/فارغ في
    // تسجيلات التلاوة والمحتوى) — عيّن بعد بداية الفيديو بفترة قصيرة.
    int positionMs = 0;
    try {
      final info = await VideoCompress.getMediaInfo(videoFile.path);
      final durationMs = info.duration?.round() ?? 0;
      if (durationMs > 0) {
        positionMs = (durationMs * 0.15).round().clamp(500, 3000);
      }
    } catch (_) {
      // تعذرت القراءة — نعود للإطار الأول بدل الفشل
      positionMs = 0;
    }
    try {
      final thumb = await VideoCompress.getFileThumbnail(
        videoFile.path,
        quality: 65,
        position: positionMs,
      );
      return await thumb.exists() ? thumb : null;
    } catch (e) {
      _logger.warning('⚠️ Thumbnail generation failed: $e');
      return null;
    }
  }

  Future<void> cancelCompression() async {
    try {
      await VideoCompress.cancelCompression();
      _logger.info('⏹️ Compression cancelled');
    } catch (e) {
      _logger.error('❌ Cancel compression error', e);
    }
  }

  Future<void> deleteAllCache() async {
    try {
      await VideoCompress.deleteAllCache();
      _logger.info('🗑️ Cache cleared');
    } catch (e) {
      _logger.error('❌ Clear cache error', e);
    }
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }
}
