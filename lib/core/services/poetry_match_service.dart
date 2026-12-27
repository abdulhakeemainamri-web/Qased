import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../models/poetry_match_model.dart';
import 'app_logger.dart';

/// خدمة المجاراة الشعرية — استعلامات SQL خام على جدول `poetic_replies`
/// (خام بقرار موثق — لا يتطلب توليد `app_database.g.dart`).
///
/// كل الدوال تُرجع null/أو قائمة فارغة عند الفشل مع تسجيل الخطأ بدل الرمي،
/// لأن غياب الرباط ليس قاتلاً: الجوابية تبقى قصيدة عادية قابلة للعرض.
class PoetryMatchService {
  PoetryMatchService._() : _testDb = null;

  /// للإنتاج — singleton على قاعدة التطبيق.
  static final PoetryMatchService instance = PoetryMatchService._();

  /// للحقن في اختبارات الوحدة (قاعدة in-memory).
  PoetryMatchService.forTesting(this._testDb);

  final AppDatabase? _testDb;

  AppDatabase get _db => _testDb ?? AppDatabase.instance;

  /// ربط قصيدة (poemId) كمجاراة لقصيدة أخرى (originalPoemId).
  /// Idempotent: الرباط المسبق لا يرمي ولا يُكرَّر (INSERT OR IGNORE).
  /// يُعاد true عند نجاح/وجود الرباط وfalse فقط عند الفشل — لا يرمي.
  Future<bool> linkReply({
    required String poemId,
    required String originalPoemId,
    required String originalAuthorId,
    required String poetId,
    required MatchKind matchKind,
    String? meter,
    String? rhyme,
    String? rhymeLetter,
  }) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final reply = PoeticReply(
        poemId: poemId,
        originalPoemId: originalPoemId,
        originalAuthorId: originalAuthorId,
        poetId: poetId,
        matchKind: matchKind,
        meter: meter?.trim().isEmpty == true ? null : meter?.trim(),
        rhyme: rhyme?.trim().isEmpty == true ? null : rhyme?.trim(),
        rhymeLetter: rhymeLetter?.trim().isEmpty == true ? null : rhymeLetter?.trim(),
        analysisStatus: 'not_run',
        analysisResult: null,
        createdAt: DateTime.fromMillisecondsSinceEpoch(now),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(now),
      );
      final row = reply.toRow();
      await _db.customStatement(
        '''
        INSERT OR IGNORE INTO poetic_replies
          (poem_id, original_poem_id, original_author_id, poet_id, match_kind,
           meter, rhyme, rhyme_letter, analysis_status, analysis_result,
           created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          row['poem_id'], row['original_poem_id'], row['original_author_id'],
          row['poet_id'], row['match_kind'], row['meter'], row['rhyme'],
          row['rhyme_letter'], row['analysis_status'], row['analysis_result'],
          row['created_at'], row['updated_at'],
        ],
      );
      AppLogger.info('🔗 Linked reply $poemId → original $originalPoemId');
      return true;
    } catch (e) {
      AppLogger.info('⚠️ linkReply failed: $e');
      return false;
    }
  }

  /// الرباط لقصيدة معينة (أو null إن لم تكن مجاراة).
  Future<PoeticReply?> replyFor(String poemId) async {
    try {
      final rows = await _db.customSelect(
        'SELECT * FROM poetic_replies WHERE poem_id = ? LIMIT 1',
        variables: [Variable.withString(poemId)],
      ).get();
      if (rows.isEmpty) return null;
      return PoeticReply.fromRow(rows.first.data);
    } catch (e) {
      AppLogger.info('⚠️ replyFor failed: $e');
      return null;
    }
  }

  /// عدد المجاريات لقصيدة أصلية (0 عند الفشل/الغياب).
  Future<int> repliesCountFor(String originalPoemId) =>
      _count('SELECT COUNT(*) AS c FROM poetic_replies WHERE original_poem_id = ?',
          [Variable.withString(originalPoemId)]);

  /// كل مجاريات الأصل مع معرّفاتها بالترتيب الأحدث أولًا — يُعيد poem_ids فقط،
  /// والمعرِض يقرأ النصوص من جدول poems كالمعتاد.
  Future<List<PoeticReply>> repliesFor(String originalPoemId,
      {int limit = 6}) async {
    try {
      final rows = await _db.customSelect(
        'SELECT * FROM poetic_replies WHERE original_poem_id = ? '
        'ORDER BY created_at DESC LIMIT ?',
        variables: [
          Variable.withString(originalPoemId),
          Variable.withInt(limit),
        ],
      ).get();
      return rows.map((r) => PoeticReply.fromRow(r.data)).toList();
    } catch (e) {
      AppLogger.info('⚠️ repliesFor failed: $e');
      return const [];
    }
  }

  /// آخر مجاريات شاعر معيّن (لملفه الشخصي).
  Future<List<PoeticReply>> repliesByPoet(String poetId, {int limit = 5}) async {
    try {
      final rows = await _db.customSelect(
        'SELECT * FROM poetic_replies WHERE poet_id = ? '
        'ORDER BY created_at DESC LIMIT ?',
        variables: [Variable.withString(poetId), Variable.withInt(limit)],
      ).get();
      return rows.map((r) => PoeticReply.fromRow(r.data)).toList();
    } catch (e) {
      AppLogger.info('⚠️ repliesByPoet failed: $e');
      return const [];
    }
  }

  /// كل مجاريات المستخدم لقصيدة محددة (فحص تحويل الواحد؛ عاد عادة null).
  Future<PoeticReply?> myReplyTo(String originalPoemId, String poetId) async {
    try {
      final rows = await _db.customSelect(
        'SELECT * FROM poetic_replies WHERE original_poem_id = ? AND poet_id = ? '
        'ORDER BY created_at DESC LIMIT 1',
        variables: [
          Variable.withString(originalPoemId),
          Variable.withString(poetId),
        ],
      ).get();
      if (rows.isEmpty) return null;
      return PoeticReply.fromRow(rows.first.data);
    } catch (e) {
      AppLogger.info('⚠️ myReplyTo failed: $e');
      return null;
    }
  }

  /// القصائد الأصلية التي مُجاراة لها شفاهة (لملفي الشخصي: «قصائدي التي جُوريت»):
  /// تجمع original_poem_id التي أصلها أنا من جدول poems؟ لا — المؤلف الأصلي
  /// معروف في الرابط نفسه (original_author_id).
  Future<List<PoeticReply>> repliesToMyPoems(String authorId,
      {int limit = 5}) async {
    try {
      final rows = await _db.customSelect(
        'SELECT * FROM poetic_replies WHERE original_author_id = ? '
        'ORDER BY created_at DESC LIMIT ?',
        variables: [Variable.withString(authorId), Variable.withInt(limit)],
      ).get();
      return rows.map((r) => PoeticReply.fromRow(r.data)).toList();
    } catch (e) {
      AppLogger.info('⚠️ repliesToMyPoems failed: $e');
      return const [];
    }
  }

  /// دفعة شارات «مجاراة» لعدّة قصائد (للبحث) — تُرجع المجموعة فقط.
  Future<Set<String>> replyIdsAmong(Iterable<String> poemIds) async {
    final ids = poemIds.toSet().toList();
    if (ids.isEmpty) return {};
    try {
      final placeholders = List.filled(ids.length, '?').join(',');
      final rows = await _db.customSelect(
        'SELECT poem_id FROM poetic_replies WHERE poem_id IN ($placeholders)',
        variables: [for (final id in ids) Variable.withString(id)],
      ).get();
      return rows.map((r) => '${r.data['poem_id']}').toSet();
    } catch (e) {
      AppLogger.info('⚠️ replyIdsAmong failed: $e');
      return {};
    }
  }

  // ==================== «ساحة المجاراة» (محمولة عبر الوسم) ====================
  //
  // كل مجاريات «تُكتب بوسم مجاراة» (`tags` عمود JSON على poems) — والوسم
  // يزامن مع القصيدة نفسها فيصلك حتى ما جُوري على جهاز آخر.
  // الإغناء (نوع المجاراة/الأصل) ما زال يربط محليًا فقط عبر poetic_replies.

  static const String _replyTagLike = '%مجاراة%';

  /// معرّفات الجوابيات (القصائد الموسومة «مجاراة») مرتبة ومُرقّمة.
  /// [poemType] اختياري: 'classical' | 'free' | 'prose' — null = الكل.
  /// [sort]: 'createdAt' (الافتراضي) | 'likes'.
  Future<List<String>> recentReplyPoemIds({
    int limit = 20,
    int offset = 0,
    String? poemType,
    String sort = 'createdAt',
  }) async {
    try {
      final order = sort == 'likes'
          ? 'likes_count DESC, created_at DESC'
          : 'created_at DESC';
      final typeClause = poemType == null ? '' : 'AND poem_type = ?';
      final vars = <Variable>[Variable.withString(_replyTagLike)];
      if (poemType != null) vars.add(Variable.withString(poemType));
      vars.add(Variable.withInt(limit));
      vars.add(Variable.withInt(offset));
      final rows = await _db.customSelect(
        'SELECT id FROM poems '
        'WHERE tags LIKE ? AND is_deleted = 0 $typeClause '
        'ORDER BY $order LIMIT ? OFFSET ?',
        variables: vars,
      ).get();
      return rows.map((r) => '${r.data['id']}').toList();
    } catch (e) {
      AppLogger.info('⚠️ recentReplyPoemIds failed: $e');
      return const [];
    }
  }

  /// عدد كل الجوابيات المعروفة على الجهاز (لعنوان الساحة).
  Future<int> countReplyPoems({String? poemType}) async {
    final typeClause = poemType == null ? '' : ' AND poem_type = ?';
    final vars = <Variable>[Variable.withString(_replyTagLike)];
    if (poemType != null) vars.add(Variable.withString(poemType));
    return _count(
      'SELECT COUNT(*) AS c FROM poems WHERE tags LIKE ? AND is_deleted = 0$typeClause',
      vars,
    );
  }

  /// جوابيات هذا الأسبوع (آخر ٧ أيام) على الجهاز.
  Future<int> repliesThisWeekCount() async {
    final since = DateTime.now()
        .subtract(const Duration(days: 7))
        .millisecondsSinceEpoch;
    return _count(
      'SELECT COUNT(*) AS c FROM poems '
      'WHERE tags LIKE ? AND is_deleted = 0 AND created_at > ?',
      [Variable.withString(_replyTagLike), Variable.withInt(since)],
    );
  }

  /// حذف رباط المجاراة لقصيدة (عند حذف القصيدة نفسها).
  /// لا يحذف أي بيانات للقصيدة — القصيدة تُدار من جداول poems كالمعتاد.
  Future<void> unlinkReply(String poemId) async {
    try {
      await _db.customStatement(
        'DELETE FROM poetic_replies WHERE poem_id = ?',
        [poemId],
      );
      AppLogger.info('🔗 Unlinked reply $poemId');
    } catch (e) {
      AppLogger.info('⚠️ unlinkReply failed: $e');
    }
  }

  Future<int> _count(String sql, List<Variable> vars) async {
    try {
      final rows = await _db.customSelect(sql, variables: vars).get();
      if (rows.isEmpty) return 0;
      final raw = rows.first.data.values.first;
      return raw is int ? raw : int.tryParse('$raw') ?? 0;
    } catch (e) {
      AppLogger.info('⚠️ count failed: $e');
      return 0;
    }
  }
}
