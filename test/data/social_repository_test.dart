import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/models/comment_model.dart';

import 'repository_test_base.dart';

void main() {
  late RepoTestEnv env;

  setUp(() async {
    env = await RepoTestEnv.create();
  });

  tearDown(() {
    env.dispose();
  });

  group('SocialRepository — التفاعلات', () {
    test('likePoem: idempotent — إعادة النقر لا تضاعف العدّاد ولا الطابور',
        () async {
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'poem-1'));
      final repo = env.locator.socialRepository;

      await repo.likePoem('poem-1');
      await repo.likePoem('poem-1');
      await repo.likePoem('poem-1');

      // صف واحد فقط
      final likes = await env.db.select(env.db.likes).get();
      expect(likes, hasLength(1));

      // العدّاد +1 فقط
      final poem = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('poem-1')))
          .getSingle();
      expect(poem.likesCount, 1);

      // الطابور: عملية like واحدة (اندماج) ومرفوعة
      final queue = await env.queueRows();
      final likeOps = queue.where((q) => q.entityType == 'like').toList();
      expect(likeOps, hasLength(1), reason: 'اندماج عمليات الإعجاب المتكررة');
      expect(likeOps.single.status, 'done');
      expect(env.cloud.calls.where((c) => c.startsWith('likePoem:')), hasLength(1));
    });

    test('unlikePoem: إزالة الصف + إنقاص العدّاد + رفع الحذف', () async {
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'poem-1'));
      final repo = env.locator.socialRepository;
      await repo.likePoem('poem-1');
      await repo.unlikePoem('poem-1');

      final likes = await env.db.select(env.db.likes).get();
      expect(likes, isEmpty);

      final poem = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('poem-1')))
          .getSingle();
      expect(poem.likesCount, 0);

      expect(env.cloud.calls, contains('unlikePoem:poem-1:user-1'));
    });

    test('addComment: محلي + عدّاد + رفع بنفس المعرّف', () async {
      final repo = env.locator.socialRepository;
      // القصيدة يجب أن tồnجد للعدّاد (بدون FK للتعليقات لكن العدّاد يستهدفها)
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'poem-c'));

      final comment = CommentModel(
        id: 'comment-uuid-1',
        poemId: 'poem-c',
        userId: 'user-1',
        userName: 'مستخدم',
        content: 'تعليق رائع',
        createdAt: DateTime.utc(2026, 2, 1),
        likes: const [],
        replies: const [],
      );
      await repo.addComment(comment);

      final comments = await env.db.select(env.db.comments).get();
      expect(comments, hasLength(1));
      expect(comments.single.id, 'comment-uuid-1');

      final poem = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('poem-c')))
          .getSingle();
      expect(poem.commentsCount, 1);

      expect(env.cloud.calls, contains('addComment:comment-uuid-1'));
      final queue = await env.queueRows();
      final commentOp =
          queue.firstWhere((q) => q.entityType == 'comment');
      expect(commentOp.status, 'done');
    });

    test('likeComment: payload يحمل poemId المطلوبًا للرفع', () async {
      final repo = env.locator.socialRepository;
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'poem-l'));

      final comment = CommentModel(
        id: 'c-1',
        poemId: 'poem-l',
        userId: 'user-2',
        userName: 'آخر',
        content: '...',
        createdAt: DateTime.utc(2026, 2, 1),
        likes: const [],
        replies: const [],
      );
      await repo.addComment(comment);
      await repo.likeComment('c-1');

      final likes = await env.db.select(env.db.commentLikes).get();
      expect(likes, hasLength(1));

      final commentRow = await (env.db.select(env.db.comments)
            ..where((c) => c.id.equals('c-1')))
          .getSingle();
      expect(commentRow.likesCount, 1);

      // الرفع نُفّذ بنجاح (يحمل poemId من الطابور)
      expect(env.cloud.calls, contains('likeComment:c-1:user-1'));
    });

    test('follow/unfollow: صف متابعة + طابور', () async {
      final repo = env.locator.socialRepository;

      await repo.follow('poet-9');
      expect(await repo.isFollowing('poet-9'), isTrue);

      await repo.unfollow('poet-9');
      expect(await repo.isFollowing('poet-9'), isFalse);

      expect(env.cloud.calls, contains('follow:user-1:poet-9'));
      expect(env.cloud.calls, contains('unfollow:user-1:poet-9'));
    });

    test('refreshComments: السحابة تُدخل synced ولا تعلّل المحلي المعلّق',
        () async {
      final repo = env.locator.socialRepository;
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'poem-r'));

      // تعليق محلي معلّق (فشل رفع)
      env.cloud.failAll = true;
      await repo.addComment(CommentModel(
        id: 'local-pending',
        poemId: 'poem-r',
        userId: 'user-1',
        userName: 'أنا',
        content: 'محلي',
        createdAt: DateTime.utc(2026, 3, 1),
        likes: const [],
        replies: const [],
      ));
      env.cloud.failAll = false;

      // السحابة تعيد تعليقين (آخر + المحلي بنسخة قديمة)
      env.cloud.commentsToReturn = [
        CommentModel(
          id: 'remote-1',
          poemId: 'poem-r',
          userId: 'user-2',
          userName: 'بعيد',
          content: 'سحابي',
          createdAt: DateTime.utc(2026, 3, 2),
          likes: const ['u9'],
          replies: const [],
        ),
      ];

      final result = await repo.refreshComments('poem-r');
      // محلي معلّق + سحابي جديد
      expect(result.map((c) => c.id), containsAll(['local-pending', 'remote-1']));

      final remoteRow = await (env.db.select(env.db.comments)
            ..where((c) => c.id.equals('remote-1')))
          .getSingle();
      expect(remoteRow.syncStatus, 'synced');
      expect(remoteRow.likesCount, 1);

      final localRow = await (env.db.select(env.db.comments)
            ..where((c) => c.id.equals('local-pending')))
          .getSingle();
      expect(localRow.syncStatus, 'pending');
    });

    test('share و view يسجلان محليًا ويرفعان', () async {
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'poem-s'));
      final repo = env.locator.socialRepository;
      await repo.sharePoem('poem-s');
      await repo.recordView('poem-s');

      expect(env.cloud.calls, contains('sharePoem:poem-s:user-1'));
      expect(env.cloud.calls, contains('recordView:poem-s:user-1'));

      final shares = await env.db.select(env.db.shares).get();
      final views = await env.db.select(env.db.views).get();
      expect(shares, hasLength(1));
      expect(views, hasLength(1));
    });
  });
}
