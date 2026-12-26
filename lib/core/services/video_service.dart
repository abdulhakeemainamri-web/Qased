import 'dart:io';

import 'package:path/path.dart' as path_util;

import 'package:dio/dio.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/media_limits.dart';
import 'package:qased/core/services/storage_upload_service.dart';

/// خدمة رفع الفيديو — Supabase Storage (بدون Firebase).
///
/// التحقق (الصيغة/الحجم) محلي بلا شبكة، والرفع عبر [StorageUploadService]
/// (البوابة: قبل تفعيل Supabase يُرمى استثناء صريح).
class VideoService {
  static final VideoService _instance = VideoService._internal();

  factory VideoService() {
    return _instance;
  }

  VideoService._internal();

  static const int maxVideoSizeBytes = MediaLimits.videoMaxBytes;
  static const List<String> allowedVideoFormats = MediaLimits.videoFormats;

  /// التحقق الشامل (امتداد + حجم + توقيع محتوى MP4/MOV) — بلا شبكة.
  Future<Map<String, dynamic>> validateVideo(File videoFile) async {
    final result = await MediaLimits.validateVideo(videoFile);
    if (result.isValid) {
      AppLogger.info('✅ Video validation passed: ${result.sizeBytes} bytes');
    } else {
      AppLogger.info('❌ Video validation failed: ${result.errors}');
    }
    return result.toLegacyMap();
  }

  /// رفع فيديو مع مراقبة التقدم
  Future<String> uploadVideo(
    File videoFile,
    String poemId, {
    required Function(double) onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final validation = await validateVideo(videoFile);
      if (validation['isValid'] != true) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final ext = MediaLimits.extensionOf(videoFile.path);
      final url = await StorageUploadService().upload(
        file: videoFile,
        folder: 'videos/$poemId',
        stableName: '${poemId}_video.${ext.isEmpty ? 'mp4' : ext}',
        onProgress: (p) => onProgress(p),
        cancelToken: cancelToken,
      );

      AppLogger.info('✅ Video uploaded successfully: $url');
      return url;
    } catch (e) {
      AppLogger.info('❌ Video upload error: $e');
      rethrow;
    }
  }
}
