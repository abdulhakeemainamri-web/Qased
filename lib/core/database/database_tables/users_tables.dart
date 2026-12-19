// ملاحظة موثقة: قيود check() في Drift تستخدم نمط الاستدعاء الذاتي للعمود
// (column.isIn / isBiggerOrEqual) — هذا النمط موثق من Drift رسميًا ولا يُنفَّذ
// وقت التشغيل لأن الكود المولَّد يستبدل الودجات. راجع DATABASE_ARCHITECTURE.md
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

// ==================== جدول المستخدمين ====================
// يعكس كامل حقول UserModel الحالية + حقول إضافية من مواصفات المشروع
// (username, is_active, is_guest, sync_status, version)
// لا يُخزَّن أي شيء من كلمة المرور هنا أبدًا.
@DataClassName('UserEntity')
@TableIndex(name: 'idx_users_username', columns: {#username})
@TableIndex(name: 'idx_users_sync_status', columns: {#syncStatus})
class Users extends Table {
  /// معرّف UUID مشترك مع PostgreSQL (لا auto-increment)
  TextColumn get id => text()();

  /// اسم المستخدم الفريد (nullable — الحسابات القديمة قد لا تملكه؛ NULL مسموح متعددًا في SQLite)
  TextColumn get username => text().unique().nullable()();

  /// الاسم الظاهر (display_name في المواصفة)
  TextColumn get name => text().withDefault(const Constant(''))();

  /// البريد — قد يكون فارغًا للضيف؛ بدون UNIQUE إلزامي (الضيف قد يكون '' بلا بريد)
  TextColumn get email => text().withDefault(const Constant(''))();

  /// مسار/رابط الصورة الشخصية (ملف محلي أو URL سحابي — لا ثنائيات في القاعدة)
  TextColumn get avatar => text().withDefault(const Constant(''))();

  /// حقل قديم متوافق (UserModel.profileImage)
  TextColumn get profileImage => text().nullable()();

  /// نوع المستخدم: poet | reader
  TextColumn get userType =>
      text().withDefault(const Constant('reader')).check(userType.isIn(['poet', 'reader']))();

  /// نبذة الشاعر
  TextColumn get bio => text().withDefault(const Constant(''))();

  /// البلد
  TextColumn get country => text().withDefault(const Constant(''))();

  /// المدارس الشعرية — JSON array
  TextColumn get poeticSchools => text().withDefault(const Constant('[]'))();

  /// الجوائز — JSON array (nullable)
  TextColumn get awards =>
      text().nullable()();

  /// تاريخ الانضمام (epoch ms UTC)
  IntColumn get joinedAt => integer().nullable()();

  IntColumn get followersCount =>
      integer().withDefault(const Constant(0)).check(followersCount.isBiggerOrEqual(const Constant(0)))();

  IntColumn get followingCount =>
      integer().withDefault(const Constant(0)).check(followingCount.isBiggerOrEqual(const Constant(0)))();

  IntColumn get poemsCount =>
      integer().withDefault(const Constant(0)).check(poemsCount.isBiggerOrEqual(const Constant(0)))();

  /// نشط؟
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// حساب ضيف محلي صريح (فصل صريح عن الحساب السحابي)
  BoolColumn get isGuest => boolean().withDefault(const Constant(false))();

  /// تاريخ الإنشاء (epoch ms UTC)
  IntColumn get createdAt => integer()();

  /// آخر تعديل (epoch ms UTC)
  IntColumn get updatedAt => integer()();

  /// إصدار التعاملات المتفائلة (Optimistic Concurrency)
  IntColumn get version => integer().withDefault(const Constant(1))();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  /// Tombstone — الحذف لا يُنفَّذ فورًا
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== الجلسات المحلية ====================
// فصل "الجلسة المحلية" عن "المصادقة السحابية":
// وجود صف هنا ليس إثبات دخول على الخادم.
// لا أعمدة لكلمات مرور إطلاقًا.
@DataClassName('LocalSessionEntity')
class LocalSessions extends Table {
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  TextColumn get displayName => text().withDefault(const Constant(''))();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get userType =>
      text().withDefault(const Constant('reader')).check(userType.isIn(['poet', 'reader']))();
  TextColumn get avatar => text().withDefault(const Constant(''))();
  TextColumn get bio => text().withDefault(const Constant(''))();
  TextColumn get country => text().withDefault(const Constant(''))();

  /// signed_in_cloud | signed_in_local | guest | session_expired | signed_out
  TextColumn get authState =>
      text().withDefault(const Constant('signed_out')).check(authState.isIn(['signed_in_cloud', 'signed_in_local', 'guest', 'session_expired', 'signed_out']))();

  BoolColumn get isGuest => boolean().withDefault(const Constant(false))();

  /// آخر تحقق فعلي من صلاحية الجلسة على الخادم (null = لم يتحقق بعد)
  IntColumn get lastServerCheckAt => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {userId};
}

// ==================== إعدادات المستخدم ====================
@DataClassName('UserSettingEntity')
class UserSettings extends Table {
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  /// مفتاح الإعداد (theme, notifications_enabled, font_size, ...)
  TextColumn get key => text()();

  /// القيمة كنص (JSON عند الحاجة)
  TextColumn get value => text()();

  IntColumn get updatedAt => integer()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {userId, key};
}
