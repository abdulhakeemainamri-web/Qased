/// نموذج التعليق — بلا أي اعتماد على Firebase (التواريخ ISO-8601 نصية
/// في JSON: متوافقة مع SQLite/PostgreSQL وتخزين SharedPreferences).
class CommentModel {
  final String id;
  final String poemId;
  final String userId;
  final String userName;
  final String? userImage;
  final String content;
  final DateTime createdAt;
  final List<String> likes; // IDs من المستخدمين اللي عجبهم التعليق
  final List<CommentModel> replies; // الردود على التعليق

  CommentModel({
    required this.id,
    required this.poemId,
    required this.userId,
    required this.userName,
    this.userImage,
    required this.content,
    required this.createdAt,
    this.likes = const [],
    this.replies = const [],
  });

  // تحويل من JSON
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      poemId: json['poemId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      userImage: json['userImage'] as String?,
      content: json['content'] as String,
      createdAt: parseCommentDate(json['createdAt']) ?? DateTime.now(),
      likes: List<String>.from(json['likes'] as List? ?? []),
      replies: (json['replies'] as List?)
              ?.map((r) => CommentModel.fromJson(r as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  // تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'poemId': poemId,
      'userId': userId,
      'userName': userName,
      'userImage': userImage,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
      'replies': replies.map((r) => r.toJson()).toList(),
    };
  }

  // نسخ مع تعديل
  CommentModel copyWith({
    String? id,
    String? poemId,
    String? userId,
    String? userName,
    String? userImage,
    String? content,
    DateTime? createdAt,
    List<String>? likes,
    List<CommentModel>? replies,
  }) {
    return CommentModel(
      id: id ?? this.id,
      poemId: poemId ?? this.poemId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      replies: replies ?? this.replies,
    );
  }

  // عدد الإعجابات
  int get likesCount => likes.length;

  // عدد الردود
  int get repliesCount => replies.length;

  String getValidAvatarUrl() {
    final raw = (userImage ?? '').trim();
    if (raw.isEmpty || raw == 'null') return '';
    if (raw.startsWith('file://')) {
      try {
        return Uri.parse(raw).toFilePath();
      } catch (_) {
        return '';
      }
    }
    // رابط شبكة أو مسار ملف محلي دائم — كلاهما صورة حقيقية تُعرض.
    if (raw.startsWith('http://') ||
        raw.startsWith('https://') ||
        raw.contains('/')) {
      return raw;
    }
    return '';
  }
}

/// تحليل تاريخ مرن (ISO نصي | epoch ms | DateTime) — بلا Timestamp.
DateTime? parseCommentDate(dynamic value) {
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  return null;
}
