import 'dart:io';
import 'package:video_compress/video_compress.dart';
import 'logger_service.dart';

enum CompressionQuality {
  low,
  medium,
  high,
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
        mediaInfo = await VideoCompress.compressVideo(
          videoFile.path,
          quality: _getCompressionQuality(quality),
          deleteOrigin: false,
          includeAudio: true,
          frameRate: _targetFrameRate,
        );
      } finally {
        progressSub.unsubscribe();
      }

      if (mediaInfo == null) {
        _logger.error('❌ Compression failed: mediaInfo is null');
        return null;
      }

      final compressedFile = File(mediaInfo.path!);
      final compressedSize = await compressedFile.length();

      // تراجع تلقائي: لو لم يتحقق توفير فعلي للحجم، يُستخدم الملف الأصلي
      // ويُلغى مخرج الكاش — فلا ندفع كلفة جودة أدنى بلا فائدة تخزينية.
      if (compressedSize >= originalSize) {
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

  /// صورة مصغرة لإطار من الفيديو (لعرضها قبل التشغيل في البطاقة).
  ///
  /// فشل الاستخراج لا يُسقط النشر: يُعاد null ويعرض المشغّل بديله الحالي.
  /// الواجهة الفعلية في video_compress 3.1.4: `getFileThumbnail` تعيد
  /// `File` مباشرة — أما `getThumbnailUri` فغير موجودة في هذا الإصدار
  /// (تحقق بأول بناء حقيقي؛ انظر docs/publishing/COMPILE_FIX_REPORT.md).
  Future<File?> generateThumbnail(File videoFile) async {
    try {
      final thumb = await VideoCompress.getFileThumbnail(
        videoFile.path,
        quality: 50,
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
