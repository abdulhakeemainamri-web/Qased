/// ثوابت قاعدة البيانات المحلية (SQLite / Drift)
///
/// جميع القيم المخزنة في قاعدة البيانات نصوص snake_case،
/// وتحويل Enums <-> نصوص يتم عبر الدوال في هذا الملف فقط
/// حتى لا تتوزع منطق التخزين على المشروع.
library;

import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/user_model.dart';

// ==================== Enums جديدة خاصة بقاعدة البيانات ====================

/// حالة مزامنة الصف مع الخادم
enum SyncStatus {
  pending, // بانتظار المزامنة
  syncing, // قيد الإرسال حاليًا
  synced, // متزامن مع الخادم
  failed, // فشل (مع retry_count)
  conflict, // واجه تعارضًا وتم حفظه في sync_conflicts
  localOnly, // محلي فقط (ضيف/وضع محلي — لا يُرسل للخادم)
}

extension SyncStatusDb on SyncStatus {
  String get dbValue => switch (this) {
        SyncStatus.pending => 'pending',
        SyncStatus.syncing => 'syncing',
        SyncStatus.synced => 'synced',
        SyncStatus.failed => 'failed',
        SyncStatus.conflict => 'conflict',
        SyncStatus.localOnly => 'local_only',
      };
}

SyncStatus parseSyncStatus(String? value) => switch (value) {
      'syncing' => SyncStatus.syncing,
      'synced' => SyncStatus.synced,
      'failed' => SyncStatus.failed,
      'conflict' => SyncStatus.conflict,
      'local_only' => SyncStatus.localOnly,
      _ => SyncStatus.pending,
    };

/// حالة رفع ملف وسائط
enum UploadStatus { pending, uploading, uploaded, failed }

extension UploadStatusDb on UploadStatus {
  String get dbValue => switch (this) {
        UploadStatus.pending => 'pending',
        UploadStatus.uploading => 'uploading',
        UploadStatus.uploaded => 'uploaded',
        UploadStatus.failed => 'failed',
      };
}

UploadStatus parseUploadStatus(String? value) => switch (value) {
      'uploading' => UploadStatus.uploading,
      'uploaded' => UploadStatus.uploaded,
      'failed' => UploadStatus.failed,
      _ => UploadStatus.pending,
    };

/// نوع الوسائط الرئيسية للقصيدة (poems.media_type)
enum PoemMediaType { none, audio, video }

extension PoemMediaTypeDb on PoemMediaType {
  String get dbValue => name;
}

PoemMediaType parsePoemMediaType(String? value) => switch (value) {
      'audio' => PoemMediaType.audio,
      'video' => PoemMediaType.video,
      _ => PoemMediaType.none,
    };

/// نوع الملف في جدول poem_media
enum MediaKind { image, audio, music, video, thumbnail }

extension MediaKindDb on MediaKind {
  String get dbValue => name;
}

/// ظهور القصيدة
enum Visibility { public, private, followers }

extension VisibilityDb on Visibility {
  String get dbValue => switch (this) {
        Visibility.public => 'public',
        Visibility.private => 'private',
        Visibility.followers => 'followers',
      };
}

Visibility parseVisibility(String? value) => switch (value) {
      'private' => Visibility.private,
      'followers' => Visibility.followers,
      _ => Visibility.public,
    };

/// نوع العملية في طابور المزامنة
///
/// المعنى لكل عملية يُحدَّد بـ (entity_type + operation):
/// - create: اجعل الوجود مضمونًا (upsert idempotent بالـ UUID)
/// - update: طبّق آخر حالة للصف (field/version merge حسب الكيان)
/// - delete: نية حذف (Tombstone)
enum SyncOperation { create, update, delete }

extension SyncOperationDb on SyncOperation {
  String get dbValue => name;
}

SyncOperation parseSyncOperation(String? value) => switch (value) {
      'update' => SyncOperation.update,
      'delete' => SyncOperation.delete,
      _ => SyncOperation.create,
    };

/// حالة صف في طابور المزامنة
enum QueueStatus { pending, running, done, failed, dead }

extension QueueStatusDb on QueueStatus {
  String get dbValue => switch (this) {
        QueueStatus.pending => 'pending',
        QueueStatus.running => 'running',
        QueueStatus.done => 'done',
        QueueStatus.failed => 'failed',
        QueueStatus.dead => 'dead',
      };
}

QueueStatus parseQueueStatus(String? value) => switch (value) {
      'running' => QueueStatus.running,
      'done' => QueueStatus.done,
      'failed' => QueueStatus.failed,
      'dead' => QueueStatus.dead,
      _ => QueueStatus.pending,
    };

/// الحالة المعرفية للمصادقة المحلية (جدول local_sessions)
///
/// ملاحظة: وجود صف هنا ليس إثبات مصادقة على الخادم —
/// يُحدَّد `lastServerCheckAt` عند التحقق الفعلي من الجلسة السحابية.
enum AuthSessionState {
  signedInCloud, // جلسة سحابية صالحة ومؤكدة
  signedInLocal, // جلسة سابقة + بلا إنترنت (تعمل محليًا)
  guest, // وضع ضيف محلي صريح
  sessionExpired, // انتهت صلاحية الجلسة السحابية
  signedOut, // خروج طوعي
}

extension AuthSessionStateDb on AuthSessionState {
  String get dbValue => switch (this) {
        AuthSessionState.signedInCloud => 'signed_in_cloud',
        AuthSessionState.signedInLocal => 'signed_in_local',
        AuthSessionState.guest => 'guest',
        AuthSessionState.sessionExpired => 'session_expired',
        AuthSessionState.signedOut => 'signed_out',
      };
}

AuthSessionState parseAuthSessionState(String? value) => switch (value) {
      'signed_in_cloud' => AuthSessionState.signedInCloud,
      'signed_in_local' => AuthSessionState.signedInLocal,
      'guest' => AuthSessionState.guest,
      'session_expired' => AuthSessionState.sessionExpired,
      'signed_out' => AuthSessionState.signedOut,
      _ => AuthSessionState.signedOut,
    };

/// حالة معالجة تعارض المزامنة (جدول sync_conflicts)
enum ConflictResolution { pending, local, remote, merged }

extension ConflictResolutionDb on ConflictResolution {
  String get dbValue => switch (this) {
        ConflictResolution.pending => 'pending',
        ConflictResolution.local => 'local',
        ConflictResolution.remote => 'remote',
        ConflictResolution.merged => 'merged',
      };
}

ConflictResolution parseConflictResolution(String? value) => switch (value) {
      'local' => ConflictResolution.local,
      'remote' => ConflictResolution.remote,
      'merged' => ConflictResolution.merged,
      _ => ConflictResolution.pending,
    };

// ==================== محوّلات Enums القائمة في Models ====================

/// PoemModel.poemType -> قيمة قاعدة البيانات
/// قيم enum الحالية (free/classical/prose) تطابق `.name` — التحويل صريح للوضوح
String poemTypeToDb(PoemType type) => type.name;

PoemType poemTypeFromDb(String? value) =>
    PoemType.values.firstWhere((e) => e.name == value, orElse: () => PoemType.free);

/// UserModel.userType -> قيمة قاعدة البيانات (poet/reader)
String userTypeToDb(UserType type) => type.name;

UserType userTypeFromDb(String? value) =>
    UserType.values.firstWhere((e) => e.name == value, orElse: () => UserType.reader);

// ==================== أسماء الجداول ====================

/// أسماء الجداول (للاستخدام في الاستعلامات المخصصة والاختبارات)
abstract class TableNames {
  static const users = 'users';
  static const poems = 'poems';
  static const poemMedia = 'poem_media';
  static const comments = 'comments';
  static const commentLikes = 'comment_likes';
  static const likes = 'likes';
  static const savedPoems = 'saved_poems';
  static const shares = 'shares';
  static const views = 'views';
  static const follows = 'follows';
  static const notifications = 'notifications';
  static const poetryNotes = 'poetry_notes';
  static const collections = 'collections';
  static const collectionPoems = 'collection_poems';
  static const drafts = 'drafts';
  static const searchHistory = 'search_history';
  static const userSettings = 'user_settings';
  static const localSessions = 'local_sessions';
  static const syncQueue = 'sync_queue';
  static const syncMetadata = 'sync_metadata';
  static const syncConflicts = 'sync_conflicts';
  static const migrationLog = 'migration_log';
}

// ==================== أولويات المزامنة ====================

/// أولوية تنفيذ صفوف sync_queue (الأصغر يُنفَّذ أولًا)
///
/// الترتيب المنطقي: هوية المستخدم → الوسائط → القصيدة → التفاصيل →
/// التفاعلات → الأرشيف → الإعدادات → الإشعارات
abstract class SyncPriority {
  static const users = 10;
  static const poemMedia = 20;
  static const poems = 30;
  static const comments = 40;
  static const interactions = 50;
  static const archive = 60;
  static const settings = 70;
  static const notifications = 80;
}
