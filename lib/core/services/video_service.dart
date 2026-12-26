import 'dart:io';

import 'package:path/path.dart' as path_util;

import 'package:qased/core/services/app_logger.dart';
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

  static const int maxVideoSizeBytes = 500 * 1024 * 1024;
  static const List<String> allowedVideoFormats = ['mp4', 'mov', 'avi', 'mkv'];

  /// التحقق من صيغة وحجم الفيديو (محلي — بلا شبكة)
  Future<Map<String, dynamic>> validateVideo(File videoFile) async {
    try {
      final fileSizeBytes = await videoFile.length();
      final fileName = path_util.basename(videoFile.path);
      final extension =
          path_util.extension(fileName).replaceFirst('.', '').toLowerCase();

      final validations = {
        'isValid': true,
        'errors': <String>[],
        'size': fileSizeBytes,
        'sizeInMB': (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2),
        'extension': extension,
      };

      if (!allowedVideoFormats.contains(extension)) {
        validations['errors'] = [
          'صيغة الفيديو غير مدعومة. الصيغ المدعومة: ${allowedVideoFormats.join(', ')}'
        ];
        validations['isValid'] = false;
      }

      if (fileSizeBytes > maxVideoSizeBytes) {
        validations['errors'] = ['حجم الفيديو كبير جداً. الحد الأقصى: 500 MB'];
        validations['isValid'] = false;
      }

      if (fileSizeBytes < 1024 * 100) {
        validations['errors'] = ['حجم الفيديو صغير جداً'];
        validations['isValid'] = false;
      }

      if (validations['isValid'] == true) {
        AppLogger.info(
            '✅ Video validation passed: ${validations['sizeInMB']} MB');
      } else {
        AppLogger.info('❌ Video validation failed: ${validations['errors']}');
      }

      return validations;
    } catch (e) {
      AppLogger.info('❌ Video validation error: $e');
      return {
        'isValid': false,
        'errors': ['خطأ في التحقق من الفيديو: $e'],
      };
    }
  }

  /// رفع فيديو مع مراقبة التقدم
  Future<String> uploadVideo(
    File videoFile,
    String poemId, {
    required Function(double) onProgress,
  }) async {
    try {
      final validation = await validateVideo(videoFile);
      if (validation['isValid'] != true) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final url = await StorageUploadService().upload(
        file: videoFile,
        folder: 'videos/$poemId',
        contentType: 'video/mp4',
        onProgress: (p) => onProgress(p),
      );

      AppLogger.info('✅ Video uploaded successfully: $url');
      return url;
    } catch (e) {
      AppLogger.info('❌ Video upload error: $e');
      rethrow;
    }
  }
}
