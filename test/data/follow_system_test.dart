import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';

import 'repository_test_base.dart';

/// اختبارات Follow — سلوك حقيقي عبر Local-First + طابور مزامنة.
/// مُضافة كحزمة follow-system-v1؛ تعمل على drift in-memory + FakeCloud.
void main() {
  late RepoTestEnv env;

  Future<RepoTestEnv> newEnv() => RepoTestEnv.create();

  tearDown(() {
    env.dispose();
  });

  group('Follow — الإنشاء والحذف', () {
    test('follow ثم follow مرة أخرى: صف واحد + طابور مدموج واحد + الذات محظورة',
        () async {
      env = await newEnv();
      final repo = env.locator.socialRepository..currentUserId = 'user-1';

      await repo.follow('poet-1');
      await repo.follow('poet-1'); // تكرار — لا يضاعف شيئًا

      final follows = await env.db.select(env.db.follows).get();
      expect(follows, hasLength(1));
      expect(await repo.isFollowing('poet-1'), isTrue);
      expect(await repo.followingCount('user-1'), 1);
      expect(await repo.followersCount('poet-1'), 1);

      final queue = await env.queueRows();
      final followOps = queue.where((q) => q.entityType == 'follow').toList();
      expect(followOps, hasLength(1), reason: 'اندماج عملية المتابعة');
      expect(followOps.single.status, 'done');

      await expectLater(
        () => repo.follow('user-1'),
        throwsArgumentError,
        reason: 'منع متابعة الذات عبر المستودع',
      );
    });

    test('unfollow بلا متابعة مسبقة: لا صف محذوف ⇒ لا طابور ⇒ لا انحراف للعدادات',
        () async {
      env = await newEnv();
      final repo = env.locator.socialRepository..currentUserId = 'user-1';

      await repo.unfollow('poet-1');

      expect(await repo.followingCount('user-1'), 0);
      expect(
        env.cloud.calls.where((c) => c.startsWith('unfollow:')),
        isEmpty,
      );
      final queue = await env.queueRows();
      expect(queue.where((q) => q.entityType == 'follow'), isEmpty);
    });

    test('follow ثم unfollow: العودة للصفر + رفع create و delete عبر الطابور',
        () async {
      env = await newEnv();
      final repo = env.locator.socialRepository..currentUserId = 'user-1';

      await repo.follow('poet-1');
      await repo.unfollow('poet-1');

      expect(await repo.isFollowing('poet-1'), isFalse);
      expect(await repo.followingCount('user-1'), 0);
      expect(env.cloud.calls, contains('follow:user-1:poet-1'));
      expect(env.cloud.calls, contains('unfollow:user-1:poet-1'));
    });
  });

  group('Follow — القوائم المحلية', () {
    test('fetchFollowersPage: hydrate بالهوية + followedByMe + pagination',
        () async {
      env = await newEnv();
      final repo = env.locator.socialRepository..currentUserId = 'user-1';

      // تابعان أنشآ متابعة للشاعر poet-1 محليًا (دون عبر السحابة)
      // المستخدم الحالي user-1 يتابع poet-1
      await repo.follow('poet-1');

      final page = await repo.fetchFollowersPage('poet-1',
          limit: 20, offset: 0);
      expect(page, hasLength(1));
      expect(page.single.userId, 'user-1');
      expect(page.single.followedByMe, isFalse); // لا أتابع نفسي
      expect(page.single.isUnknown, isFalse);   // user-1 موجود محليًا (بذرة الاختبار)
    });

    test('fetchFollowingPage: من يتابعهم user-1 — مرتبة الأحدث أولًا', () async {
      env = await newEnv();
      final repo = env.locator.socialRepository..currentUserId = 'user-1';

      // أنشئ follow من user-1 → poet-1 محليًا
      await repo.follow('poet-1');
      final page = await repo.fetchFollowingPage('user-1',
          limit: 20, offset: 0);
      expect(page, hasLength(1));
      expect(page.single.userId, 'poet-1');
    });

    test('fetchFollowersPage مع query: ترشيح بلا جلب شامل', () async {
      env = await newEnv();
      final repo = env.locator.socialRepository..currentUserId = 'user-1';

      // أضف اسمًا للبذرة حتى يطابق ترشيح البحث المحلي
      await (env.db.update(env.db.users)
            ..where((u) => u.id.equals('user-1')))
          .write(const UsersCompanion(name: Value('مستخدم تجريبي')));
      await repo.follow('poet-1');
      final hit = await repo.fetchFollowersPage('poet-1',
          limit: 20, offset: 0, query: 'تجريبي');
      expect(hit, hasLength(1));
      final miss = await repo.fetchFollowersPage('poet-1',
          limit: 20, offset: 0, query: 'zzz_no_match');
      expect(miss, isEmpty);
    });
  });

  group('Follow — خلاصة المتابَعون', () {
    test('تظهر قصائد من أتابعهم وتختفي عند الإلغاء', () async {
      env = await newEnv();
      final social = env.locator.socialRepository..currentUserId = 'user-1';
      final poems = env.locator.poemsRepository;
      // أنشئ القصيدة كمالك (poemsRepository مُعدّ مسبقًا على poet-1)
      await poems.createPoem(
          samplePoem(id: 'poem-following-1', poetId: 'poet-1'));
      // التغذية تتبع المستخدم الحالي في social/repo — بدّل للمستخدم المُتابِع
      poems.currentUserId = 'user-1';

      final before = await poems.watchFollowingFeed(limit: 20).first;
      expect(before.where((p) => p.id == 'poem-following-1'), isEmpty,
          reason: 'لست أتابع الشاعر بعد ⇒ لا قصيدة في خلاصتي');

      await social.follow('poet-1');
      final during = await poems.watchFollowingFeed(limit: 20).first;
      expect(during.map((p) => p.id), contains('poem-following-1'),
          reason: 'بعد المتابعة تظهر قصيدة الشاعر في خلاصة متابَعون');

      await social.unfollow('poet-1');
      final after = await poems.watchFollowingFeed(limit: 20).first;
      expect(after.where((p) => p.id == 'poem-following-1'), isEmpty,
          reason: 'إلغاء المتابعة يُخرج القصيدة من الخلاصة');
    });
  });

  group('Follow — الذرّية والاتساق', () {
    test('no double bump عند تكرار follow من حالتين مختلفتين', () async {
      env = await newEnv();
      final repo = env.locator.socialRepository..currentUserId = 'user-1';

      await repo.follow('poet-1');
      await repo.unfollow('poet-1');
      await repo.follow('poet-1');

      expect(await repo.followersCount('poet-1'), 1);
      expect(await repo.followingCount('user-1'), 1);
    });
  });
}
