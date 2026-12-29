import 'package:qased/core/services/app_logger.dart';
/// نموذج القصيدة
class PoemModel {
  final String id;
  final String poetId; // معرف الشاعر
  final String poetName; // اسم الشاعر
  final String? poetImage; // صورة الشاعر
  final String title; // عنوان القصيدة
  final String content; // محتوى القصيدة
  final PoemType poemType; // نوع القصيدة (حر، عمودي، نثري)
  final String? audioUrl; // رابط التسجيل الصوتي
  final String? backgroundMusic; // رابط الموسيقى الخلفية
  final String? videoUrl; // رابط الفيديو
  /// مصغرة الفيديو — تُملأ وقت القراءة المحلية من poem_media؛ لا تُسلسل
  final String? videoThumbnail;

  /// علامة عابرة (لا تُحفظ محليًا ولا سحابيًا): «امسح عمود غلاف الفيديو
  /// على الخادم صراحةً». تُضبط فقط عندما يستبدل الفيديو الجديد فيديو
  /// سابقًا وتعذر رفع غلافه، حتى لا يبقى غلاف القديم معروضًا.
  /// تسري إلى حمولة المزامنة ثم تُستهلك مرة واحدة في محوّل السحابة.
  final bool? videoThumbnailCleared;

  /// نسبة أبعاد الفيديو (عرض/ارتفاع) بعد مراعاة الاتجاه — من جدول
  /// poem_media_meta عند القراءة المحلية أو من أعمدة الخادم بعد الترحيل
  /// 20261228000008؛ لا تُسلسل في مسودات الجهاز؛ تُدفع مع حمولة التزامن.
  final double? videoAspectRatio;

  /// عرض/ارتفاع كما سيعرض المشغّل بعد الاتجاه (للتخزين السحابي) —
  /// اختيارية؛ لا تُسلسل في النسخ المحلية للجهاز.
  final int? videoWidth;
  final int? videoHeight;

  /// مدة الفيديو بالميلي ثانية (للتخزين السحابي؛ لا تُسلسل محليًا).
  final int? videoDurationMs;
  final List<String> images; // صور المنشور (روابط) — فارغة يعني منشور بلا صور
  final List<String> tags; // الوسوم
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final int viewsCount;
  final bool isLiked; // هل أعجب بها المستخدم الحالي
  final bool isSaved; // هل حفظها المستخدم الحالي
  /// حالة المزامنة الفعلية ('pending'|'uploading'|'synced'|'failed'|'conflict'|'local_only') — null إن لم تُقرأ
  final String? syncStatus;

  // حقول إضافية للتوافق مع الكود القديم
  String get type => poemType.arabicName;
  String get authorId => poetId;
  String get authorName => poetName;
  String get authorAvatar => getValidAvatarUrl();
  bool get hasAudio => audioUrl != null;
  bool get hasMusic => backgroundMusic != null;
  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;
  bool get hasImages => images.isNotEmpty;
  bool get isLikedByCurrentUser => isLiked;
  bool get isSavedByCurrentUser => isSaved;

  String getValidAvatarUrl() {
    final raw = (poetImage ?? '').trim();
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

  PoemModel({
    required this.id,
    required this.poetId,
    required this.poetName,
    this.poetImage,
    required this.title,
    required this.content,
    required this.poemType,
    this.audioUrl,
    this.backgroundMusic,
    this.videoThumbnail,
    this.videoThumbnailCleared,
    this.videoAspectRatio,
    this.videoWidth,
    this.videoHeight,
    this.videoDurationMs,
    this.videoUrl,
    this.images = const [],
    this.tags = const [],
    required this.createdAt,
    this.updatedAt,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.viewsCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.syncStatus,
  });

  // Constructor للتوافق مع الكود القديم
  factory PoemModel.legacy({
    required String id,
    required String title,
    required String content,
    required String type,
    required String authorId,
    required String authorName,
    String? authorAvatar,
    required DateTime createdAt,
    int likesCount = 0,
    int commentsCount = 0,
    int sharesCount = 0,
    int viewsCount = 0,
    List<String> tags = const [],
    bool? hasAudio,
    bool? hasMusic,
  }) {
    // تحويل type النصي إلى PoemType
    PoemType poemType;
    if (type.contains('عمودي')) {
      poemType = PoemType.classical;
    } else if (type.contains('نثر')) {
      poemType = PoemType.prose;
    } else {
      poemType = PoemType.free;
    }

    return PoemModel(
      id: id,
      poetId: authorId,
      poetName: authorName,
      poetImage: authorAvatar,
      title: title,
      content: content,
      poemType: poemType,
      audioUrl: hasAudio == true ? 'dummy_audio_url' : null,
      backgroundMusic: hasMusic == true ? 'dummy_music_url' : null,
      videoUrl: null,
      images: const [],
      tags: tags,
      createdAt: createdAt,
      likesCount: likesCount,
      commentsCount: commentsCount,
      sharesCount: sharesCount,
      viewsCount: viewsCount,
    );
  }

  // تحويل من JSON مع معالجة شاملة للأخطاء
  factory PoemModel.fromJson(Map<String, dynamic> json) {
    try {
      String id = '';
      String poetId = '';
      String poetName = '';
      String? poetImage;
      String title = '';
      String content = '';
      PoemType poemType = PoemType.free;
      
      if (json['id'] is String) {
        id = json['id'] as String;
      } else if (json['id'] != null) {
        id = json['id'].toString();
      }
      
      if (json['poetId'] is String) {
        poetId = json['poetId'] as String;
      } else if (json['authorId'] is String) {
        poetId = json['authorId'] as String;
      }
      
      if (json['poetName'] is String) {
        poetName = json['poetName'] as String;
      } else if (json['authorName'] is String) {
        poetName = json['authorName'] as String;
      }
      
      if (json['poetImage'] is String) {
        final img = json['poetImage'] as String;
        if (img.trim().isNotEmpty && img != 'null') {
          poetImage = img.trim();
        }
      } else if (json['authorAvatar'] is String) {
        final img = json['authorAvatar'] as String;
        if (img.trim().isNotEmpty && img != 'null') {
          poetImage = img.trim();
        }
      }
      
      if (json['title'] is String) {
        title = json['title'] as String;
      }
      
      if (json['content'] is String) {
        content = json['content'] as String;
      }
      
      if (json['poemType'] is String) {
        final typeStr = json['poemType'] as String;
        poemType = PoemType.values.firstWhere(
          (e) => e.toString().contains(typeStr),
          orElse: () => PoemType.free,
        );
      }
      
      final List<String> images = [];
      if (json['images'] is List) {
        images.addAll((json['images'] as List)
            .whereType<String>()
            .where((u) => u.trim().isNotEmpty));
      } else if (json['imageUrl'] is String && (json['imageUrl'] as String).isNotEmpty) {
        images.add(json['imageUrl'] as String);
      } else if (json['image'] is String && (json['image'] as String).isNotEmpty) {
        images.add(json['image'] as String);
      }

      return PoemModel(
        id: id,
        poetId: poetId,
        poetName: poetName,
        poetImage: poetImage,
        title: title,
        content: content,
        poemType: poemType,
        audioUrl: json['audioUrl'] is String ? json['audioUrl'] as String : null,
        backgroundMusic: json['backgroundMusic'] is String ? json['backgroundMusic'] as String : null,
        videoUrl: json['videoUrl'] is String ? json['videoUrl'] as String : null,
        videoThumbnail:
            json['videoThumbnail'] is String ? json['videoThumbnail'] as String : null,
        videoThumbnailCleared:
            json['videoThumbnailCleared'] == true ? true : null,
        videoAspectRatio: (json['videoAspectRatio'] is num &&
                (json['videoAspectRatio'] as num).isFinite &&
                (json['videoAspectRatio'] as num) > 0)
            ? (json['videoAspectRatio'] as num).toDouble()
            : null,
        videoWidth: (json['videoWidth'] is num) ? (json['videoWidth'] as num).toInt() : null,
        videoHeight: (json['videoHeight'] is num) ? (json['videoHeight'] as num).toInt() : null,
        videoDurationMs:
            (json['videoDurationMs'] is num) ? (json['videoDurationMs'] as num).toInt() : null,
        images: images,
        tags: json['tags'] != null ? List<String>.from(json['tags'] as List? ?? []) : [],
        createdAt: json['createdAt'] is String 
          ? DateTime.parse(json['createdAt'] as String)
          : (json['createdAt'] is DateTime ? json['createdAt'] as DateTime : DateTime.now()),
        updatedAt: json['updatedAt'] is String 
          ? DateTime.parse(json['updatedAt'] as String)
          : (json['updatedAt'] is DateTime ? json['updatedAt'] as DateTime : null),
        likesCount: (json['likesCount'] as int?) ?? 0,
        commentsCount: (json['commentsCount'] as int?) ?? 0,
        sharesCount: (json['sharesCount'] as int?) ?? 0,
        viewsCount: (json['viewsCount'] as int?) ?? 0,
        isLiked: (json['isLiked'] as bool?) ?? (json['isLikedByCurrentUser'] as bool?) ?? false,
        isSaved: (json['isSaved'] as bool?) ?? (json['isSavedByCurrentUser'] as bool?) ?? false,
      );
    } catch (e) {
      AppLogger.info('❌ Error parsing PoemModel from JSON: $e');
      rethrow;
    }
  }

  // تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'poetId': poetId,
      'poetName': poetName,
      'poetImage': poetImage,
      'title': title,
      'content': content,
      'poemType': poemType.toString().split('.').last,
      'audioUrl': audioUrl,
      'backgroundMusic': backgroundMusic,
      'videoUrl': videoUrl,
      'images': images,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'sharesCount': sharesCount,
      'viewsCount': viewsCount,
      'isLiked': isLiked,
      'isSaved': isSaved,
      'searchText': _generateSearchKeywords(),
    };
  }

  List<String> _generateSearchKeywords() {
    final List<String> keywords = [];
    
    // إضافة كلمات العنوان
    keywords.addAll(_generateKeywords(title));
    
    // إضافة كلمات المحتوى (أول 100 كلمة فقط لتجنب الحجم الكبير)
    keywords.addAll(_generateKeywords(content.length > 500 ? content.substring(0, 500) : content));
    
    // إضافة اسم الشاعر
    keywords.addAll(_generateKeywords(poetName));
    
    // إضافة الوسوم
    for (var tag in tags) {
      keywords.add(tag.toLowerCase());
    }
    
    return keywords.toSet().toList(); // إزالة التكرار
  }

  List<String> _generateKeywords(String text) {
    if (text.isEmpty) return [];
    
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s\u0600-\u06FF]'), '') // إزالة الرموز
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 2) // تجاهل الكلمات القصيرة جداً
        .toList();
  }

  // نسخ مع تعديل
  PoemModel copyWith({
    String? id,
    String? poetId,
    String? poetName,
    String? poetImage,
    String? title,
    String? content,
    PoemType? poemType,
    String? audioUrl,
    String? backgroundMusic,
    String? videoThumbnail,
    bool? videoThumbnailCleared,
    double? videoAspectRatio,
    int? videoWidth,
    int? videoHeight,
    int? videoDurationMs,
    String? videoUrl,
    List<String>? images,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    int? viewsCount,
    bool? isLiked,
    bool? isSaved,
    String? syncStatus,
  }) {
    return PoemModel(
      id: id ?? this.id,
      poetId: poetId ?? this.poetId,
      poetName: poetName ?? this.poetName,
      poetImage: poetImage ?? this.poetImage,
      title: title ?? this.title,
      content: content ?? this.content,
      poemType: poemType ?? this.poemType,
      audioUrl: audioUrl ?? this.audioUrl,
      backgroundMusic: backgroundMusic ?? this.backgroundMusic,
      videoThumbnail: videoThumbnail ?? this.videoThumbnail,
      videoThumbnailCleared:
          videoThumbnailCleared ?? this.videoThumbnailCleared,
      videoAspectRatio: videoAspectRatio ?? this.videoAspectRatio,
      videoWidth: videoWidth ?? this.videoWidth,
      videoHeight: videoHeight ?? this.videoHeight,
      videoDurationMs: videoDurationMs ?? this.videoDurationMs,
      videoUrl: videoUrl ?? this.videoUrl,
      images: images ?? this.images,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  // الحصول على أول سطرين من القصيدة للمعاينة
  String get preview {
    final lines = content.split('\n');
    if (lines.length <= 2) return content;
    return '${lines[0]}\n${lines[1]}...';
  }
}

/// نوع القصيدة
enum PoemType {
  free, // شعر حر
  classical, // شعر عمودي
  prose, // شعر نثري
}

/// امتداد لتحويل نوع القصيدة إلى نص عربي
extension PoemTypeExtension on PoemType {
  String get arabicName {
    switch (this) {
      case PoemType.free:
        return 'شعر حر';
      case PoemType.classical:
        return 'شعر عمودي';
      case PoemType.prose:
        return 'شعر نثري';
    }
  }
}
