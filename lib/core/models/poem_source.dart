import '../models/poem_model.dart';

sealed class PoemSource {
  const PoemSource();
}

class PoemModelSource extends PoemSource {
  final PoemModel poem;
  
  const PoemModelSource(this.poem);
}

class PoemJsonSource extends PoemSource {
  final Map<String, dynamic> json;
  
  const PoemJsonSource(this.json);
}

extension PoemSourceExtension on PoemSource {
  String get id => switch (this) {
    PoemModelSource(:final poem) => poem.id,
    PoemJsonSource(:final json) => json['id'] as String,
  };
  
  String get title => switch (this) {
    PoemModelSource(:final poem) => poem.title,
    PoemJsonSource(:final json) => json['title'] as String,
  };
  
  String get content => switch (this) {
    PoemModelSource(:final poem) => poem.content,
    PoemJsonSource(:final json) => json['content'] as String,
  };
  
  String get poemType => switch (this) {
    PoemModelSource(:final poem) => poem.poemType.arabicName,
    PoemJsonSource(:final json) => json['type'] as String,
  };
  
  String get authorName => switch (this) {
    PoemModelSource(:final poem) => poem.poetName,
    PoemJsonSource(:final json) => json['authorName'] as String,
  };
  
  String get authorAvatar => switch (this) {
    PoemModelSource(:final poem) => poem.getValidAvatarUrl(),
    PoemJsonSource(:final json) => _validJsonAvatar(json),
  };
  
  /// صورة حقيقية فقط — بلا أي صورة stock افتراضية موحدة بين المستخدمين.
  static String _validJsonAvatar(Map<String, dynamic> json) {
    final raw = (json['authorAvatar'] ?? json['poetImage']) as String? ?? '';
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'null') return '';
    return trimmed;
  }
  
  DateTime get createdAt => switch (this) {
    PoemModelSource(:final poem) => poem.createdAt,
    PoemJsonSource(:final json) => json['createdAt'] as DateTime,
  };
  
  int get likesCount => switch (this) {
    PoemModelSource(:final poem) => poem.likesCount,
    PoemJsonSource(:final json) => json['likesCount'] as int? ?? 0,
  };
  
  int get commentsCount => switch (this) {
    PoemModelSource(:final poem) => poem.commentsCount,
    PoemJsonSource(:final json) => json['commentsCount'] as int? ?? 0,
  };
  
  int get sharesCount => switch (this) {
    PoemModelSource(:final poem) => poem.sharesCount,
    PoemJsonSource(:final json) => json['sharesCount'] as int? ?? 0,
  };
  
  int get viewsCount => switch (this) {
    PoemModelSource(:final poem) => poem.viewsCount,
    PoemJsonSource(:final json) => json['viewsCount'] as int? ?? 0,
  };
  
  List<String> get tags => switch (this) {
    PoemModelSource(:final poem) => poem.tags,
    PoemJsonSource(:final json) => List<String>.from(json['tags'] as List? ?? []),
  };
  
  bool get hasAudio => switch (this) {
    PoemModelSource(:final poem) => poem.audioUrl != null,
    PoemJsonSource(:final json) => json['hasAudio'] as bool? ?? false,
  };
  
  bool get hasMusic => switch (this) {
    PoemModelSource(:final poem) => poem.backgroundMusic != null,
    PoemJsonSource(:final json) => json['hasMusic'] as bool? ?? false,
  };

  String? get audioUrl => switch (this) {
    PoemModelSource(:final poem) => poem.audioUrl,
    PoemJsonSource(:final json) => json['audioUrl'] as String?,
  };

  List<String> get images => switch (this) {
    PoemModelSource(:final poem) => poem.images,
    PoemJsonSource(:final json) => json['images'] is List
        ? (json['images'] as List).whereType<String>().toList()
        : <String>[],
  };

  String? get videoUrl => switch (this) {
    PoemModelSource(:final poem) => poem.videoUrl,
    PoemJsonSource(:final json) => json['videoUrl'] as String?,
  };

  String? get videoThumbnail => switch (this) {
    PoemModelSource(:final poem) => poem.videoThumbnail,
    PoemJsonSource(:final json) => json['videoThumbnail'] as String?,
  };

  double? get videoAspectRatio => switch (this) {
    PoemModelSource(:final poem) => poem.videoAspectRatio,
    // JSON لا يحمل AR — تُملأ من المشغّل نفسه عند التهيئة (لا هامش خطأ)
    PoemJsonSource(:final json) => null,
  };

  bool get hasVideo => switch (this) {
    PoemModelSource(:final poem) => poem.hasVideo,
    PoemJsonSource(:final json) => (json['videoUrl'] as String?)?.isNotEmpty ?? false,
  };
  
  bool get isLiked => switch (this) {
    PoemModelSource(:final poem) => poem.isLiked,
    PoemJsonSource(:final json) => json['isLikedByCurrentUser'] as bool? ?? false,
  };
  
  bool get isSaved => switch (this) {
    PoemModelSource(:final poem) => poem.isSaved,
    PoemJsonSource(:final json) => json['isSavedByCurrentUser'] as bool? ?? false,
  };
  
  PoemModel toPoemModel() {
    return switch (this) {
      PoemModelSource(:final poem) => poem,
      PoemJsonSource(:final json) => PoemModel.fromJson(json),
    };
  }
}
