import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_logger.dart';
import 'supabase_service.dart';

/// رفع الملفات إلى Supabase Storage — نفس بوابة SupabaseService:
/// قبل التفعيل يرمي [SupabaseNotConfiguredException] (لا رفع وهمي).
///
/// - الدلو: `poems-media` (خاص — راجع SUPABASE_SETUP_GUIDE.md قسم 5).
/// - سياسة الدلو: المجلد الأول يجب أن يكون معرّف المستخدم → المسار دائمًا
///   `{uid}/...` ويُشتق من جلسة Supabase الحالية.
/// - الروابط المُعادَة: موقّعة سارية 10 سنوات — تعمل في المشغّلات
///   (video_player / audioplayers) بلا رأس توثيق.
class StorageUploadService {
  StorageUploadService._();

  static final StorageUploadService instance = StorageUploadService._();

  factory StorageUploadService() => instance;

  static const String bucket = 'poems-media';

  /// صلاحية الرابط الموقّع (10 سنوات — محتوى القصائد لا ينتهي)
  static const int signedUrlTtlSeconds = 3650 * 24 * 60 * 60;

  SupabaseClient get _c => SupabaseService().client;

  /// المستخدم السحابي الحالي — الرفع يتطلب جلسة (سياسة الدلو: مجلد uid)
  String get _uid {
    final uid = _c.auth.currentUser?.id;
    if (uid == null || uid.isEmpty) {
      throw StateError(
          'الرفع السحابي يتطلب تسجيل دخول سحابي (Supabase Auth) — '
          'حسابات محلية local_only لا تُرفع أبدًا');
    }
    return uid;
  }

  /// رفع ملف إلى `{uid}/{folder}/{stamp}_{اسم}` → رابط موقّع.
  /// [onProgress] يُستدعى بـ 0 عند البدء و1 عند الإتمام (التقدم الدقيق
  /// غير متاح في supabase storage — بلا ادعاءات زائفة).
  Future<String> upload({
    required File file,
    required String folder,
    String? contentType,
    void Function(double progress)? onProgress,
  }) async {
    final uid = _uid;
    final rawName = file.path.split('/').last;
    final objectPath =
        '$uid/$folder/${DateTime.now().millisecondsSinceEpoch}_$rawName';

    onProgress?.call(0);
    await _c.storage.from(bucket).upload(
          objectPath,
          file,
          fileOptions: FileOptions(
            contentType: contentType ?? 'application/octet-stream',
            upsert: true,
          ),
        );

    final signedUrl = await _c.storage
        .from(bucket)
        .createSignedUrl(objectPath, signedUrlTtlSeconds);

    onProgress?.call(1);
    AppLogger.info('✅ Uploaded to Supabase Storage: $objectPath');
    return signedUrl;
  }

  /// صورة الملف الشخصي — نفس مسؤولية uploadProfilePhoto القديمة
  Future<String> uploadProfilePhoto(File imageFile, String userId) =>
      upload(file: imageFile, folder: 'profile', contentType: 'image/jpeg');
}
