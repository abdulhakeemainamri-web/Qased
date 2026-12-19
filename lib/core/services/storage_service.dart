import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import 'firebase_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// خدمة Firebase Storage - تخزين الصور والملفات الصوتية
class StorageService {
  static final StorageService _instance = StorageService._internal();

  factory StorageService() {
    return _instance;
  }

  StorageService._internal();

  final FirebaseStorage _storage = FirebaseService().storage;

  // ==================== الصور ====================

  /// رفع صورة الملف الشخصي مع معالجة الأخطاء
  Future<String> uploadProfileImage(File imageFile, String userId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final paths = [
        'users/$userId/profile/$fileName',
        'profile_photos/$userId/$fileName',
      ];

      String? downloadUrl;
      Exception? lastError;

      for (final path in paths) {
        try {
          AppLogger.info('📤 Uploading profile image to: $path');
          final ref = _storage.ref(path);

          await ref
              .putFile(
                imageFile,
                SettableMetadata(
                  contentType: 'image/jpeg',
                  customMetadata: {'uploadedAt': DateTime.now().toString()},
                ),
              )
              .timeout(const Duration(seconds: 30));

          downloadUrl = await ref.getDownloadURL();
          AppLogger.info('✅ Profile image uploaded: $downloadUrl');
          return downloadUrl;
        } catch (e) {
          lastError = e as Exception;
          AppLogger.info('⚠️ Upload failed for path $path: $e');
          if (path != paths.last) continue;
        }
      }

      if (downloadUrl != null) return downloadUrl;

      final errorMsg = lastError?.toString() ?? 'Upload failed';
      if (errorMsg.contains('404') || errorMsg.contains('not found')) {
        AppLogger.info('❌ Storage path issue: Check bucket configuration');
      } else if (errorMsg.contains('PERMISSION')) {
        AppLogger.info('❌ Permission denied: Check Storage rules');
      }
      throw Exception('Failed to upload profile image: $errorMsg');
    } catch (e) {
      AppLogger.info('❌ Upload profile image error: $e');
      rethrow;
    }
  }

  /// رفع صورة القصيدة (الصورة المرفقة بالقصيدة)
  Future<String> uploadPoemImage(File imageFile, String poemId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref('poems/$poemId/images/$fileName');

      await ref.putFile(imageFile);
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info('✅ Poem image uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Upload poem image error: $e');
      rethrow;
    }
  }

  /// رفع صورة مع مراقبة التقدم
  Future<String> uploadImageWithProgress(
    File imageFile,
    String uploadPath, {
    required Function(double) onProgress,
  }) async {
    try {
      final fileName = path.basename(imageFile.path);
      final ref = _storage.ref('$uploadPath/$fileName');

      final uploadTask = ref.putFile(imageFile);

      // مراقبة التقدم
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info('✅ Image uploaded with progress: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Upload image with progress error: $e');
      rethrow;
    }
  }

  // ==================== الملفات الصوتية ====================

  /// رفع ملف صوتي للقصيدة
  Future<String> uploadPoemAudio(File audioFile, String poemId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp3';
      final ref = _storage.ref('poems/$poemId/audio/$fileName');

      await ref.putFile(audioFile);
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info('✅ Poem audio uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Upload poem audio error: $e');
      rethrow;
    }
  }

  /// رفع موسيقى خلفية
  Future<String> uploadBackgroundMusic(File musicFile, String poemId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp3';
      final ref = _storage.ref('poems/$poemId/music/$fileName');

      await ref.putFile(musicFile);
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info('✅ Background music uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Upload background music error: $e');
      rethrow;
    }
  }

  /// رفع ملف صوتي مع مراقبة التقدم
  Future<String> uploadAudioWithProgress(
    File audioFile,
    String uploadPath, {
    required Function(double) onProgress,
  }) async {
    try {
      final fileName = path.basename(audioFile.path);
      final ref = _storage.ref('$uploadPath/$fileName');

      final uploadTask = ref.putFile(audioFile);

      // مراقبة التقدم
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info('✅ Audio uploaded with progress: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Upload audio with progress error: $e');
      rethrow;
    }
  }

  // ==================== الفيديوهات ====================

  /// رفع فيديو للقصيدة
  Future<String> uploadPoemVideo(File videoFile, String poemId) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.mp4';
      final ref = _storage.ref('poems/$poemId/videos/$fileName');

      await ref.putFile(videoFile);
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info('✅ Poem video uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Upload poem video error: $e');
      rethrow;
    }
  }

  /// رفع فيديو مع مراقبة التقدم
  Future<String> uploadVideoWithProgress(
    File videoFile,
    String uploadPath, {
    required Function(double) onProgress,
  }) async {
    try {
      final fileName = path.basename(videoFile.path);
      final ref = _storage.ref('$uploadPath/$fileName');

      final uploadTask = ref.putFile(videoFile);

      // مراقبة التقدم
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        onProgress(progress);
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      AppLogger.info('✅ Video uploaded with progress: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Upload video with progress error: $e');
      rethrow;
    }
  }

  /// تحميل فيديو
  Future<File> downloadVideo(String videoUrl, String localPath) async {
    try {
      final file = File(localPath);
      final ref = _storage.refFromURL(videoUrl);
      await ref.writeToFile(file);

      AppLogger.info('✅ Video downloaded: $localPath');
      return file;
    } catch (e) {
      AppLogger.info('❌ Download video error: $e');
      rethrow;
    }
  }

  // ==================== الحذف ====================

  /// حذف صورة
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      AppLogger.info('✅ Image deleted');
    } catch (e) {
      AppLogger.info('❌ Delete image error: $e');
      rethrow;
    }
  }

  /// حذف ملف صوتي
  Future<void> deleteAudio(String audioUrl) async {
    try {
      final ref = _storage.refFromURL(audioUrl);
      await ref.delete();
      AppLogger.info('✅ Audio deleted');
    } catch (e) {
      AppLogger.info('❌ Delete audio error: $e');
      rethrow;
    }
  }

  /// حذف فيديو
  Future<void> deleteVideo(String videoUrl) async {
    try {
      final ref = _storage.refFromURL(videoUrl);
      await ref.delete();
      AppLogger.info('✅ Video deleted');
    } catch (e) {
      AppLogger.info('❌ Delete video error: $e');
      rethrow;
    }
  }

  /// حذف جميع ملفات المجلد
  Future<void> deleteFolder(String folderPath) async {
    try {
      final ref = _storage.ref(folderPath);
      final files = await ref.listAll();

      for (var file in files.items) {
        await file.delete();
      }

      AppLogger.info('✅ Folder deleted: $folderPath');
    } catch (e) {
      AppLogger.info('❌ Delete folder error: $e');
      rethrow;
    }
  }

  // ==================== التحميل ====================

  /// تحميل ملف صوتي
  Future<File> downloadAudio(String audioUrl, String localPath) async {
    try {
      final file = File(localPath);
      final ref = _storage.refFromURL(audioUrl);
      await ref.writeToFile(file);

      AppLogger.info('✅ Audio downloaded: $localPath');
      return file;
    } catch (e) {
      AppLogger.info('❌ Download audio error: $e');
      rethrow;
    }
  }

  /// تحميل صورة
  Future<File> downloadImage(String imageUrl, String localPath) async {
    try {
      final file = File(localPath);
      final ref = _storage.refFromURL(imageUrl);
      await ref.writeToFile(file);

      AppLogger.info('✅ Image downloaded: $localPath');
      return file;
    } catch (e) {
      AppLogger.info('❌ Download image error: $e');
      rethrow;
    }
  }

  // ==================== المعلومات ====================

  /// الحصول على معلومات الملف
  Future<FullMetadata?> getFileMetadata(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      final metadata = await ref.getMetadata();
      return metadata;
    } catch (e) {
      AppLogger.info('❌ Get metadata error: $e');
      return null;
    }
  }

  /// الحصول على حجم الملف (بالـ MB)
  Future<double> getFileSizeMB(String fileUrl) async {
    try {
      final metadata = await getFileMetadata(fileUrl);
      if (metadata != null) {
        return (metadata.size ?? 0) / (1024 * 1024);
      }
    } catch (e) {
      AppLogger.info('❌ Get file size error: $e');
    }
    return 0;
  }
}
