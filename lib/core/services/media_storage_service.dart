import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/storage_upload_service.dart';

/// مصدر مرجع وسائط واحد داخل التطبيق: رابط شبكة أو ملف محلي أو غير صالح.
enum MediaRefKind { network, localFile, invalid }

/// إدارة الملفات المحلية الدائمة للوسائط (صور/فيديو/صوت/صور شخصية).
///
/// المشكلة التي جاءت هذه الخدمة لحلها: منتقي الملفات (`image_picker`)
/// يسلّم مسارات في ذاكرة تخزين مؤقتة قد تُمسح عند إغلاق التطبيق أو
/// إعادة تشغيل الجهاز — فتفقد المنشورات المؤجلة رفعَها وتفقد المعاينة
/// مصدرها. كل وسائط مُختارة تُنسخ هنا إلى مجلدات دائمة داخل مساحة
/// التطبيق (`<documents>/qased_media/{user}/{poem|imports}/{kind}/`)
/// قبل أي رفع أو حفظ مسودة، ويُحفظ المسار الدائم لا المؤقت.
///
/// فصل صريح للمفاهيم (لا تخلط بينها):
/// - المسار الأصلي: ملف المنتقي المؤقت — لا يُحفظ أبداً في قاعدة البيانات.
/// - المسار المحلي الدائم: ناتج [importFile] — هو ما يُحفظ في
///   `poem_media.localPath` ويُعرض/يُشغَّل دون اتصال.
/// - الرابط السحابي: في `poem_media.remoteUrl` / `poems.video_url`
///   بعد رفع ناجح فقط.
class MediaStorageService {
  /// قابل للحقن في الاختبارات (مجلد مستندات مؤقت).
  MediaStorageService({
    Future<Directory> Function()? documentsDirProvider,
  }) : _documentsDir = documentsDirProvider ?? getApplicationDocumentsDirectory;

  static final MediaStorageService instance = MediaStorageService();

  final Future<Directory> Function() _documentsDir;

  static const String _rootName = 'qased_media';

  /// تصنيف مرجع وسائط (رابط/مسار) — دالة نقية قابلة للاختبار.
  static MediaRefKind classifyRef(String? ref) {
    if (ref == null) return MediaRefKind.invalid;
    final trimmed = ref.trim();
    if (trimmed.isEmpty) return MediaRefKind.invalid;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return MediaRefKind.network;
    }
    final path = stripFileScheme(trimmed);
    // POSIX ('/...') أو Windows ('C:\...' و UNC) أو وجود شرطة مائلة عكسية
    if (path.contains('/') ||
        path.contains('\\') ||
        RegExp(r'^[a-zA-Z]:').hasMatch(path)) {
      return MediaRefKind.localFile;
    }
    return MediaRefKind.invalid;
  }

  static bool isRemoteRef(String? ref) =>
      classifyRef(ref) == MediaRefKind.network;

  /// تحويل `file:///...` إلى مسار نظام عادي.
  static String stripFileScheme(String path) {
    if (path.startsWith('file://')) {
      return Uri.parse(path).toFilePath();
    }
    return path;
  }

  /// المجلد الدائم المنظم حسب المستخدم والمنشور والنوع.
  Future<Directory> mediaDir({
    required String kind,
    String? userId,
    String? poemId,
  }) async {
    final docs = await _documentsDir();
    final user = _segment(userId?.trim().isNotEmpty == true ? userId! : 'local');
    final poem = _segment(poemId?.trim().isNotEmpty == true ? poemId! : 'imports');
    final dir = Directory(p.join(docs.path, _rootName, user, poem, _segment(kind)));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// نسخ ملف مُختار إلى تخزين دائم وإعادة الملف الدائم.
  ///
  /// - إن كان المصدر داخل شجرة `qased_media` أصلاً يُعاد كما هو (بلا نسخ).
  /// - عند تعارض اسم يُضاف لاحقة UUID قصيرة بدل الكتابة فوق ملف آخر.
  /// - عند تعذر النسخ يُعاد المصدر الأصلي (سلوك احتياطي آمن لا إسقاط).
  Future<File> importFile(
    File source, {
    required String kind,
    String? userId,
    String? poemId,
    String? fileName,
  }) async {
    try {
      final sourcePath = p.normalize(source.path);
      if (sourcePath.contains(_rootName)) return source;
      if (!await source.exists()) return source;

      final dir = await mediaDir(kind: kind, userId: userId, poemId: poemId);
      var baseName = _segment(
          fileName ?? StorageUploadService.sanitizeObjectName(p.basename(sourcePath)));
      if (!baseName.contains('.')) {
        final ext = p.extension(sourcePath);
        if (ext.isNotEmpty) baseName = '$baseName$ext';
      }
      var dest = File(p.join(dir.path, baseName));
      if (await dest.exists()) {
        // نفس الحجم = غالباً النسخة نفسها؛ غير ذلك اسم جديد آمن.
        if (await dest.length() != await source.length()) {
          final shortId = const Uuid().v4().substring(0, 8);
          final ext = p.extension(baseName);
          final stem = ext.isEmpty
              ? baseName
              : baseName.substring(0, baseName.length - ext.length);
          dest = File(p.join(dir.path, '${stem}_$shortId$ext'));
        }
      }
      if (!dest.path.endsWith(sourcePath) && sourcePath != dest.path) {
        await source.copy(dest.path);
      }
      AppLogger.info('📁 Media imported durably: ${dest.path}');
      return dest;
    } catch (e) {
      AppLogger.info('⚠️ Media durable import failed, using source: $e');
      return source;
    }
  }

  /// هل يوجد ملف فعلي خلف هذا المرجع المحلي؟
  static Future<bool> localRefExists(String? ref) async {
    if (classifyRef(ref) != MediaRefKind.localFile) return false;
    return File(stripFileScheme(ref!.trim())).exists();
  }

  /// حذف ملف داخل شجرة `qased_media` فقط (نسختنا الدائمة) — لا يمس أبداً
  /// ملفات المستخدم الأصلية أو أي مسار خارج تخزين التطبيق.
  static Future<void> deleteDurableIfOurs(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final normalized = p.normalize(stripFileScheme(path));
      if (!normalized.contains(_rootName)) return; // ملف المستخدم — لا تلمسه
      final f = File(normalized);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // أفضل جهد — النسخة المحلية لا تُفشل العملية
    }
  }

  /// حذف مجلد وسائط قصيدة كاملة (`qased_media/<user>/<poem>/…`) —
  /// لحذف المنشور. أفضل جهد ولا يرمي.
  static Future<void> deletePoemSubtree({
    required String userId,
    required String poemId,
  }) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(
          docs.path,
          _rootName,
          _segment(userId.trim().isEmpty ? 'local' : userId),
          _segment(poemId.trim().isEmpty ? 'imports' : poemId)));
      if (await dir.exists()) {
        await dir.delete(recursive: true);
        AppLogger.info('🗑️ Deleted local media subtree for poem $poemId');
      }
    } catch (e) {
      AppLogger.info('⚠️ deletePoemSubtree failed (best-effort): $e');
    }
  }

  static String _segment(String s) {
    final cleaned = StorageUploadService.sanitizeObjectName(s).replaceAll('..', '');
    return cleaned.isEmpty ? 'file' : cleaned;
  }
}
