import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/models/poetry_match_model.dart';
import 'package:qased/core/services/poetry_match_service.dart';

import '../database/database_test_base.dart';

/// اختبارات منطقية خالصة + خدمة المجاراة على قاعدة in-memory.
/// (لا شبكة، لا ملفات، لا منصات — تعمل بلا Flutter channel)
void main() {
  const t0 = 1735689600000; // 2025-01-01 UTC

  group('compareDeclared (مقارنة معلنات — لا حكم عَروضي)', () {
    test('فارغ في أي طرف ⇒ unknown', () {
      expect(compareDeclared(null, null), DeclarationCompare.unknown);
      expect(compareDeclared('الطويل', null), DeclarationCompare.unknown);
      expect(compareDeclared(null, 'الطويل'), DeclarationCompare.unknown);
      expect(compareDeclared('   ', 'الطويل'), DeclarationCompare.unknown);
    });

    test('متطابق (بعد التشذيب) ⇒ match', () {
      expect(compareDeclared('الطويل', 'الطويل'), DeclarationCompare.match);
      expect(compareDeclared('  الهزج  ', 'الهزج'), DeclarationCompare.match);
    });

    test('مختلف ⇒ differs (ولا يُدّعى حكم)', () {
      expect(compareDeclared('الطويل', 'الكامل'), DeclarationCompare.differs);
    });
  });

  group('MatchKind', () {
    test('fromValue — قيمة معروفة تُستعاد', () {
      for (final kind in MatchKind.values) {
        expect(MatchKind.fromValue(kind.value), kind);
      }
    });

    test('fromValue — قيمة مجهولة/فارغة ⇒ free', () {
      expect(MatchKind.fromValue('unknown_kind'), MatchKind.free);
      expect(MatchKind.fromValue(''), MatchKind.free);
      expect(MatchKind.fromValue(null), MatchKind.free);
    });
  });

  group('MatchDraftPayload', () {
    const payload = MatchDraftPayload(
      originalPoemId: 'orig1',
      originalAuthorId: 'author1',
      originalTitle: 'على بحر الخفيف',
      matchKind: MatchKind.weightRhyme,
      meter: 'الخفيف',
      rhyme: 'مضمومة على الراء',
      rhymeLetter: 'ر',
      poemForm: 'classical',
    );

    test('encode/decode roundtrip', () {
      final restored = MatchDraftPayload.decode(payload.encode());
      expect(restored, isNotNull);
      expect(restored!.originalPoemId, 'orig1');
      expect(restored.originalAuthorId, 'author1');
      expect(restored.originalTitle, 'على بحر الخفيف');
      expect(restored.matchKind, MatchKind.weightRhyme);
      expect(restored.meter, 'الخفيف');
      expect(restored.rhyme, 'مضمومة على الراء');
      expect(restored.rhymeLetter, 'ر');
      expect(restored.poemForm, 'classical');
    });

    test('decode يرفض JSON تالف/فارغ/نسخة غير معروفة', () {
      expect(MatchDraftPayload.decode(null), isNull);
      expect(MatchDraftPayload.decode(''), isNull);
      expect(MatchDraftPayload.decode('{not json'), isNull);
      expect(MatchDraftPayload.decode('{"v":2,"originalPoemId":"x"}'), isNull);
      expect(MatchDraftPayload.decode('{"v":1}'), isNull);
      expect(MatchDraftPayload.decode('[1,2,3]'), isNull);
    });

    test('decode يتسامح مع معلنات غائبة (اختيارية)', () {
      final json = jsonEncode({
        'v': 1,
        'originalPoemId': 'o',
        'originalAuthorId': 'a',
        'originalTitle': 't',
        'matchKind': 'topic',
      });
      final restored = MatchDraftPayload.decode(json);
      expect(restored, isNotNull);
      expect(restored!.matchKind, MatchKind.topic);
      expect(restored.meter, isNull);
      expect(restored.poemForm, isNull);
    });

    test('encode لا يرمي على معلنات فارغة', () {
      final bare = MatchDraftPayload(
        originalPoemId: 'o',
        originalAuthorId: 'a',
        originalTitle: '',
        matchKind: MatchKind.free,
      );
      final restored = MatchDraftPayload.decode(bare.encode());
      expect(restored, isNotNull);
    });
  });

  group('PoeticReply — toRow/fromRow roundtrip', () {
    test('يحفظ الحقول كما هي (بما فيها الاختيارية)', () {
      final reply = PoeticReply(
        poemId: 'reply1',
        originalPoemId: 'orig1',
        originalAuthorId: 'author1',
        poetId: 'poet1',
        matchKind: MatchKind.rhyme,
        meter: 'الوافر',
        rhyme: null,
        rhymeLetter: 'ب',
        analysisStatus: 'not_run',
        analysisResult: null,
        createdAt: DateTime.fromMillisecondsSinceEpoch(t0),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(t0 + 5000),
      );
      final restored = PoeticReply.fromRow(reply.toRow());
      expect(restored.poemId, reply.poemId);
      expect(restored.originalPoemId, reply.originalPoemId);
      expect(restored.originalAuthorId, reply.originalAuthorId);
      expect(restored.poetId, reply.poetId);
      expect(restored.matchKind, MatchKind.rhyme);
      expect(restored.meter, 'الوافر');
      expect(restored.rhyme, isNull);
      expect(restored.rhymeLetter, 'ب');
      expect(restored.analysisStatus, 'not_run');
      expect(
          restored.createdAt.millisecondsSinceEpoch, t0);
    });
  });

  group('PoetryMatchService — قاعدة in-memory', () {
    late AppDatabase db;
    late PoetryMatchService service;

    Future<void> insertPoem(String id, String poetId,
        {bool reply = false, int createdAtMs = t0}) async {
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: id,
            poetId: poetId,
            title: 'عنوان $id',
            content: 'محتوى $id',
            tags: Value(reply ? '["مجاراة"]' : '[]'),
            createdAt: createdAtMs,
            updatedAt: createdAtMs,
          ));
    }

    Future<void> link(String replyId, String originalId, String authorId,
        String poetId, {DateTime? at}) async {
      final ok = await service.linkReply(
        poemId: replyId,
        originalPoemId: originalId,
        originalAuthorId: authorId,
        poetId: poetId,
        matchKind: MatchKind.weightRhyme,
        meter: 'الطويل',
      );
      expect(ok, isTrue);
    }

    setUp(() async {
      db = createTestDatabase();
      service = PoetryMatchService.forTesting(db);
      await insertPoem('orig1', 'author1');
      await insertPoem('orig2', 'author2');
      await insertPoem('reply1', 'poet1');
      await insertPoem('reply2', 'poet1');
      await insertPoem('reply3', 'poet2');
    });

    tearDown(() => db.close());

    test('beforeOpen أنشأ جدول poetic_replies والفهرسين', () async {
      final tables = await existingTables(db);
      expect(tables, contains('poetic_replies'));
      final indexes = await existingIndexes(db);
      expect(indexes, contains('idx_poetic_replies_original'));
      expect(indexes, contains('idx_poetic_replies_poet'));
    });

    test('الربط + القراءة + العدّادات', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      await link('reply2', 'orig1', 'author1', 'poet1');
      await link('reply3', 'orig1', 'author1', 'poet2');

      expect(await service.repliesCountFor('orig1'), 3);
      expect(await service.repliesCountFor('orig2'), 0);

      final replies = await service.repliesFor('orig1', limit: 10);
      expect(replies.map((r) => r.poemId).toSet(),
          {'reply1', 'reply2', 'reply3'});
      expect(repliesForKinds(replies),
          everyElement(MatchKind.weightRhyme));

      final limited = await service.repliesFor('orig1', limit: 2);
      expect(limited.length, 2);
    });

    test('الربط المكرر Idempotent (INSERT OR IGNORE)', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      await link('reply1', 'orig1', 'author1', 'poet1');
      expect(await service.repliesCountFor('orig1'), 1);
    });

    test('replyFor/myReplyTo — تمييز المجاراة وغيرها', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      expect((await service.replyFor('reply1'))?.originalPoemId, 'orig1');
      expect(await service.replyFor('orig1'), isNull);

      expect((await service.myReplyTo('orig1', 'poet1'))?.poemId, 'reply1');
      expect(await service.myReplyTo('orig1', 'author1'), isNull);
    });

    test('repliesByPoet — «مجارَياتي»', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      await link('reply2', 'orig2', 'author2', 'poet1');
      await link('reply3', 'orig1', 'author1', 'poet2');

      final mine = await service.repliesByPoet('poet1');
      expect(mine.map((r) => r.poemId).toSet(), {'reply1', 'reply2'});

      final limited = await service.repliesByPoet('poet1', limit: 1);
      expect(limited.length, 1);
    });

    test('repliesToMyPoems — «قصائدي التي جُوريت»', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      await link('reply2', 'orig1', 'author1', 'poet1');
      await link('reply3', 'orig2', 'author2', 'poet2');

      final received = await service.repliesToMyPoems('author1');
      expect(received.map((r) => r.poemId).toSet(), {'reply1', 'reply2'});

      expect((await service.repliesToMyPoems('author2')).length, 1);
      expect(await service.repliesToMyPoems('poet1'), isEmpty);
    });

    test('recentReplyPoemIds/countReplyPoems — ساحة المجاراة', () async {
      await insertPoem('replyA', 'poet9', reply: true, createdAtMs: t0 + 3000);
      await insertPoem('replyB', 'poet9', reply: true, createdAtMs: t0 + 4000);
      await insertPoem('plainC', 'poet9');

      expect(await service.countReplyPoems(), 2);
      final ids = await service.recentReplyPoemIds(limit: 10);
      expect(ids.first, 'replyB'); // الأحدث أولًا
      expect(ids.toSet(), {'replyA', 'replyB'});
      expect(ids, isNot(contains('plainC')));

      final page = await service.recentReplyPoemIds(limit: 1, offset: 1);
      expect(page.length, 1);

      expect(await service.repliesThisWeekCount(), 0); // t0 قديم (2025) — يُتوقع الأكثر بعد now
    });

    test('repliesThisWeekCount — جوابيات الأسبوع الحالي', () async {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await insertPoem('recentReply', 'poet9',
          reply: true, createdAtMs: nowMs - 3600 * 1000);
      expect(await service.repliesThisWeekCount(), 1);
    });

    test('recentReplyPoemIds — فلتر النوع والترتيب بالإعجابات', () async {
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'replyLike',
            poetId: 'poet9',
            title: 't',
            content: 'c',
            poemType: const Value('classical'),
            tags: const Value('["مجاراة"]'),
            likesCount: const Value(50),
            createdAt: t0 + 1000,
            updatedAt: t0 + 1000,
          ));
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'replyFree',
            poetId: 'poet9',
            title: 't',
            content: 'c',
            poemType: const Value('free'),
            tags: const Value('["مجاراة"]'),
            likesCount: const Value(5),
            createdAt: t0 + 2000,
            updatedAt: t0 + 2000,
          ));

      expect(await service.countReplyPoems(poemType: 'classical'), 1);
      final classical =
          await service.recentReplyPoemIds(poemType: 'classical');
      expect(classical, ['replyLike']);

      final liked = await service.recentReplyPoemIds(sort: 'likes');
      expect(liked.first, 'replyLike');
    });

    test('replyIdsAmong — دفعة البحث', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      await link('reply3', 'orig1', 'author1', 'poet2');

      expect(await service.replyIdsAmong(['reply1', 'x1', 'reply2', 'reply3']),
          {'reply1', 'reply3'});
      expect(await service.replyIdsAmong(const []), isEmpty);
      expect(await service.replyIdsAmong(['nope']), isEmpty);
    });

    test('unlinkReply يحذف الرباط دون المساس بقصيدتي', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      await service.unlinkReply('reply1');
      expect(await service.replyFor('reply1'), isNull);

      final poem = await (db.select(db.poems)
            ..where((p) => p.id.equals('reply1')))
          .getSingle();
      expect(poem.title, 'عنوان reply1'); // القصيدة نفسها باقية
    });

    test('حذف الأصل يحذف الرباط فقط — الجوابية تبقى مستقلة', () async {
      await link('reply1', 'orig1', 'author1', 'poet1');
      // حذف الأصل كالمعتاد من قبل النظام
      await (db.delete(db.poems)..where((p) => p.id.equals('orig1'))).go();
      expect(await service.replyFor('reply1'), isNull); // CASCADE على الرباط

      final reply = await (db.select(db.poems)
            ..where((p) => p.id.equals('reply1')))
          .getSingleOrNull();
      expect(reply, isNotNull);
      expect(reply!.poetId, 'poet1');
    });
  });
}

Iterable<MatchKind> repliesForKinds(List<PoeticReply> replies) =>
    replies.map((r) => r.matchKind);
