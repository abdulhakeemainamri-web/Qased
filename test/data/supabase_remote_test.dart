import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:qased/core/config/supabase_config.dart';
import 'package:qased/core/data/datasources/remote/supabase_remote_data_sources.dart';
import 'package:qased/core/data/mappers/supabase_row_mappers.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';
import 'package:qased/core/services/storage_upload_service.dart';
import 'package:qased/core/services/supabase_service.dart';

/// اختبارات طبقة Supabase البعيدة (المرحلة S1):
/// 1) البوابة: بلا قيم بيئة → أي نداء سحابي يرمي استثناء صريح (لا اتصال
///    صامت، لا محاولة وهمية) — والتطبيق المحلي يستمر بلا تأثر.
/// 2) خرائط الصفوف: نماذج التطبيق ↔ صفوف PostgreSQL (snake_case + epoch ms).
void main() {
  group('البوابة (Supabase غير مفعّل في الاختبارات)', () {
    test('isConfigured == false بدون قيم بيئة', () {
      expect(SupabaseConfig.isConfigured, isFalse);
    });

    test('استثناء البوابة يحمل رسالة عربية واضحة', () {
      expect(
        const SupabaseNotConfiguredException().toString(),
        contains('Supabase غير مفعّل'),
      );
    });

    test('كل المصادر السبعة ترمي SupabaseNotConfiguredException', () async {
      final calls = <Future<void> Function()>[
        () async => SupabasePoemsRemote().getAllPoems(),
        () async => SupabasePoemsRemote().getPoem('p1'),
        () async => SupabasePoemsRemote().getPoetPoems('u1'),
        () async => SupabasePoemsRemote().searchPoems('شعر'),
        () async => SupabaseUsersRemote().getUser('u1'),
        () async => SupabaseUsersRemote().searchUsers('أ'),
        () async => SupabaseCommentsRemote().getComments('p1'),
        () async => SupabaseInteractionsRemote().likePoem('p1', 'u1'),
        () async => SupabaseInteractionsRemote().follow('u1', 'u2'),
        () async => SupabaseArchiveRemote().getNotes(),
        () async => SupabaseNotificationsRemote().getNotifications('u1'),
        () async => SupabaseSettingsRemote().getSettings('u1'),
      ];

      for (final call in calls) {
        await expectLater(
          call(),
          throwsA(isA<SupabaseNotConfiguredException>()),
        );
      }
    });

    test('SupabaseService.initialize() يعود false ولا يرمي عند عدم التفعيل',
        () async {
      final ok = await SupabaseService().initialize();
      expect(ok, isFalse);
      expect(SupabaseService().isReady, isFalse);
    });

    test('بوابة رفع الملفات (Storage) ترمي قبل لمس أي ملف', () async {
      await expectLater(
        StorageUploadService().upload(
          file: File('/nonexistent/any.mp3'),
          folder: 'audios/p1',
        ),
        throwsA(isA<SupabaseNotConfiguredException>()),
      );
      await expectLater(
        StorageUploadService().uploadProfilePhoto(
          File('/nonexistent/any.jpg'),
          'u1',
        ),
        throwsA(isA<SupabaseNotConfiguredException>()),
      );
    });
  });

  group('خرائط صفوف القصائد', () {
    final poem = PoemModel(
      id: 'poem-9',
      poetId: 'poet-3',
      poetName: 'المتنبي',
      poetImage: 'https://x/img.png',
      title: 'أنا الذي نظر الأعمى إلى أدبي',
      content: 'حتى إذا بلغتُ تكاملَ مِني',
      poemType: PoemType.classical,
      audioUrl: 'https://x/a.mp3',
      videoUrl: null,
      backgroundMusic: null,
      tags: const ['حكمة', 'فخر'],
      createdAt: DateTime.utc(2026, 3, 1, 12),
      likesCount: 7,
      commentsCount: 2,
      sharesCount: 1,
      viewsCount: 15,
    );

    test('poemToRow: snake_case + epoch ms + tags JSON + نوع القيد', () {
      final row = poemToRow(poem);
      expect(row['id'], 'poem-9');
      expect(row['poet_id'], 'poet-3');
      expect(row['poem_type'], 'classical');
      expect(row['media_type'], 'audio');
      expect(row['created_at'], DateTime.utc(2026, 3, 1, 12).millisecondsSinceEpoch);
      expect(row['tags'], '["حكمة","فخر"]');
      expect(row['likes_count'], 7);
      expect(row['sync_status'], 'synced');
      expect(row['is_deleted'], false);
      // أعمدة لا تملكها النماذج → تُترك لقيمها الافتراضية في SQL
      expect(row.containsKey('description'), isFalse);
      expect(row.containsKey('visibility'), isFalse);
    });

    test('poemToRow ←→ poemFromRow يحفظ الحقول الأساسية', () {
      final back = poemFromRow(poemToRow(poem));
      expect(back.id, poem.id);
      expect(back.poetId, poem.poetId);
      expect(back.title, poem.title);
      expect(back.poemType, PoemType.classical);
      expect(back.tags, poem.tags);
      expect(back.createdAt.millisecondsSinceEpoch,
          poem.createdAt.millisecondsSinceEpoch);
      expect(back.likesCount, 7);
      expect(back.commentsCount, 2);
      // حالة المستخدم الحالي لا توجد في السحابة → false دائمًا
      expect(back.isLiked, isFalse);
      expect(back.isSaved, isFalse);
    });

    test('poemUpdateFields يغطي نفس حقول Firebase القديمة (محتوى فقط)', () {
      final f = poemUpdateFields(poem);
      expect(
        f.keys.toSet(),
        containsAll([
          'title',
          'content',
          'tags',
          'audio_url',
          'video_url',
          'background_music',
          'updated_at',
          'sync_status',
        ]),
      );
      expect(f.containsKey('likes_count'), isFalse); // العدّاد عبر RPC فقط
    });
  });

  group('خرائط صفوف المستخدمين', () {
    final user = UserModel(
      id: 'u-1',
      name: 'نزار قباني',
      email: 'n@example.com',
      profileImage: 'https://x/p.png',
      avatar: '',
      userType: UserType.poet,
      bio: 'شاعر',
      poeticSchools: const ['الحر'],
      createdAt: DateTime.utc(2026, 1, 5),
      joinedAt: DateTime.utc(2026, 1, 6),
      followersCount: 10,
      awards: const ['جائزة'],
      country: 'سوريا',
    );

    test('userToRow ←→ userFromRow مع مكافأة null وقوائم JSON', () {
      final row = userToRow(user);
      expect(row['user_type'], 'poet');
      expect(row['poetic_schools'], '["الحر"]');
      expect(row['awards'], '["جائزة"]');
      expect(row['joined_at'], isNotNull);

      final back = userFromRow(row);
      expect(back.id, 'u-1');
      expect(back.userType, UserType.poet);
      expect(back.poeticSchools, const ['الحر']);
      expect(back.awards, const ['جائزة']);
      expect(back.followersCount, 10);
      expect(back.country, 'سوريا');
    });

    test('userToRow مع مكافأة null → awards null', () {
      final bare = UserModel(
        id: 'u-2',
        name: 'قارئ',
        email: '',
        avatar: '',
        userType: UserType.reader,
        createdAt: DateTime.utc(2026, 2, 1),
      );
      expect(userToRow(bare)['awards'], isNull);
      expect(userToRow(bare)['user_type'], 'reader');
      expect(userFromRow(userToRow(bare)).awards, isNull);
    });
  });

  group('خرائط التعليقات والأرشيف والإشعارات', () {
    test('commentToRow ←→ commentFromRow مع الإعجابات المضمّنة', () {
      final c = CommentModel(
        id: 'c-1',
        poemId: 'p-1',
        userId: 'u-1',
        userName: 'نعمان',
        content: 'ما أجمل!',
        createdAt: DateTime.utc(2026, 4, 1),
        likes: const ['u-2', 'u-3'],
      );

      final row = commentToRow(c);
      expect(row['poem_id'], 'p-1');
      expect(row['likes_count'], 2);

      final withLikes = {
        ...row,
        'comment_likes': [
          {'user_id': 'u-2'},
          {'user_id': 'u-3'},
        ],
      };
      final back = commentFromRow(withLikes);
      expect(back.id, 'c-1');
      expect(back.likes, const ['u-2', 'u-3']);
      expect(back.likesCount, 2);
    });

    test('noteToRow ←→ noteFromRow يحفظ التعدادات النصية', () {
      final note = PoetryNote(
        id: 'n-1',
        userId: 'u-1',
        title: 'فكرة',
        content: 'نص',
        type: NoteType.idea,
        category: NoteCategory.love,
        createdAt: DateTime.utc(2026, 5, 1),
        updatedAt: DateTime.utc(2026, 5, 2),
        tags: const ['شفق'],
        isFavorite: true,
        relatedPoemIds: const ['p-1'],
      );

      final row = noteToRow(note);
      expect(row['note_type'], 'idea');
      expect(row['note_category'], 'love');
      expect(row['related_poem_ids'], '["p-1"]');

      final back = noteFromRow(row);
      expect(back.type, NoteType.idea);
      expect(back.category, NoteCategory.love);
      expect(back.isFavorite, isTrue);
      expect(back.relatedPoemIds, const ['p-1']);
    });

    test('notificationFromRow يقرأ أعمدة SQL', () {
      final item = notificationFromRow({
        'id': 'nt-1',
        'recipient_id': 'u-1',
        'sender_id': 'u-2',
        'notification_type': 'like',
        'reference_id': 'p-1',
        'title': 'إعجاب',
        'body': 'أعجب أحد بقصيدتك',
        'content': null,
        'is_read': false,
        'created_at': DateTime.utc(2026, 6, 1).millisecondsSinceEpoch,
      });
      expect(item.type, 'like');
      expect(item.referenceId, 'p-1');
      expect(item.isRead, isFalse);
      expect(item.createdAt.millisecondsSinceEpoch,
          DateTime.utc(2026, 6, 1).millisecondsSinceEpoch);
    });
  });

  group('معرّفات التفاعل الحتمية والبحث', () {
    test('نفس المدخلات → نفس المعرّف (idempotent)', () {
      expect(likeRowId('p1', 'u1'), likeRowId('p1', 'u1'));
      expect(likeRowId('p1', 'u1'), isNot(likeRowId('p2', 'u1')));
      expect(followRowId('a', 'b'), 'fl_a_b');
      expect(commentLikeRowId('c1', 'u1'), 'cl_c1_u1');
    });

    test('sanitizeSearchQuery يزيل رموز or() المحتملة', () {
      expect(sanitizeSearchQuery('أ,ب (ج)'), 'أ ب ج');
      expect(sanitizeSearchQuery('  '), isEmpty);
      expect(sanitizeSearchQuery('100%'), '100');
    });
  });
}
