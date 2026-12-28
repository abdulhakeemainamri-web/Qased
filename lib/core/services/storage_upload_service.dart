import 'dart:io';

import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import 'app_logger.dart';
import 'media_limits.dart';
import 'supabase_service.dart';

/// يُرمى عند إلغاء رفع جارٍ (زر الإلغاء في واجهة النشر) — تمييزه عن الفشل.
class StorageUploadCancelledException implements Exception {
  const StorageUploadCancelledException();
  @override
  String toString() => 'تم إلغاء الرفع';
}

/// رفع الملفات إلى Supabase Storage — نفس بوابة SupabaseService:
/// قبل التفعيل يرمي [SupabaseNotConfiguredException] (لا رفع وهمي).
///
/// v2 (منظومة النشر):
/// - **تقدم حقيقي**: الرفع عبر Storage REST بـ Dio مع `onSendProgress`
///   (النسخة السابقة كانت ترسل 0 ثم 1 فقط — تقدمٌ مدَّعى).
/// - **مسارات ثابتة قابلة لإعادة المحاولة**: اسم الكائن مشتق من
///   (المجلد، الاسم المُطهَّر) بلا طابع زمني، مع `x-upsert: true` —
///   إعادة محاولة نفس الملف تستبدل الكائن نفسه ولا تخلق نسخاً مكررة.
/// - **إلغاء**: [CancelToken] يمرَّر من الواجهة ويحوَّل إلى
///   [StorageUploadCancelledException].
/// - الدلو: `poems-media` (خاص) — المسار دائمًا `{uid}/...` من الجلسة.
/// - الروابط المُعادَة: موقّعة سارية 10 سنوات (مفاضلة موثقة في تقرير
///   الأمان: روابط قصيرة العمر تكسر صفوف الوسائط المحفوظة).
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

  // ── دوال مسارات نقية (قابلة للاختبار الوحدوي) ──────────────────────

  /// تطهير اسم ملف لمسار تخزين آمن: ASCII و`.` و`-` و`_` فقط، بلا مسافات
  /// ولا أحرف عربية/رموز قد تكسر الرابط الموقّع أو سياسات الدلو.
  static String sanitizeObjectName(String rawName) {
    var name = rawName.split('/').last.split('\\').last.trim();
    name = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    name = name.replaceAll(RegExp(r'_+'), '_');
    name = name.replaceAll(RegExp(r'^\.+'), '');
    if (name.isEmpty || name == '.') return 'file';
    // حد الطول مع حفظ الامتداد
    const maxLen = 80;
    if (name.length > maxLen) {
      final dot = name.lastIndexOf('.');
      if (dot > 0) {
        final ext = name.substring(dot);
        name = '${name.substring(0, maxLen - ext.length)}$ext';
      } else {
        name = name.substring(0, maxLen);
      }
    }
    return name;
  }

  /// مسار كائن ثابت: `{uid}/{folder}/{sanitizedName}` — بلا طابع زمني،
  /// فإعادة المحاولة تستبدل الكائن نفسه (idempotent).
  static String stableObjectPath({
    required String uid,
    required String folder,
    required String fileName,
  }) {
    final cleanFolder = folder
        .split('/')
        .where((s) => s.trim().isNotEmpty)
        .map(sanitizeObjectName)
        .join('/');
    return '$uid/$cleanFolder/${sanitizeObjectName(fileName)}';
  }

  /// استخراج مسار الكائن من رابط موقّع محفوظ في صفوفنا (لحذف آمن لاحق).
  static String? objectPathFromSignedUrl(String url) {
    final marker = '/$bucket/';
    final idx = url.indexOf(marker);
    if (idx < 0) return null;
    var path = url.substring(idx + marker.length);
    final q = path.indexOf('?');
    if (q >= 0) path = path.substring(0, q);
    if (path.isEmpty) return null;
    try {
      return Uri.decodeComponent(path);
    } catch (_) {
      return path;
    }
  }

  /// رفع ملف إلى `{uid}/{folder}/{stableName}` → رابط موقّع.
  ///
  /// [onProgress] بقيم حقيقية 0..1 من بايتات الشبكة المرسلة.
  /// [stableName] اسم ثابت (مثال: `<poemId>.mp4`) يجعل إعادة المحاولة
  /// تستبدل الكائن نفسه؛ الافتراضي اسم الملف المحلي المُطهَّر.
  Future<String> upload({
    required File file,
    required String folder,
    String? contentType,
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
    String? stableName,
  }) async {
    final uid = _uid;
    final session = _c.auth.currentSession;
    final accessToken = session?.accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      throw StateError(
          'الرفع السحابي يتطلب تسجيل دخول سحابي (Supabase Auth) — '
          'حسابات محلية local_only لا تُرفع أبدًا');
    }

    final fileName = stableName ?? file.path.split('/').last;
    final objectPath = stableObjectPath(
      uid: uid,
      folder: folder,
      fileName: fileName,
    );
    final mime = contentType ?? MediaLimits.mimeForPath(file.path);
    final totalBytes = await file.length();

    onProgress?.call(0);
    final dio = Dio(
      BaseOptions(
        baseUrl: SupabaseConfig.supabaseUrl,
        connectTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(minutes: 30),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    try {
      await dio.post<void>(
        '/storage/v1/object/$bucket/$objectPath',
        data: file.openRead(),
        cancelToken: cancelToken,
        options: Options(
          headers: {
            'apikey': SupabaseConfig.supabaseAnonKey,
            'Authorization': 'Bearer $accessToken',
            'Content-Type': mime,
            'Content-Length': totalBytes.toString(),
            'x-upsert': 'true',
          },
          contentType: mime,
        ),
        onSendProgress: (sent, total) {
          if (total > 0 && onProgress != null) {
            onProgress((sent / total).clamp(0.0, 1.0));
          } else if (onProgress != null && totalBytes > 0) {
            onProgress((sent / totalBytes).clamp(0.0, 1.0));
          }
        },
      );
    } on DioException catch (e) {
      if (cancelToken?.isCancelled == true ||
          e.type == DioExceptionType.cancel) {
        throw const StorageUploadCancelledException();
      }
      final status = e.response?.statusCode;
      AppLogger.info(
          '❌ Storage upload failed (${status ?? e.type.name}): $objectPath');
      throw Exception(
          'فشل رفع الملف${status != null ? ' (HTTP $status)' : ''} — ${e.message ?? 'خطأ شبكة'}');
    }

    final signedUrl = await _c.storage
        .from(bucket)
        .createSignedUrl(objectPath, signedUrlTtlSeconds);

    onProgress?.call(1);
    AppLogger.info('✅ Uploaded to Supabase Storage: $objectPath');
    return signedUrl;
  }

  /// حذف كائنات بمساراتها — أفضل جهد (لا يرمي؛ يعيد عدد المحذوفات).
  /// تُستعمل بعد نجاح استبدال وسائط المنشور أو حذفه (لا قبله أبداً).
  Future<int> deleteObjects(List<String> objectPaths) async {
    if (objectPaths.isEmpty) return 0;
    try {
      await _c.storage.from(bucket).remove(objectPaths);
      AppLogger.info('🗑️ Deleted ${objectPaths.length} storage object(s)');
      return objectPaths.length;
    } catch (e) {
      AppLogger.info('⚠️ Storage delete failed (best-effort): $e');
      return 0;
    }
  }

  /// حذف كائن انطلاقاً من رابطه الموقّع المحفوظ في صف القصيدة.
  Future<bool> deleteByUrl(String signedUrl) async {
    final path = objectPathFromSignedUrl(signedUrl);
    if (path == null) return false;
    return (await deleteObjects([path])) > 0;
  }

  /// صورة الملف الشخصي — مسار خاص بكل مستخدم واسم ثابت (استبدال لا
  /// تراكم نسخ). الـ `userId` جزء صريح من المسار حتى لا يشارك مستخدمان
  /// كائناً واحداً أبداً، والامتداد/Nوع من الملف الفعلي لا مفروضاً.
  Future<String> uploadProfilePhoto(File imageFile, String userId) {
    final ext = MediaLimits.extensionOf(imageFile.path);
    const allowed = {'jpg', 'jpeg', 'png', 'webp'};
    final safeExt = allowed.contains(ext) ? ext : 'jpg';
    return upload(
      file: imageFile,
      folder: 'profile/$userId',
      stableName: 'avatar.$safeExt',
    );
  }
}
