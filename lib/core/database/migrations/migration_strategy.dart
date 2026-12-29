import 'package:drift/drift.dart';

import '../app_database.dart';

/// استراتيجية ترحيل قاعدة البيانات المحلية
///
/// القواعد:
/// - `onCreate`: إنشاء كل الجداول + الفهارس المخصصة (SQL مخصّص)
/// - `onUpgrade`: خطوات مرقّمة `if (from < N)` — كل schema version جديد
///   يضيف كتلة واحدة لا تُعدَّل أبدًا بعد نشرها (قابلة للاختبار)
/// - لا حذف أعمدة/جداول في الترحيل — فقط إضافة/توسيع
/// - `beforeOpen`: تشغيل PRAGMAs الأمنية على كل اتصال
class QasedMigration {
  QasedMigration._();

  static MigrationStrategy strategy(AppDatabase db) => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createCustomIndexes(db);
        },
        onUpgrade: (m, from, to) async {
          // === خطوات الترحيل (كل إصدار كتلة واحدة لا تُعدَّل بعد نشرها) ===
          if (from < 2) {
            // v2: زمن آخر محاولة إرسال — أساس التأخير الأُسّي في SyncManager
            await m.addColumn(db.syncQueue, db.syncQueue.lastAttemptAt);
          }
        },
        beforeOpen: (details) async {
          // حماية سلامة البيانات على كل اتصال
          await db.customStatement('PRAGMA foreign_keys = ON');
          await db.customStatement('PRAGMA synchronous = NORMAL');
          // جدول المجاراة الشعرية — خام (raw SQL) بقرار موثق:
          // يعمل دون توليد app_database.g.dart (لا build_runner في البيئة)،
          // لا يغيّر schema_version، وIF NOT EXISTS يجعله idempotent.
          await db.customStatement('''
            CREATE TABLE IF NOT EXISTS poetic_replies (
              poem_id TEXT PRIMARY KEY REFERENCES poems(id) ON DELETE CASCADE,
              original_poem_id TEXT NOT NULL REFERENCES poems(id) ON DELETE CASCADE,
              original_author_id TEXT NOT NULL,
              poet_id TEXT NOT NULL,
              match_kind TEXT NOT NULL DEFAULT 'free'
                CHECK (match_kind IN ('weight_rhyme','weight','rhyme','topic','free')),
              meter TEXT,
              rhyme TEXT,
              rhyme_letter TEXT,
              analysis_status TEXT NOT NULL DEFAULT 'not_run'
                CHECK (analysis_status IN ('not_run','compared','inconclusive')),
              analysis_result TEXT,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await db.customStatement(
            'CREATE INDEX IF NOT EXISTS idx_poetic_replies_original '
            'ON poetic_replies(original_poem_id)',
          );
          await db.customStatement(
            'CREATE INDEX IF NOT EXISTS idx_poetic_replies_poet '
            'ON poetic_replies(poet_id)',
          );
          // جدول أبعاد الوسائط — خام (raw SQL) بنفس نمط poetic_replies:
          // يعمل دون توليد app_database.g.dart، لا يغيّر schema_version،
          // وIF NOT EXISTS يجعله idempotent. يربط كل قصيدة بأبعاد الفيديو
          // ومدته وحجمه لعرض مستقر دون تهيئة المشغّل قبل أوانها.
          await db.customStatement('''
            CREATE TABLE IF NOT EXISTS poem_media_meta (
              poem_id TEXT PRIMARY KEY REFERENCES poems(id) ON DELETE CASCADE,
              width INTEGER,
              height INTEGER,
              aspect_ratio REAL,
              duration_ms INTEGER,
              file_size INTEGER,
              updated_at INTEGER NOT NULL
            )
          ''');
        },
      );

  /// فهارس مخصصة لا يولّدها Drift تلقائيًا
  static Future<void> _createCustomIndexes(AppDatabase db) async {
    // فهرس فريد جزئي: صف نشط واحد فقط لكل (كيان، عملية)
    // → دمج العمليات المتكررة على نفس الكيان عند الإنشاء
    // (يفرض على طبقة الإنتاج استخدام upsert عند التسجيل في الطابور)
    await db.customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_sync_queue_active '
      'ON sync_queue (entity_type, entity_id, operation) '
      "WHERE status IN ('pending', 'running')",
    );

    // فهرس البحث النصي الأساسي (يُوسَع لاحقًا بـ FTS5 عند الحاجة)
    await db.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_poems_content '
      'ON poems (title, content)',
    );
  }
}
