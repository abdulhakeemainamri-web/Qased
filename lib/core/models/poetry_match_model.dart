import 'dart:convert';

/// نوع الالتزام في المجاراة — موسّع بلا تغيير قاعدة البيانات (`text` عمود).
enum MatchKind {
  weightRhyme('weight_rhyme', 'مجاراة بالوزن والقافية'),
  weight('weight', 'مجاراة بالوزن فقط'),
  rhyme('rhyme', 'مجاراة بالقافية فقط'),
  topic('topic', 'مجاراة في الموضوع والفكرة'),
  free('free', 'مجاراة حرة مستوحاة');

  const MatchKind(this.value, this.label);

  final String value;
  final String label;

  static MatchKind fromValue(String? value) {
    for (final kind in MatchKind.values) {
      if (kind.value == value) return kind;
    }
    return MatchKind.free;
  }
}

/// حالة مقارنة «معلنات الشاعر» — لا حكمًا عَروضيًا آليًا أبدًا.
enum DeclarationCompare { unknown, match, differs }

/// نموذج رباط «المجاراة ← القصيدة الأساس».
///
/// القصيدة نفسها كاملة في جدول `poems` — هذا النموذج **رابط فقط**.
/// الحفظ محلي عبر جدول خام `poetic_replies` (لم تُولَّد DTOs بلا build_runner — قرار موثق).
class PoeticReply {
  const PoeticReply({
    required this.poemId,
    required this.originalPoemId,
    required this.originalAuthorId,
    required this.poetId,
    required this.matchKind,
    this.meter,
    this.rhyme,
    this.rhymeLetter,
    required this.analysisStatus,
    this.analysisResult,
    required this.createdAt,
    required this.updatedAt,
  });

  final String poemId;
  final String originalPoemId;
  final String originalAuthorId;
  final String poetId;
  final MatchKind matchKind;

  /// معلنات الشاعر (اختيارية) — لا تحليل آلي.
  final String? meter;
  final String? rhyme;
  final String? rhymeLetter;

  /// 'not_run' | 'compared' | 'inconclusive' — النتيجة بوصفها ملحقة JSON اختياريًا.
  final String analysisStatus;
  final String? analysisResult;

  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toRow() => {
        'poem_id': poemId,
        'original_poem_id': originalPoemId,
        'original_author_id': originalAuthorId,
        'poet_id': poetId,
        'match_kind': matchKind.value,
        'meter': meter?.trim().isEmpty == true ? null : meter?.trim(),
        'rhyme': rhyme?.trim().isEmpty == true ? null : rhyme?.trim(),
        'rhyme_letter': rhymeLetter?.trim().isEmpty == true
            ? null
            : rhymeLetter?.trim(),
        'analysis_status': analysisStatus,
        'analysis_result': analysisResult,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  static PoeticReply fromRow(Map<String, Object?> row) {
    DateTime ts(Object? v) {
      final millis = v is int ? v : int.tryParse('$v') ?? 0;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }

    return PoeticReply(
      poemId: '${row['poem_id']}',
      originalPoemId: '${row['original_poem_id']}',
      originalAuthorId: '${row['original_author_id']}',
      poetId: '${row['poet_id']}',
      matchKind: MatchKind.fromValue('${row['match_kind']}'),
      meter: row['meter'] as String?,
      rhyme: row['rhyme'] as String?,
      rhymeLetter: row['rhyme_letter'] as String?,
      analysisStatus: '${row['analysis_status']}',
      analysisResult: row['analysis_result'] as String?,
      createdAt: ts(row['created_at']),
      updatedAt: ts(row['updated_at']),
    );
  }
}

/// مقارنة «معلنات» بحتة — ليست تحليلًا عَروضيًا.
/// الغاية: إن صرّح الشاعر بالتزامه بالبحر/الروي كما أُعلن في الأصل (بحث في
/// حمولة معلنة مستقبلًا)، تُعرض النتيجة بوصفها مقارنة معلنات فقط.
DeclarationCompare compareDeclared(String? a, String? b) {
  final x = (a ?? '').trim();
  final y = (b ?? '').trim();
  if (x.isEmpty || y.isEmpty) return DeclarationCompare.unknown;
  return x == y ? DeclarationCompare.match : DeclarationCompare.differs;
}

/// حمولة مسودة «المجاراة» — تُخزَّن JSON داخل DraftModel.mediaPath
/// مع poemType='match' (دون ترحيل قاعدة المسودات).
class MatchDraftPayload {
  const MatchDraftPayload({
    required this.originalPoemId,
    required this.originalAuthorId,
    required this.originalTitle,
    required this.matchKind,
    this.meter,
    this.rhyme,
    this.rhymeLetter,
    this.poemForm,
  });

  final String originalPoemId;
  final String originalAuthorId;
  final String originalTitle;
  final MatchKind matchKind;
  final String? meter;
  final String? rhyme;
  final String? rhymeLetter;

  /// الشكل الشعري المختار للقصيدة المنشورة: 'classical' | 'free' | 'prose'
  /// (اختياري — مسودات سابقة بلا هذا الحقل تُفتح بقيمة افتراضية).
  final String? poemForm;

  String encode() => jsonEncode({
        'v': 1,
        'originalPoemId': originalPoemId,
        'originalAuthorId': originalAuthorId,
        'originalTitle': originalTitle,
        'matchKind': matchKind.value,
        'meter': meter,
        'rhyme': rhyme,
        'rhymeLetter': rhymeLetter,
        'poemForm': poemForm,
      });

  static MatchDraftPayload? decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (map['v'] != 1 || map['originalPoemId'] == null) return null;
      return MatchDraftPayload(
        originalPoemId: '${map['originalPoemId']}',
        originalAuthorId: '${map['originalAuthorId'] ?? ''}',
        originalTitle: '${map['originalTitle'] ?? ''}',
        matchKind: MatchKind.fromValue(map['matchKind'] as String?),
        meter: map['meter'] as String?,
        rhyme: map['rhyme'] as String?,
        rhymeLetter: map['rhymeLetter'] as String?,
        poemForm: map['poemForm'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}
