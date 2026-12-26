import 'package:qased/core/data/datasources/local/archive_local_data_source.dart';
import 'package:qased/core/data/datasources/local/drafts_local_data_source.dart';
import 'package:qased/core/data/datasources/local/notifications_local_data_source.dart';
import 'package:qased/core/data/datasources/local/poems_local_data_source.dart';
import 'package:qased/core/data/datasources/local/settings_local_data_source.dart';
import 'package:qased/core/data/datasources/local/social_local_data_source.dart';
import 'package:qased/core/data/datasources/local/users_local_data_source.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/datasources/remote/supabase_remote_data_sources.dart';
import 'package:qased/core/data/repositories/archive_repository.dart';
import 'package:qased/core/data/repositories/misc_repository.dart';
import 'package:qased/core/data/repositories/notifications_repository.dart';
import 'package:qased/core/data/repositories/poems_repository.dart';
import 'package:qased/core/data/repositories/social_repository.dart';
import 'package:qased/core/data/repositories/users_repository.dart';
import 'dart:io';

import 'package:qased/core/data/migration/legacy_data_migrator.dart';
import 'package:qased/core/data/migration/legacy_store.dart';
import 'package:qased/core/data/sync/media_upload_manager.dart';
import 'package:qased/core/data/sync/sync_handlers.dart';
import 'package:qased/core/data/sync/sync_manager.dart';
import 'package:qased/core/services/storage_upload_service.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// تجميع يدوي بسيط (بدون GetIt — نفس أسلوب ServiceLocator الحالي).
///
/// التشغيل الافتراضي: SQLite كمصدر تشغيلي + مصادر Supabase للسحب/الرفع.
/// الاختبارات: `initForTesting(...)` لحقن SQLite in-memory ومصادر وهمية.
///
/// تفعيل Supabase لاحقًا: تنفيذ SupabaseRemote يطبّق نفس الواجهات
/// ويُمرَّر هنا — لا تغيير في المستودعات ولا الشاشات.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  AppDatabase? _database;
  SyncManager? _syncManager;

  PoemsLocalDataSource? _poemsLocal;
  UsersLocalDataSource? _usersLocal;
  SocialLocalDataSource? _socialLocal;
  ArchiveLocalDataSource? _archiveLocal;
  NotificationsLocalDataSource? _notificationsLocal;
  SettingsLocalDataSource? _settingsLocal;
  DraftsLocalDataSource? _draftsLocal;

  PoemsRemoteDataSource? _poemsRemote;
  UsersRemoteDataSource? _usersRemote;
  CommentsRemoteDataSource? _commentsRemote;
  InteractionsRemoteDataSource? _interactionsRemote;
  ArchiveRemoteDataSource? _archiveRemote;
  NotificationsRemoteDataSource? _notificationsRemote;
  SettingsRemoteDataSource? _settingsRemote;

  MediaUploadManager? _mediaUploadManager;

  PoemsRepository? _poemsRepository;
  SocialRepository? _socialRepository;
  ArchiveRepository? _archiveRepository;
  UsersRepository? _usersRepository;
  NotificationsRepository? _notificationsRepository;
  MiscRepository? _miscRepository;

  /// تهيئة الوضع الافتراضي (يدعوها main() بعد SupabaseService.initialize())
  Future<void> init() async {
    if (_database != null) return;
    _database = AppDatabase();
    _poemsLocal = PoemsLocalDataSource(_database!);
    _usersLocal = UsersLocalDataSource(_database!);
    _socialLocal = SocialLocalDataSource(_database!);
    _archiveLocal = ArchiveLocalDataSource(_database!);
    _notificationsLocal = NotificationsLocalDataSource(_database!);
    _settingsLocal = SettingsLocalDataSource(_database!);
    _draftsLocal = DraftsLocalDataSource(_database!);

    // تنفيذ Supabase خلف نفس الواجهات (البوابة داخل الخدمة: غير مفعّل →
    // أي نداء سحابي يرمي SupabaseNotConfiguredException والعمل محليًا يكمل)
    _poemsRemote = SupabasePoemsRemote();
    _usersRemote = SupabaseUsersRemote();
    _commentsRemote = SupabaseCommentsRemote();
    _interactionsRemote = SupabaseInteractionsRemote();
    _archiveRemote = SupabaseArchiveRemote();
    _notificationsRemote = SupabaseNotificationsRemote();
    _settingsRemote = SupabaseSettingsRemote();

    _buildRepositories();

    // مزامنة تلقائية: طابور المزامنة + رفع الوسائط (دوري + عند الاتصال)
    _syncManager!.startAutoSync();
    _mediaUploadManager!.startAutoSync();

    // ترحيل التخزين القديم (SP + Hive) — قابل للاستئناف، لا يحذف المصدر
    migrateLegacyData().catchError((Object e) {
      AppLogger.info('⚠️ Legacy migration error: $e');
    });
    // أول إفراغ فوري عند الإقلاع
    _syncManager!.requestDrain().catchError((Object e) {
      AppLogger.info('⚠️ Initial drain error: $e');
    });
    _mediaUploadManager!.drain().catchError((Object e) {
      AppLogger.info('⚠️ Initial media drain error: $e');
      return 0;
    });
  }

  /// تهيئة للاختبارات: قاعدة in-memory + مصادر بعيدة وهمية (FakeRemote)
  Future<void> initForTesting({
    required AppDatabase database,
    required PoemsRemoteDataSource poems,
    required UsersRemoteDataSource users,
    required CommentsRemoteDataSource comments,
    required InteractionsRemoteDataSource interactions,
    required ArchiveRemoteDataSource archive,
    required NotificationsRemoteDataSource notifications,
    required SettingsRemoteDataSource settings,
    ConnectivityService? connectivity,
  }) async {
    _database = database;
    _poemsLocal = PoemsLocalDataSource(database);
    _usersLocal = UsersLocalDataSource(database);
    _socialLocal = SocialLocalDataSource(database);
    _archiveLocal = ArchiveLocalDataSource(database);
    _notificationsLocal = NotificationsLocalDataSource(database);
    _settingsLocal = SettingsLocalDataSource(database);
    _draftsLocal = DraftsLocalDataSource(database);

    _poemsRemote = poems;
    _usersRemote = users;
    _commentsRemote = comments;
    _interactionsRemote = interactions;
    _archiveRemote = archive;
    _notificationsRemote = notifications;
    _settingsRemote = settings;

    _buildRepositories(connectivityOverride: connectivity);
  }

  void _buildRepositories({ConnectivityService? connectivityOverride}) {
    final connectivity = connectivityOverride ?? ConnectivityService();

    _syncManager = SyncManager(
      db: _database!,
      connectivity: connectivity,
      handlers: buildSyncHandlers(
        db: _database!,
        poems: _poemsRemote!,
        users: _usersRemote!,
        comments: _commentsRemote!,
        interactions: _interactionsRemote!,
        archive: _archiveRemote!,
        settings: _settingsRemote!,
      ),
    );

    _mediaUploadManager = MediaUploadManager(
      db: _database!,
      connectivity: connectivity,
      uploader: _supabaseUploader,
    );

    _poemsRepository = PoemsRepository(
      db: _database!,
      sync: _syncManager!,
      local: _poemsLocal!,
      remote: _poemsRemote!,
      connectivity: connectivity,
    );
    _socialRepository = SocialRepository(
      db: _database!,
      sync: _syncManager!,
      local: _socialLocal!,
      remote: _interactionsRemote!,
      commentsRemote: _commentsRemote!,
      connectivity: connectivity,
    );
    _archiveRepository = ArchiveRepository(
      db: _database!,
      sync: _syncManager!,
      local: _archiveLocal!,
      remote: _archiveRemote!,
      connectivity: connectivity,
    );
    _usersRepository = UsersRepository(
      db: _database!,
      sync: _syncManager!,
      local: _usersLocal!,
      settingsLocal: _settingsLocal!,
      remote: _usersRemote!,
      settingsRemote: _settingsRemote!,
      connectivity: connectivity,
    );
    _notificationsRepository = NotificationsRepository(
      db: _database!,
      sync: _syncManager!,
      local: _notificationsLocal!,
      remote: _notificationsRemote!,
      connectivity: connectivity,
    );
    _miscRepository = MiscRepository(
      db: _database!,
      sync: _syncManager!,
      local: _draftsLocal!,
    );
  }

  // ==================== الوصول ====================

  AppDatabase get database =>
      _database ?? (throw StateError('ServiceLocator not initialized'));
  SyncManager get syncManager =>
      _syncManager ?? (throw StateError('ServiceLocator not initialized'));

  PoemsRepository get poemsRepository =>
      _poemsRepository ?? (throw StateError('ServiceLocator not initialized'));
  SocialRepository get socialRepository =>
      _socialRepository ?? (throw StateError('ServiceLocator not initialized'));
  ArchiveRepository get archiveRepository =>
      _archiveRepository ??
      (throw StateError('ServiceLocator not initialized'));
  UsersRepository get usersRepository =>
      _usersRepository ?? (throw StateError('ServiceLocator not initialized'));
  NotificationsRepository get notificationsRepository =>
      _notificationsRepository ??
      (throw StateError('ServiceLocator not initialized'));
  MiscRepository get miscRepository =>
      _miscRepository ?? (throw StateError('ServiceLocator not initialized'));

  /// ترحيل التخزين القديم (SP + Hive) إلى SQLite — قابل للاستئناف عبر
  /// migration_log. يُستدعى عند الإقلاع (بدون مستخدم) وعند تفعيل المستخدم
  /// (لأقسام سجل البحث والإعدادات).
  Future<void> migrateLegacyData({String? userId}) async {
    if (_database == null) return;
    try {
      final migrator = LegacyDataMigrator(
        db: _database!,
        store: LocalStorageLegacyStore(),
        currentUserId: userId,
      );
      final summary = await migrator.run();
      AppLogger.info('📦 Legacy migration done: $summary');
    } catch (e) {
      AppLogger.info('⚠️ Legacy migration error: $e');
    }
  }

  MediaUploadManager get mediaUploadManager =>
      _mediaUploadManager ??
      (throw StateError('ServiceLocator not initialized'));

  bool get isInitialized => _database != null;

  /// المُرفِع الافتراضي: Supabase Storage (البوابة داخل الخدمة — لا يُلامس
  /// إلا عند الاستدعاء، وحساب local_only لا يُرفع أبدًا: بلا جلسة سحابية
  /// يرمي استثناءً واضحًا ويبقى الملف بحالة pending محليًا)
  static Future<String> _supabaseUploader(
      String localPath, String mediaType, String poemId) async {
    final file = File(localPath);
    final typeFolder = mediaType.isEmpty ? 'media' : 'media/$mediaType';
    return StorageUploadService().upload(
      file: file,
      folder: poemId.isEmpty ? typeFolder : '$typeFolder/$poemId',
      stableName: file.path.split('/').last,
    );
  }
}
