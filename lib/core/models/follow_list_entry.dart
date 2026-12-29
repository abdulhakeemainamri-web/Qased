/// صف جاهز للعرض في قوائم المتابعين/المتابَعين — لا حاجة لسجل users كامل.
/// مستخدم لم يُنسخ محليًا بعد ← صف بسبب الهوية فقط (name == null) —
/// الواجهة تعرض «مستخدم قاصد» دون اختلاق أسماء.
class FollowListEntry {
  const FollowListEntry({
    required this.userId,
    required this.name,
    required this.username,
    required this.avatar,
    required this.bio,
    required this.followersCount,
    required this.createdAt,
    required this.followedByMe,
    required this.isUnknown,
  });

  /// معرّف المستخدم الحقيقي — مفتاح كل العلاقات (لا الاسم).
  final String userId;

  /// الاسم المعروض؛ null = غير منسوخ محليًا بعد.
  final String? name;
  final String? username;
  final String? avatar;
  final String? bio;
  final int? followersCount;

  /// وقت تكوين علاقة المتابعة (epoch ms UTC) — ترتيب القائمة.
  final int createdAt;

  /// هل أتابع هذا الحساب حاليًا (يُشغّل زر المتابعة مباشرة دون استعلام إضافي).
  final bool followedByMe;

  /// true = صف بلا بيانات مستخدم محلية (يحتاج نسخ عند توفر الشبكة).
  final bool isUnknown;

  /// الاسم المعروض النهائي — لا أسماء وهمية غير «مستخدم قاصد».
  String get displayName => (name != null && name!.trim().isNotEmpty)
      ? name!.trim()
      : 'مستخدم قاصد';
}
