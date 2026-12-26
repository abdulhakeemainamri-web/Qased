import 'dart:io';

import 'package:path/path.dart' as path_util;

import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/storage_upload_service.dart';

/// خدمة رفع الملفات الصوتية — Supabase Storage (بدون Firebase).
///
/// التحقق (الصيغة/الحجم) محلي بلا شبكة، والرفع عبر [StorageUploadService]
/// (البوابة: قبل تفعيل Supabase يُرمى استثناء صريح — والمقصود يظهر
/// للمستخدم بنفس رسالته).
class AudioUploadService {
  static final AudioUploadService _instance = AudioUploadService._internal();

  factory AudioUploadService() {
    return _instance;
  }

  AudioUploadService._internal();

  static const int maxAudioSizeBytes = 100 * 1024 * 1024;
  static const List<String> allowedAudioFormats = ['m4a', 'mp3', 'wav', 'aac'];

  /// التحقق من صيغة وحجم الملف الصوتي (محلي — بلا شبكة)
  Future<Map<String, dynamic>> validateAudio(File audioFile) async {
    try {
      final fileSizeBytes = await audioFile.length();
      final fileName = path_util.basename(audioFile.path);
      final extension =
          path_util.extension(fileName).replaceFirst('.', '').toLowerCase();

      final validations = {
        'isValid': true,
        'errors': <String>[],
        'size': fileSizeBytes,
        'sizeInMB': (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2),
        'extension': extension,
      };

      if (!allowedAudioFormats.contains(extension)) {
        validations['errors'] = [
          'صيغة الصوت غير مدعومة. الصيغ المدعومة: ${allowedAudioFormats.join(', ')}'
        ];
        validations['isValid'] = false;
      }

      if (fileSizeBytes > maxAudioSizeBytes) {
        validations['errors'] = ['حجم الملف الصوتي كبير جداً. الحد الأقصى: 100 MB'];
        validations['isValid'] = false;
      }

      if (fileSizeBytes < 1024 * 50) {
        validations['errors'] = ['حجم الملف الصوتي صغير جداً'];
        validations['isValid'] = false;
      }

      if (validations['isValid'] == true) {
        AppLogger.info(
            '✅ Audio validation passed: ${validations['sizeInMB']} MB');
      } else {
        AppLogger.info('❌ Audio validation failed: ${validations['errors']}');
      }

      return validations;
    } catch (e) {
      AppLogger.info('❌ Audio validation error: $e');
      return {
        'isValid': false,
        'errors': ['خطأ في التحقق من الملف الصوتي: $e'],
      };
    }
  }

  /// رفع ملف صوتي مع مراقبة التقدم
  Future<String> uploadAudio(
    File audioFile,
    String poemId, {
    required Function(double) onProgress,
  }) async {
    try {
      final validation = await validateAudio(audioFile);
      if (validation['isValid'] != true) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final url = await StorageUploadService().upload(
        file: audioFile,
        folder: 'audios/$poemId',
        contentType: 'audio/mp4',
        onProgress: (p) => onProgress(p),
      );

      AppLogger.info('✅ Audio uploaded successfully: $url');
      return url;
    } catch (e) {
      AppLogger.info('❌ Audio upload error: $e');
      rethrow;
    }
  }
}
