import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path_util;
import 'package:qased/core/services/app_logger.dart';

/// خدمة الفيديو - إدارة رفع واسترجاع الفيديوهات
class VideoService {
  static final VideoService _instance = VideoService._internal();

  factory VideoService() {
    return _instance;
  }

  VideoService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const int maxVideoSizeBytes = 500 * 1024 * 1024;
  static const List<String> allowedVideoFormats = ['mp4', 'mov', 'avi', 'mkv'];

  /// التحقق من صيغة وحجم الفيديو
  Future<Map<String, dynamic>> validateVideo(File videoFile) async {
    try {
      final fileSizeBytes = await videoFile.length();
      final fileName = path_util.basename(videoFile.path);
      final extension = path_util.extension(fileName).replaceFirst('.', '').toLowerCase();

      final validations = {
        'isValid': true,
        'errors': <String>[],
        'size': fileSizeBytes,
        'sizeInMB': (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2),
        'extension': extension,
      };

      if (!allowedVideoFormats.contains(extension)) {
        validations['errors'] = ['صيغة الفيديو غير مدعومة. الصيغ المدعومة: ${allowedVideoFormats.join(', ')}'];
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
        AppLogger.info('✅ Video validation passed: ${validations['sizeInMB']} MB');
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
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('يجب تسجيل الدخول لتحميل الفيديو');
      }

      final validation = await validateVideo(videoFile);
      if (!validation['isValid']) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}_video.mp4';
      final userId = user.uid;
      final paths = [
        'videos/$poemId/$fileName',
        'user_videos/$userId/$poemId/$fileName',
        'poems/$poemId/videos/$fileName',
      ];

      String? downloadUrl;
      FirebaseException? lastError;

      for (final uploadPath in paths) {
        try {
          AppLogger.info('📤 Uploading video to: $uploadPath');
          final ref = _storage.ref(uploadPath);

          final uploadTask = ref.putFile(
            videoFile,
            SettableMetadata(
              contentType: 'video/mp4',
              customMetadata: {
                'uploadedAt': DateTime.now().toString(),
                'originalSize': validation['size'].toString(),
              },
            ),
          );

          uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
            final progress = snapshot.bytesTransferred / snapshot.totalBytes;
            onProgress(progress);
          });

          await uploadTask;
          downloadUrl = await ref.getDownloadURL();
          AppLogger.info('✅ Video uploaded successfully: $downloadUrl');
          return downloadUrl;
        } on FirebaseException catch (e) {
          lastError = e;
          AppLogger.info('⚠️ Upload failed for path $uploadPath: ${e.message}');
          if (uploadPath != paths.last) continue;
        } catch (e) {
          AppLogger.info('⚠️ Upload failed for path $uploadPath: $e');
          if (uploadPath != paths.last) continue;
        }
      }

      final errorMsg = lastError?.message ?? 'Upload failed for all paths';
      if (errorMsg.contains('404') || errorMsg.contains('not found')) {
        AppLogger.info('❌ Storage bucket issue: Check bucket configuration and rules');
      } else if (errorMsg.contains('PERMISSION_DENIED')) {
        AppLogger.info('❌ Permission denied: Check Firebase Storage rules and authentication');
      }
      AppLogger.info('ℹ️ Debug - Attempted paths: $paths');
      throw Exception('Failed to upload video: $errorMsg');
    } catch (e) {
      AppLogger.info('❌ Video upload error: $e');
      rethrow;
    }
  }

  /// رفع فيديو بدون مراقبة التقدم
  Future<String> uploadVideoSimple(File videoFile, String poemId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('يجب تسجيل الدخول لتحميل الفيديو');
      }

      final validation = await validateVideo(videoFile);
      if (!validation['isValid']) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}_video.mp4';
      final ref = _storage.ref('videos/$poemId/$fileName');

      await ref
          .putFile(
            videoFile,
            SettableMetadata(
              contentType: 'video/mp4',
              customMetadata: {
                'uploadedAt': DateTime.now().toString(),
              },
            ),
          )
          .timeout(const Duration(seconds: 120));

      final downloadUrl = await ref.getDownloadURL();
      AppLogger.info('✅ Video uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Video upload error: $e');
      rethrow;
    }
  }

  /// حذف فيديو من التخزين
  Future<void> deleteVideo(String videoUrl) async {
    try {
      if (videoUrl.isEmpty) return;

      final ref = _storage.refFromURL(videoUrl);
      await ref.delete();
      AppLogger.info('✅ Video deleted');
    } catch (e) {
      AppLogger.info('⚠️ Delete video error: $e');
    }
  }

  /// الحصول على معلومات الفيديو المرفوع
  Future<Map<String, dynamic>> getVideoMetadata(String videoUrl) async {
    try {
      final ref = _storage.refFromURL(videoUrl);
      final metadata = await ref.getMetadata();

      return {
        'size': metadata.size,
        'contentType': metadata.contentType,
        'timeCreated': metadata.timeCreated,
        'updated': metadata.updated,
        'customMetadata': metadata.customMetadata,
      };
    } catch (e) {
      AppLogger.info('⚠️ Get metadata error: $e');
      return {};
    }
  }

  /// الحصول على URL مؤقتة للفيديو (مفيدة للملفات الخاصة)
  Future<String> getTemporaryUrl(String videoUrl,
      {Duration expiresIn = const Duration(hours: 1)}) async {
    try {
      final ref = _storage.refFromURL(videoUrl);
      final temporaryUrl = await ref.getDownloadURL();
      return temporaryUrl;
    } catch (e) {
      AppLogger.info('⚠️ Get temporary URL error: $e');
      return videoUrl;
    }
  }

  /// التحقق من صحة رابط الفيديو
  Future<bool> validateVideoUrl(String videoUrl) async {
    try {
      if (videoUrl.isEmpty) return false;

      final ref = _storage.refFromURL(videoUrl);
      await ref.getMetadata().timeout(const Duration(seconds: 5));
      return true;
    } catch (e) {
      AppLogger.info('⚠️ Video URL validation failed: $e');
      return false;
    }
  }

  /// الحصول على معلومات حجم الفيديو
  Future<String> getVideoSize(String videoUrl) async {
    try {
      final metadata = await getVideoMetadata(videoUrl);
      if (metadata.isEmpty) return 'غير معروف';

      final sizeBytes = metadata['size'] as int;
      if (sizeBytes < 1024 * 1024) {
        return '${(sizeBytes / 1024).toStringAsFixed(2)} KB';
      } else {
        return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
      }
    } catch (e) {
      return 'غير معروف';
    }
  }
}
