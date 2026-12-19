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

      VideoCompress.compressProgress$.subscribe((progress) {
        _logger.debug('⏳ Compression progress: $progress%');
        onProgress?.call(progress / 100);
      });

      final MediaInfo? mediaInfo = await VideoCompress.compressVideo(
        videoFile.path,
        quality: _getCompressionQuality(quality),
        deleteOrigin: false,
        includeAudio: true,
        frameRate: 30,
      );

      if (mediaInfo == null) {
        _logger.error('❌ Compression failed: mediaInfo is null');
        return null;
      }

      final compressedFile = File(mediaInfo.path!);
      final compressedSize = await compressedFile.length();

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
