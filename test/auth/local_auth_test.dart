import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/providers/auth_provider.dart';
import 'package:qased/core/services/connectivity_service.dart';
import 'package:qased/core/services/session_service.dart';

import '../data/repository_test_base.dart';

/// اختبارات التسجيل والدخول المحلي الصريح (وضع التطوير):
/// - لا fallback تلقائي: المسار المحلي يُستدعى بقرار صريح من الواجهة
/// - الحالة النهائية `localOnly` وليست `authenticated`
/// - لا رفع للسحابة إطلاقًا (local_only بلا طابور مزامنة)
/// - لا تخزين لكلمة مرور محلية
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late RepoTestEnv env;
  late AuthProvider provider;

  setUp(() async {
    env = await RepoTestEnv.create();
    provider = AuthProvider();
  });

  tearDown(() async {
    // إيقاف مؤقّت الاتصال والمراقب قبل التخلص من المزوّد (يمنع
    // استدعاء notifyListeners بعد dispose وتسريب المؤقّتات في الاختبار)
    ConnectivityService().dispose();
    provider.dispose();
    await SessionService().clearSession();
    env.dispose();
  });

  group('signUpLocal — إنشاء حساب محلي صريح', () {
    test('ينشئ الحساب بحالة localOnly ويحفظه في SQLite بدون طابور مزامنة',
        () async {
      final ok = await provider.signUpLocal(
        email: 'dev@qased.test',
        fullName: 'شاعر التطوير',
        userType: 'poet',
        country: 'اليمن',
        bio: '',
      );

      expect(ok, isTrue);
      // الحالة صريحة: محلي وليس مصادقة سحابية
      expect(provider.status, AuthStatus.localOnly);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUserId, startsWith('local_'));

      // محفوظ في SQLite بحالة local_only
      final row = await (env.db.select(env.db.users)
            ..where((u) => u.id.equals(provider.currentUserId!)))
          .getSingle();
      expect(row.syncStatus, 'local_only');
      expect(row.email, 'dev@qased.test');

      // لا أي عملية مزامنة سحابية للحساب المحلي
      final queued = await env.queueRows();
      expect(
        queued.where((q) => q.entityId == provider.currentUserId),
        isEmpty,
      );

      // جلسة محلية محفوظة
      expect(await SessionService().isLocalSession(), isTrue);

      // المستودعات مربوطة بالمستخدم المحلي (العمل المحلي كله يعمل)
      expect(env.locator.poemsRepository.currentUserId,
          provider.currentUserId);
      expect(env.locator.usersRepository.currentUserId, provider.currentUserId);
    });

    test('لا يُنشئ صفة authenticated أبدًا — localOnly فقط', () async {
      await provider.signUpLocal(
        email: 'state@qased.test',
        fullName: 'مستخدم',
        userType: 'reader',
      );
      expect(provider.status, isNot(AuthStatus.authenticated));
      expect(provider.status, AuthStatus.localOnly);
    });
  });

  group('findLocalAccountByEmail / signInLocal', () {
    test('الدخول المحلي يجد حساب local_only ولا يجد الحسابات السحابية',
        () async {
      // حساب محلي
      final ok = await provider.signUpLocal(
        email: 'local@qased.test',
        fullName: 'محلي',
        userType: 'reader',
      );
      expect(ok, isTrue);

      // صف سحابي بنفس البنيان (synced) — لا يُعتبر حسابًا محليًا
      await env.db.into(env.db.users).insert(UsersCompanion.insert(
            id: 'cloud-user-9',
            email: const Value('cloud@qased.test'),
            createdAt: 0,
            updatedAt: 0,
            syncStatus: const Value('synced'),
          ));

      final repo = env.locator.usersRepository;

      final localFound = await repo.findLocalAccountByEmail('local@qased.test');
      expect(localFound, isNotNull);
      expect(localFound!.id, provider.currentUserId);

      final cloudIgnored =
          await repo.findLocalAccountByEmail('cloud@qased.test');
      expect(cloudIgnored, isNull);

      final missing = await repo.findLocalAccountByEmail('none@qased.test');
      expect(missing, isNull);
    });

    test('signInLocal يعيد false مع رسالة عندما لا يوجد حساب محلي', () async {
      // كبدأ التطبيق الفعلي: تهيئة أولًا (لا جلسة → unauthenticated)
      await provider.initializeAuth();
      expect(provider.status, AuthStatus.unauthenticated);

      final ok = await provider.signInLocal('ghost@qased.test');
      expect(ok, isFalse);
      expect(provider.status, AuthStatus.unauthenticated);
      expect(provider.errorMessage, contains('لا يوجد حساب محلي'));
    });

    test('signInLocal يعيد localOnly لحساب موجود', () async {
      await provider.signUpLocal(
        email: 'again@qased.test',
        fullName: 'مرّة أخرى',
        userType: 'poet',
      );
      await provider.signOut();
      expect(provider.status, AuthStatus.unauthenticated);

      final ok = await provider.signInLocal('again@qased.test');
      expect(ok, isTrue);
      expect(provider.status, AuthStatus.localOnly);
      expect(await SessionService().isLocalSession(), isTrue);
    });
  });

  group('initializeAuth — استعادة الجلسة المحلية', () {
    test('يستعيد الجلسة المحلية كـ localOnly حتى مع الاتصال', () async {
      final ok = await provider.signUpLocal(
        email: 'restore@qased.test',
        fullName: 'مستعيد',
        userType: 'reader',
      );
      expect(ok, isTrue);

      // مزوّد جديد (كما بعد إعادة تشغيل التطبيق)
      final fresh = AuthProvider();
      try {
        await fresh.initializeAuth();
        expect(fresh.status, AuthStatus.localOnly);
        expect(fresh.currentUserId, provider.currentUserId);
        expect(fresh.currentUserId, startsWith('local_'));
      } finally {
        fresh.dispose();
      }
    });
  });

  group('الحساب المحلي في العمليات اليومية', () {
    test('تعديل الملف الشخصي يبقي الحساب local_only بلا رفع للسحابة',
        () async {
      await provider.signUpLocal(
        email: 'profile@qased.test',
        fullName: 'الاسم الأصلي',
        userType: 'poet',
      );

      final ok = await provider.updateProfile(fullName: 'الاسم الجديد');
      expect(ok, isTrue);

      final row = await (env.db.select(env.db.users)
            ..where((u) => u.id.equals(provider.currentUserId!)))
          .getSingle();
      expect(row.syncStatus, 'local_only');
      expect(row.name, 'الاسم الجديد');

      // لا عملية مزامنة سحابية نتجت عن التعديل
      final queued = await env.queueRows();
      expect(
        queued.where((q) => q.entityId == provider.currentUserId),
        isEmpty,
      );
    });

    test('signOut يخرج من الجلسة المحلية ويسمح بدخول لاحق', () async {
      await provider.signUpLocal(
        email: 'out@qased.test',
        fullName: 'خارج',
        userType: 'reader',
      );

      await provider.signOut();
      expect(provider.status, AuthStatus.unauthenticated);
      expect(provider.currentUserId, isNull);
      expect(await SessionService().isLocalSession(), isFalse);
      expect(await SessionService().getUserSession(), isNull);

      // الحساب محليًا ما زال موجودًا للدخول لاحقًا
      final stillThere = await env.locator.usersRepository
          .findLocalAccountByEmail('out@qased.test');
      expect(stillThere, isNotNull);
    });

    test('حذف الحساب المحلي محليًا فقط — بلا طابور وبلا لمس السحابة',
        () async {
      await provider.signUpLocal(
        email: 'gone@qased.test',
        fullName: 'يُحذف',
        userType: 'reader',
      );
      final id = provider.currentUserId!;

      final ok = await provider.deleteAccount();
      expect(ok, isTrue);
      expect(provider.status, AuthStatus.unauthenticated);
      expect(await SessionService().isLocalSession(), isFalse);

      // الصف محذوف منطقيًا ويبقى local_only
      final row =
          await (env.db.select(env.db.users)..where((u) => u.id.equals(id)))
              .getSingle();
      expect(row.isDeleted, isTrue);
      expect(row.syncStatus, 'local_only');

      // لا يظهر في الدخول المحلي بعد الحذف
      final repo = env.locator.usersRepository;
      expect(await repo.findLocalAccountByEmail('gone@qased.test'), isNull);

      // لا أي عملية مزامنة
      final queued = await env.queueRows();
      expect(queued.where((q) => q.entityId == id), isEmpty);
    });
  });
}
