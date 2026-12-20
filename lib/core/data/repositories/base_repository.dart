import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/data/sync/sync_manager.dart';

/// قاعدة المستودعات — الواجهة الوحيدة التي تستخدمها الشاشات/المزودات.
///
/// القواعد:
/// - القراءة: من SQLite (streams محلية) + `refresh()` اختياري للسحب من السحابة
/// - الكتابة: محلي أولًا (معاملة = صف + طابور) ثم محاولة إرسال فورية
/// - لا تلامس الشاشات قاعدة البيانات أو Firebase مباشرة
abstract class BaseRepository {
  BaseRepository({
    required this.db,
    required this.sync,
  });

  final AppDatabase db;
  final SyncManager sync;

  /// معرّف المستخدم الحالي — تضبطه طبقة المصادقة عند تسجيل الدخول
  /// (null = زائر/بدون مصادقة — القراءة المحلية تعمل بغض النظر)
  String? currentUserId;

  /// طلب إرسال الطابور (لا يفشل الكتابة المحلية أبدًا)
  Future<void> requestDrain() => sync.requestDrain();
}
