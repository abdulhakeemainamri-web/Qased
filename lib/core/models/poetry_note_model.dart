import 'package:qased/core/services/app_logger.dart';

enum NoteType {
  draft,
  idea,
  quote,
  analysis,
  inspiration,
}

enum NoteCategory {
  all,
  personal,
  classical,
  modern,
  love,
  nature,
  social,
}

extension NoteTypeExtension on NoteType {
  String get arabicName {
    switch (this) {
      case NoteType.draft:
        return 'مسودة';
      case NoteType.idea:
        return 'فكرة شعرية';
      case NoteType.quote:
        return 'اقتباس';
      case NoteType.analysis:
        return 'تحليل';
      case NoteType.inspiration:
        return 'إلهام';
    }
  }
}

extension NoteCategoryExtension on NoteCategory {
  String get arabicName {
    switch (this) {
      case NoteCategory.all:
        return 'الكل';
      case NoteCategory.personal:
        return 'شخصي';
      case NoteCategory.classical:
        return 'كلاسيكي';
      case NoteCategory.modern:
        return 'حديث';
      case NoteCategory.love:
        return 'حب';
      case NoteCategory.nature:
        return 'طبيعة';
      case NoteCategory.social:
        return 'اجتماعي';
    }
  }
}

class PoetryNote {
  final String id;
  final String userId;
  final String title;
  final String content;
  final NoteType type;
  final NoteCategory category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final bool isFavorite;
  final String? mood;
  final String? inspiration;
  final List<String> relatedPoemIds;
  final int viewsCount;
  final int sharesCount;
  final bool isPublic;

  PoetryNote({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.type,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.isFavorite = false,
    this.mood,
    this.inspiration,
    this.relatedPoemIds = const [],
    this.viewsCount = 0,
    this.sharesCount = 0,
    this.isPublic = false,
  });

  factory PoetryNote.fromJson(Map<String, dynamic> json) {
    try {
      return PoetryNote(
        id: json['id'] as String? ?? '',
        userId: json['userId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
        type: _parseNoteType(json['type']),
        category: _parseNoteCategory(json['category']),
        createdAt: _parseDateTime(json['createdAt']),
        updatedAt: _parseDateTime(json['updatedAt'] ?? json['createdAt']),
        tags: List<String>.from(json['tags'] as List? ?? []),
        isFavorite: json['isFavorite'] as bool? ?? false,
        mood: json['mood'] as String?,
        inspiration: json['inspiration'] as String?,
        relatedPoemIds: List<String>.from(json['relatedPoemIds'] as List? ?? []),
        viewsCount: json['viewsCount'] as int? ?? 0,
        sharesCount: json['sharesCount'] as int? ?? 0,
        isPublic: json['isPublic'] as bool? ?? false,
      );
    } catch (e) {
      AppLogger.info('❌ Error parsing PoetryNote from JSON: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'content': content,
      'type': type.toString().split('.').last,
      'category': category.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'tags': tags,
      'isFavorite': isFavorite,
      'mood': mood,
      'inspiration': inspiration,
      'relatedPoemIds': relatedPoemIds,
      'viewsCount': viewsCount,
      'sharesCount': sharesCount,
      'isPublic': isPublic,
    };
  }

  PoetryNote copyWith({
    String? id,
    String? userId,
    String? title,
    String? content,
    NoteType? type,
    NoteCategory? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isFavorite,
    String? mood,
    String? inspiration,
    List<String>? relatedPoemIds,
    int? viewsCount,
    int? sharesCount,
    bool? isPublic,
  }) {
    return PoetryNote(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      mood: mood ?? this.mood,
      inspiration: inspiration ?? this.inspiration,
      relatedPoemIds: relatedPoemIds ?? this.relatedPoemIds,
      viewsCount: viewsCount ?? this.viewsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      isPublic: isPublic ?? this.isPublic,
    );
  }

  String get preview {
    final lines = content.split('\n');
    if (lines.isEmpty) return '';
    if (lines.length <= 2) return content;
    return '${lines[0]}\n${lines[1]}...';
  }
}

NoteType _parseNoteType(dynamic value) {
  if (value is String) {
    return NoteType.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => NoteType.draft,
    );
  }
  return NoteType.draft;
}

NoteCategory _parseNoteCategory(dynamic value) {
  if (value is String) {
    return NoteCategory.values.firstWhere(
      (e) => e.toString().split('.').last == value,
      orElse: () => NoteCategory.personal,
    );
  }
  return NoteCategory.personal;
}

DateTime _parseDateTime(dynamic value) {
  // بلا Timestamp (Firebase محذوف): ISO نصي | epoch ms | DateTime
  if (value is DateTime) {
    return value;
  } else if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.now();
  } else if (value is num) {
    return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  }
  return DateTime.now();
}
