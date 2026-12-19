import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path_util;
import 'package:qased/core/services/app_logger.dart';

class AudioUploadService {
  static final AudioUploadService _instance = AudioUploadService._internal();

  factory AudioUploadService() {
    return _instance;
  }

  AudioUploadService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const int maxAudioSizeBytes = 100 * 1024 * 1024;
  static const List<String> allowedAudioFormats = ['m4a', 'mp3', 'wav', 'aac'];

  Future<Map<String, dynamic>> validateAudio(File audioFile) async {
    try {
      final fileSizeBytes = await audioFile.length();
      final fileName = path_util.basename(audioFile.path);
      final extension = path_util.extension(fileName).replaceFirst('.', '').toLowerCase();

      final validations = {
        'isValid': true,
        'errors': <String>[],
        'size': fileSizeBytes,
        'sizeInMB': (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2),
        'extension': extension,
      };

      if (!allowedAudioFormats.contains(extension)) {
        validations['errors'] = ['صيغة الصوت غير مدعومة. الصيغ المدعومة: ${allowedAudioFormats.join(', ')}'];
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
        AppLogger.info('✅ Audio validation passed: ${validations['sizeInMB']} MB');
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

  Future<String> uploadAudio(
    File audioFile,
    String poemId, {
    required Function(double) onProgress,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('يجب تسجيل الدخول لتحميل الملف الصوتي');
      }

      final validation = await validateAudio(audioFile);
      if (!validation['isValid']) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}_audio.m4a';
      final userId = user.uid;
      final paths = [
        'audios/$poemId/$fileName',
        'user_audios/$userId/$poemId/$fileName',
        'poems/$poemId/audios/$fileName',
      ];

      String? downloadUrl;
      FirebaseException? lastError;

      for (final uploadPath in paths) {
        try {
          AppLogger.info('📤 Uploading audio to: $uploadPath');
          final ref = _storage.ref(uploadPath);

          final uploadTask = ref.putFile(
            audioFile,
            SettableMetadata(
              contentType: 'audio/mp4',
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
          AppLogger.info('✅ Audio uploaded successfully: $downloadUrl');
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
      throw Exception('Failed to upload audio: $errorMsg');
    } catch (e) {
      AppLogger.info('❌ Audio upload error: $e');
      rethrow;
    }
  }

  Future<String> uploadAudioSimple(File audioFile, String poemId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('يجب تسجيل الدخول لتحميل الملف الصوتي');
      }

      final validation = await validateAudio(audioFile);
      if (!validation['isValid']) {
        final errors = (validation['errors'] as List<String>).join('\n');
        throw Exception(errors);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}_audio.m4a';
      final ref = _storage.ref('audios/$poemId/$fileName');

      await ref
          .putFile(
            audioFile,
            SettableMetadata(
              contentType: 'audio/mp4',
              customMetadata: {
                'uploadedAt': DateTime.now().toString(),
              },
            ),
          )
          .timeout(const Duration(seconds: 120));

      final downloadUrl = await ref.getDownloadURL();
      AppLogger.info('✅ Audio uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      AppLogger.info('❌ Audio upload error: $e');
      rethrow;
    }
  }

  Future<void> deleteAudio(String audioUrl) async {
    try {
      if (audioUrl.isEmpty) return;

      final ref = _storage.refFromURL(audioUrl);
      await ref.delete();
      AppLogger.info('✅ Audio deleted');
    } catch (e) {
      AppLogger.info('⚠️ Delete audio error: $e');
    }
  }

  Future<Map<String, dynamic>> getAudioMetadata(String audioUrl) async {
    try {
      final ref = _storage.refFromURL(audioUrl);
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

  Future<bool> validateAudioUrl(String audioUrl) async {
    try {
      if (audioUrl.isEmpty) return false;

      final ref = _storage.refFromURL(audioUrl);
      await ref.getMetadata().timeout(const Duration(seconds: 5));
      return true;
    } catch (e) {
      AppLogger.info('⚠️ Audio URL validation failed: $e');
      return false;
    }
  }

  Future<String> getAudioSize(String audioUrl) async {
    try {
      final metadata = await getAudioMetadata(audioUrl);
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
