import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/storage_upload_service.dart';

/// نتيجة محاولة مشاركة خارجية.
enum ShareOutcome {
  /// شُورك النص والملفات فعلياً.
  sharedWithFiles,

  /// شُورك النص فقط (لا ملفات متاحة/محملة أو اختار المستخدم ذلك).
  sharedTextOnly,

  /// ألغى المستخدم ورقة المشاركة — لا يُحتسب ولا يُحذف شيء.
  dismissed,

  /// فشل قبل الفتح (لا ملفات ولا نص) — يُعرض خطأ للمستخدم.
  failed,
}

/// مشاركة خارجية حقيقية عبر ورقة نظام التشغيل (`share_plus` v12):
/// نصوص وملفات (صور/فيديو/صوت) وروابط وسائط سحابية.
///
/// سياسات موثّقة:
/// - الوسائط المحلية (مسارات ملفات موجودة) تُشارك كملفات مباشرة.
/// - الوسائط السحابية تُنزَّل مؤقتاً للمشاركة كملفات — بحد أقصى
///   [maxDownloadBytes] للملف الواحد حتى لا يبتلع فيديو ضخم بيانات
///   الجوال؛ ما تجاوز الحد يُشارك رابطه الموقّع داخل النص.
/// - الملفات المؤقتة المنزّلة تُحذف بعد إغلاق ورقة المشاركة.
/// - عدّاد المشاركة يزيد عند النجاح فقط (success/unavailable) —
///   الإلغاء (dismissed) لا يُحتسب أبداً.
class ShareService {
  ShareService._();
  static final ShareService instance = ShareService._();
  factory ShareService() => instance;

  /// حد تنزيل ملف سحابي لتحويله مرفق مشاركة محلي.
  static const int maxDownloadBytes = 50 * 1024 * 1024;

  /// نص مشاركة منسّق: عنوان + مقطع + شاعر + روابط وسائط سحابية متاحة.
  /// لا يُغيّر نص القصيدة نفسه (اقتطاع عرضي فقط عند مشاركة النص الكامل
  /// يُمرَّر المحتوى كاملاً — القص القصير اختياري للمقدمة).
  static String buildPoemShareText(PoemModel poem) {
    final buffer = StringBuffer()
      ..writeln('📖 ${poem.title}')
      ..writeln('✍️ الشاعر: ${poem.poetName}')
      ..writeln()
      ..writeln(poem.content);

    final links = <String>[
      if (poem.hasVideo && _isHttpUrl(poem.videoUrl!)) poem.videoUrl!,
      if (poem.audioUrl != null && _isHttpUrl(poem.audioUrl!)) poem.audioUrl!,
      ...poem.images.where(_isHttpUrl),
    ];
    if (links.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('🎬 الوسائط:');
      for (final link in links) {
        buffer.writeln(link);
      }
    }

    buffer
      ..writeln()
      ..writeln('#الشعر #قاصد #Qased');
    return buffer.toString().trim();
  }

  static bool _isHttpUrl(String s) =>
      s.startsWith('http://') || s.startsWith('https://');

  static String _lastSegment(String url) {
    final segments = Uri.parse(url).pathSegments;
    return segments.isEmpty ? 'media' : segments.last;
  }

  /// مشاركة نصية فقط. يعيد true إن تمت المشاركة فعلياً.
  Future<bool> sharePoemText(
    PoemModel poem, {
    Rect? sharePositionOrigin,
  }) async {
    final outcome = await _share(
      ShareParams(
        text: buildPoemShareText(poem),
        title: poem.title,
        subject: poem.title,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    return outcome == ShareOutcome.sharedTextOnly;
  }

  /// مشاركة نصية حرة (للأرشيف وغيره).
  Future<bool> shareText(String text, {Rect? sharePositionOrigin}) async {
    final outcome = await _share(
      ShareParams(text: text, sharePositionOrigin: sharePositionOrigin),
    );
    return outcome == ShareOutcome.sharedTextOnly;
  }

  /// مشاركة المنشور مع وسائطه: ملفات محلية مباشرة + سحابية منزّلة
  /// مؤقتاً (ضمن الحد)، والبقية روابطاً في النص.
  Future<ShareOutcome> sharePoemWithMedia(
    PoemModel poem, {
    Rect? sharePositionOrigin,
  }) async {
    final tempFiles = <File>[];
    try {
      final files = <XFile>[];

      for (final path in _localPathsOf(poem)) {
        final file = File(path);
        if (await file.exists()) {
          files.add(XFile(path, mimeType: _mimeOf(path)));
        }
      }

      final dir = files.isEmpty || _needsDownloads(poem)
          ? await getTemporaryDirectory()
          : null;
      if (dir != null) {
        for (final url in _remoteUrlsOf(poem)) {
          final downloaded = await _downloadForShare(url, dir);
          if (downloaded != null) {
            tempFiles.add(downloaded);
            files.add(XFile(downloaded.path, mimeType: _mimeOf(downloaded.path)));
          }
        }
      }

      // روابط سحابية لم تُنزّل (فوق الحد أو فشل التنزيل) تبقى في النص.
      final sharedLinks = tempFiles.map((f) => f.path).toSet();
      final text = _textWithRemainingLinks(poem, sharedLinks);

      return await _share(
        ShareParams(
          text: text,
          title: poem.title,
          subject: poem.title,
          files: files.isEmpty ? null : files,
          sharePositionOrigin: sharePositionOrigin,
        ),
        hasFiles: files.isNotEmpty,
      );
    } catch (e) {
      AppLogger.info('❌ Share with media failed: $e');
      return ShareOutcome.failed;
    } finally {
      for (final f in tempFiles) {
        try {
          await f.delete();
        } catch (_) {}
      }
    }
  }

  List<String> _localPathsOf(PoemModel poem) {
    final paths = <String>[];
    void add(String? p) {
      if (p == null || p.isEmpty || _isHttpUrl(p)) return;
      paths.add(p.startsWith('file://') ? Uri.parse(p).toFilePath() : p);
    }

    poem.images.forEach(add);
    add(poem.videoUrl);
    add(poem.audioUrl);
    return paths;
  }

  List<String> _remoteUrlsOf(PoemModel poem) {
    return <String>[
      ...poem.images.where(_isHttpUrl),
      if (poem.hasVideo && _isHttpUrl(poem.videoUrl!)) poem.videoUrl!,
      if (poem.audioUrl != null && _isHttpUrl(poem.audioUrl!)) poem.audioUrl!,
    ];
  }

  bool _needsDownloads(PoemModel poem) => _remoteUrlsOf(poem).isNotEmpty;

  String _textWithRemainingLinks(PoemModel poem, Set<String> downloadedPaths) {
    // الصور المنزّلة ومثلها لا تظهر روابطها في النص (الملف يكفي)؛
    // الروابط غير المنزّلة (فيديو/صوت كبير أو فشل تنزيل) تبقى.
    final base = StringBuffer()
      ..writeln('📖 ${poem.title}')
      ..writeln('✍️ الشاعر: ${poem.poetName}')
      ..writeln()
      ..writeln(poem.content);

    final remaining = <String>[
      if (poem.hasVideo && _isHttpUrl(poem.videoUrl!)) poem.videoUrl!,
      if (poem.audioUrl != null && _isHttpUrl(poem.audioUrl!)) poem.audioUrl!,
    ];
    // الصور التي لم تُحمّل كملفات (فشل/تجاوز حد) روابطها هنا أيضاً:
    for (final img in poem.images.where(_isHttpUrl)) {
      final name = StorageUploadService.sanitizeObjectName(
          _lastSegment(img));
      final downloaded = downloadedPaths.any((p) => p.contains(name));
      if (!downloaded) remaining.add(img);
    }

    if (remaining.isNotEmpty) {
      base
        ..writeln()
        ..writeln('🎬 الوسائط:');
      for (final link in remaining) {
        base.writeln(link);
      }
    }
    base
      ..writeln()
      ..writeln('#الشعر #قاصد #Qased');
    return base.toString().trim();
  }

  Future<File?> _downloadForShare(String url, Directory dir) async {
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(minutes: 5),
      ));
      final head = await dio.head(url);
      final length = int.tryParse(
              head.headers.value(Headers.contentLengthHeader) ?? '') ??
          0;
      if (length > maxDownloadBytes) {
        AppLogger.info(
            '⏭️ Share download skipped (too large: ${length}B): $url');
        return null;
      }
      final rawName = _lastSegment(url);
      final name = StorageUploadService.sanitizeObjectName(rawName);
      final path = '${dir.path}/qased_share_${DateTime.now().millisecondsSinceEpoch}_$name';
      await dio.download(url, path);
      final file = File(path);
      return await file.exists() ? file : null;
    } catch (e) {
      AppLogger.info('⚠️ Share download failed (link fallback): $e');
      return null;
    }
  }

  String _mimeOf(String path) {
    final ext = path.split('.').last.toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'mp3' => 'audio/mpeg',
      'm4a' || 'aac' => 'audio/mp4',
      'wav' => 'audio/wav',
      _ => 'application/octet-stream',
    };
  }

  Future<ShareOutcome> _share(ShareParams params, {bool hasFiles = false}) async {
    try {
      final result = await SharePlus.instance.share(params);
      return switch (result.status) {
        ShareResultStatus.success ||
        ShareResultStatus.unavailable =>
          hasFiles ? ShareOutcome.sharedWithFiles : ShareOutcome.sharedTextOnly,
        ShareResultStatus.dismissed => ShareOutcome.dismissed,
      };
    } catch (e) {
      AppLogger.info('❌ Share failed: $e');
      return ShareOutcome.failed;
    }
  }
}
