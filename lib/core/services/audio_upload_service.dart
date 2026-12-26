import 'dart:io';

import 'package:path/path.dart' as path_util;

import 'package:dio/dio.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/media_limits.dart';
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

  static const int maxAudioSizeBytes = MediaLimits.audioMaxBytes;
  static const List<String> allowedAudioFormats = MediaLimits.audioFormats;

  /// التحقق (امتداد + حجم + مدة عند توفرها) — بلا شبكة.
  Future<Map<String, dynamic>> validateAudio(File audioFile) async {
    final result = await MediaLimits.validateAudio(audioFile);
    if (result.isValid) {
      AppLogger.info('✅ Audio validation passed: ${result.sizeBytes} bytes');
    } else {
      AppLogger.info('❌ Audio validation failed: ${result.errors}');
    }
    return result.toLegacyMap();
  }

  /// رفع ملف صوتي مع مراقبة التقدم
  Future<String> uploadAudio(
    File audioFile,
    String poemId, {
    required Function(double) onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final validation = await validateAudio(audioFile);
      if (validation['isValid'] != true) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final ext = MediaLimits.extensionOf(audioFile.path);
      final url = await StorageUploadService().upload(
        file: audioFile,
        folder: 'audios/$poemId',
        stableName: '${poemId}_audio.${ext.isEmpty ? 'm4a' : ext}',
        onProgress: (p) => onProgress(p),
        cancelToken: cancelToken,
      );

      AppLogger.info('✅ Audio uploaded successfully: $url');
      return url;
    } catch (e) {
      AppLogger.info('❌ Audio upload error: $e');
      rethrow;
    }
  }
}
