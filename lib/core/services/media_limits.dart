import 'dart:io';

/// حدود ونوع وسائط النشر — مصدر حقيقة واحد قابل للضبط والاختبار.
///
/// السياسات (موثّقة بدل قيود عشوائية):
/// - فيديو: حتى 10 دقائق (الحد القائم في منتقي الفيديو)، حتى 500MB بعد
///   الضغط عند الرفع، صيغ mp4/mov فقط — avi/mkv حُذفت لأن مشغّلات
///   الهواتف (video_player/ExoPlayer/AVPlayer) لا تفكّكها باعتمادية.
/// - صور: حتى 9 صور، 15MB للصورة (أكبر من هذا تُرفض قبل الرفع؛ الضغط
///   المحلي للصور غير متوفر بمكتبة حالية — انظر تقرير الوسائط).
/// - صوت: حتى 100MB (الحد القائم) و30 دقيقة للتسجيلات الشعرية.
/// التحقق هنا يفحص: الحجم الفعلي + الامتداد + **توقيع المحتوى (magic
/// bytes)** عند الصور والفيديو — لا الاسم وحده.
class MediaLimits {
  MediaLimits._();

  // ── فيديو ──────────────────────────────────────────────────────────
  static const int videoMaxSeconds = 600;
  static const int videoMaxBytes = 500 * 1024 * 1024;
  static const int videoMinBytes = 100 * 1024;
  static const List<String> videoFormats = ['mp4', 'mov'];

  // ── صور ────────────────────────────────────────────────────────────
  static const int imageMaxCount = 9;
  static const int imageMaxBytes = 15 * 1024 * 1024;
  static const List<String> imageFormats = ['jpg', 'jpeg', 'png', 'webp'];

  // ── صوت ────────────────────────────────────────────────────────────
  static const int audioMaxBytes = 100 * 1024 * 1024;
  static const int audioMinBytes = 50 * 1024;
  static const int audioMaxSeconds = 1800;
  static const List<String> audioFormats = ['m4a', 'mp3', 'wav', 'aac'];

  static const Map<String, String> _mimeByExt = {
    'mp4': 'video/mp4',
    'mov': 'video/quicktime',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'm4a': 'audio/mp4',
    'mp3': 'audio/mpeg',
    'wav': 'audio/wav',
    'aac': 'audio/aac',
  };

  static String mimeForPath(String path) {
    final ext = extensionOf(path);
    return _mimeByExt[ext] ?? 'application/octet-stream';
  }

  static String extensionOf(String path) {
    final name = path.split('/').last.split('\\').last;
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return '';
    return name.substring(dot + 1).toLowerCase();
  }

  /// تحقق شامل من ملف فيديو (امتداد + حجم + مدة اختيارية + توقيع ftyp).
  static Future<MediaValidation> validateVideo(
    File file, {
    Duration? duration,
  }) async {
    final errors = <String>[];
    final ext = extensionOf(file.path);
    final size = await file.length();

    if (!videoFormats.contains(ext)) {
      errors.add(
          'صيغة الفيديو غير مدعومة (${ext.isEmpty ? 'بدون امتداد' : ext}). المدعوم: ${videoFormats.join(', ')}');
    }
    if (size > videoMaxBytes) {
      errors.add(
          'حجم الفيديو يتجاوز الحد الأقصى (${videoMaxBytes ~/ (1024 * 1024)}MB)');
    }
    if (size < videoMinBytes) {
      errors.add('حجم الفيديو صغير جداً — يبدو أن الملف تالف أو فارغ');
    }
    if (duration != null && duration.inSeconds > videoMaxSeconds) {
      errors.add(
          'المدة الزمنية للفيديو تتجاوز الحد الأقصى (${videoMaxSeconds ~/ 60} دقائق)');
    }
    if (errors.isEmpty && !await _hasMp4Signature(file)) {
      errors.add('محتوى الملف لا يطابق صيغة فيديو صالحة (MP4/MOV)');
    }
    return MediaValidation(
      isValid: errors.isEmpty,
      errors: errors,
      extension: ext,
      sizeBytes: size,
      mimeType: mimeForPath(file.path),
    );
  }

  /// تحقق من صورة واحدة (امتداد + حجم + توقيع المحتوى).
  static Future<MediaValidation> validateImage(File file) async {
    final errors = <String>[];
    final ext = extensionOf(file.path);
    final size = await file.length();

    if (!imageFormats.contains(ext)) {
      errors.add(
          'صيغة الصورة غير مدعومة (${ext.isEmpty ? 'بدون امتداد' : ext}). المدعوم: ${imageFormats.join(', ')}');
    }
    if (size > imageMaxBytes) {
      errors.add(
          'حجم الصورة يتجاوز الحد الأقصى (${imageMaxBytes ~/ (1024 * 1024)}MB)');
    }
    if (size == 0) {
      errors.add('الصورة فارغة أو تالفة');
    }
    if (errors.isEmpty && !await _hasImageSignature(file, ext)) {
      errors.add('محتوى الملف لا يطابق صيغة صورة صالحة');
    }
    return MediaValidation(
      isValid: errors.isEmpty,
      errors: errors,
      extension: ext,
      sizeBytes: size,
      mimeType: mimeForPath(file.path),
    );
  }

  /// تحقق من ملف صوتي (امتداد + حجم + مدة اختيارية).
  static Future<MediaValidation> validateAudio(
    File file, {
    Duration? duration,
  }) async {
    final errors = <String>[];
    final ext = extensionOf(file.path);
    final size = await file.length();

    if (!audioFormats.contains(ext)) {
      errors.add(
          'صيغة الصوت غير مدعومة (${ext.isEmpty ? 'بدون امتداد' : ext}). المدعوم: ${audioFormats.join(', ')}');
    }
    if (size > audioMaxBytes) {
      errors.add(
          'حجم الملف الصوتي يتجاوز الحد الأقصى (${audioMaxBytes ~/ (1024 * 1024)}MB)');
    }
    if (size < audioMinBytes) {
      errors.add('حجم الملف الصوتي صغير جداً — يبدو أن الملف تالف');
    }
    if (duration != null && duration.inSeconds > audioMaxSeconds) {
      errors.add(
          'مدة التسجيل تتجاوز الحد الأقصى (${audioMaxSeconds ~/ 60} دقيقة)');
    }
    return MediaValidation(
      isValid: errors.isEmpty,
      errors: errors,
      extension: ext,
      sizeBytes: size,
      mimeType: mimeForPath(file.path),
    );
  }

  /// توقيع MP4/MOV: خانات 4..7 تساوي `ftyp`.
  static Future<bool> _hasMp4Signature(File file) async {
    try {
      final raf = await file.open();
      try {
        final head = await raf.read(12);
        if (head.length < 8) return false;
        return String.fromCharCodes(head.sublist(4, 8)) == 'ftyp';
      } finally {
        await raf.close();
      }
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _hasImageSignature(File file, String ext) async {
    try {
      final raf = await file.open();
      try {
        final head = await raf.read(12);
        if (head.length < 4) return false;
        switch (ext) {
          case 'jpg':
          case 'jpeg':
            return head[0] == 0xFF && head[1] == 0xD8;
          case 'png':
            return head[0] == 0x89 &&
                head[1] == 0x50 &&
                head[2] == 0x4E &&
                head[3] == 0x47;
          case 'webp':
            return head.length >= 12 &&
                String.fromCharCodes(head.sublist(0, 4)) == 'RIFF' &&
                String.fromCharCodes(head.sublist(8, 12)) == 'WEBP';
          default:
            return false;
        }
      } finally {
        await raf.close();
      }
    } catch (_) {
      return false;
    }
  }
}

/// نتيجة تحقق ملف وسائط.
class MediaValidation {
  const MediaValidation({
    required this.isValid,
    required this.errors,
    required this.extension,
    required this.sizeBytes,
    required this.mimeType,
  });

  final bool isValid;
  final List<String> errors;
  final String extension;
  final int sizeBytes;
  final String mimeType;

  /// التوافق مع الشكل القديم (`Map`) المستعمل في الشاشات.
  Map<String, dynamic> toLegacyMap() => {
        'isValid': isValid,
        'errors': errors,
        'extension': extension,
        'size': sizeBytes,
        'sizeInMB': (sizeBytes / (1024 * 1024)).toStringAsFixed(2),
        'mimeType': mimeType,
      };
}
