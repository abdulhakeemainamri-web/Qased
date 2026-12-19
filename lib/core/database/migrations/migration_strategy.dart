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
          // === قالب الخطوات (تُفعَّل عند schemaVersion = 2+) ===
          // if (from < 2) {
          //   await m.addColumn(db.poems, db.poems.description);
          //   ...
          // }
          if (from < to) {
            // لا توجد ترحيلات بعد — الإصدار الحالي 1 (إنشاء من الصفر)
          }
        },
        beforeOpen: (details) async {
          // حماية سلامة البيانات على كل اتصال
          await db.customStatement('PRAGMA foreign_keys = ON');
          await db.customStatement('PRAGMA synchronous = NORMAL');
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
