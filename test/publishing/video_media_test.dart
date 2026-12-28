import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/services/video_autoplay_service.dart';
import 'package:qased/core/services/video_compression_service.dart';
import 'package:qased/core/services/video_download_service.dart';
import 'package:qased/core/services/media_limits.dart';
import 'package:qased/core/data/mappers/supabase_row_mappers.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';

/// اختبارات وحدوية لمكوّنات الفيديو القابلة للعزل.
/// لا شبكة ولا منصات — تُشغَّل بـ `flutter test test/publishing`.
///
/// ملاحظة صريحة: اختبارات المشغّل والمعاينة الكاملة تحتاج منصة/جهازًا
/// (video_player plugin) ولا تُكتب هنا — تُوثَّق في تقرير التنفيذ كمتطلبات
/// تشغيل على جهاز المستخدم (`flutter test` لن يغطيها بحكم البيئة).
void main() {
  group('PoemModel.videoThumbnail (runtime-only)', () {
    PoemModel build() => PoemModel(
          id: 'p1',
          poetId: 'u1',
          poetName: 'شاعر',
          title: 'قصيدة',
          content: 'نص',
          poemType: PoemType.free,
          videoUrl: 'https://example.com/v.mp4',
          createdAt: DateTime(2026, 1, 1),
        );

    test('افتراضيًا null — ولا تظهر في toJson (toSyncJson تحملها عمدًا لمسار التأجيل)', () {
      final poem = build();
      expect(poem.videoThumbnail, isNull);
      expect(poem.toJson().containsKey('videoThumbnail'), isFalse);
    });

    test('copyWith يمرّر videoThumbnail دون لمس باقي الحقول', () {
      final poem = build().copyWith(videoThumbnail: 'https://x/t.jpg');
      expect(poem.videoThumbnail, 'https://x/t.jpg');
      expect(poem.videoUrl, 'https://example.com/v.mp4');
      expect(poem.title, 'قصيدة');
    });

    test('videoAspectRatio runtime-only: copyWith ولا تُسلسل', () {
      final poem = build();
      expect(poem.videoAspectRatio, isNull);
      expect(poem.toJson().containsKey('videoAspectRatio'), isFalse);
      final edited = poem.copyWith(videoAspectRatio: 9 / 16);
      expect(edited.videoAspectRatio, closeTo(9 / 16, 0.0001));
      expect(edited.videoUrl, poem.videoUrl);
    });

    test('hasVideo يتطلب رابطًا غير فارغ', () {
      expect(build().hasVideo, isTrue);
      expect(build().copyWith(videoUrl: '').hasVideo, isFalse);
      // copyWith لا تمسح nullable (الحذف يتم ببناء نموذج جديد بلا videoUrl) —
      // نتحقق من شرط hasVideo مباشرة على نموذج بلا رابط:
      final videoless = PoemModel(
        id: 'p2',
        poetId: 'u1',
        poetName: 'شاعر',
        title: 'قصيدة',
        content: 'نص',
        poemType: PoemType.free,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(videoless.hasVideo, isFalse);
    });
  });

  group('خرائط الصفوف/JSON — وسائط الفيديو (ترحيل 0008)', () {
    PoemModel build({
      String? videoUrl = 'https://cdn.example.com/videos/p1/v.mp4',
      String? thumbnail = 'https://cdn.example.com/thumbs/p1/t.jpg',
      double? ratio = 9 / 16,
    }) =>
        PoemModel(
          id: 'p1',
          poetId: 'u1',
          poetName: 'شاعر',
          title: 'قصيدة',
          content: 'نص',
          poemType: PoemType.free,
          videoUrl: videoUrl,
          videoThumbnail: thumbnail,
          videoAspectRatio: ratio,
          videoWidth: 1080,
          videoHeight: 1920,
          videoDurationMs: 12345,
          createdAt: DateTime(2026, 12, 26),
        );

    test('poemToRow يدفع النسبة والأبعاد والمصدّر السحابي', () {
      final row = poemToRow(build());
      expect(row['video_aspect_ratio'], closeTo(9 / 16, 0.0001));
      expect(row['video_width'], 1080);
      expect(row['video_height'], 1920);
      expect(row['video_duration_ms'], 12345);
      expect(row['video_thumbnail'], startsWith('https://'));
    });

    test('لا تُدفع مسارات محلية إلى الخادم (thumbnail/video محلية)', () {
      final poem = build(
        videoUrl: '/local/qased_media/p1/video.mp4',
        thumbnail: '/local/qased_media/p1/thumb.jpg',
      );
      final row = poemToRow(poem);
      expect(row['video_url'], isNull);
      expect(row['video_thumbnail'], isNull);
      // النسبة ليست مسارًا — تُدفع دائمًا عندما تُعرف
      expect(row['video_aspect_ratio'], closeTo(9 / 16, 0.0001));
    });

    test('poemFromRow يعيد النسبة والأبعاد — تغيب المفاتيح القديمة بلا كسر',
        () {
      final legacyRow = poemToRow(build())
        ..remove('video_aspect_ratio')
        ..remove('video_width')
        ..remove('video_height')
        ..remove('video_duration_ms')
        ..remove('video_thumbnail');
      final restored = poemFromRow(legacyRow);
      expect(restored.videoAspectRatio, isNull);
      expect(restored.videoThumbnail, isNull);

      final full = poemFromRow(poemToRow(build()));
      expect(full.videoAspectRatio, closeTo(9 / 16, 0.0001));
      expect(full.videoWidth, 1080);
      expect(full.videoDurationMs, 12345);
    });

    test('toSyncJson → fromJson يحفظ وسائط الفيديو (مسار التأجيل)', () {
      final sync = build().toSyncJson();
      expect(sync['videoAspectRatio'], closeTo(9 / 16, 0.0001));
      final restored = PoemModel.fromJson(sync);
      expect(restored.videoAspectRatio, closeTo(9 / 16, 0.0001));
      expect(restored.videoWidth, 1080);
      expect(restored.videoThumbnail, contains('https://'));
    });
  });

  group('CompressionResult', () {
    test('compressionRatio محسوب صحيحًا', () {
      final result = CompressionResult(
        compressedFile: File('out.mp4'),
        originalSizeBytes: 1000,
        compressedSizeBytes: 400,
        duration: '00:10',
      );
      expect(result.compressionRatio, closeTo(60.0, 0.001));
      expect(result.originalSizeString, isNotEmpty);
      expect(result.compressedSizeString, isNotEmpty);
    });
  });

  group('VideoDownloadItem serialization', () {
    test('toJson/fromJson roundtrip يحفظ كل الحقول', () {
      final item = VideoDownloadItem(
        id: 'd1',
        poemId: 'p1',
        label: 'قصيدة فيديو',
        url: 'https://example.com/v.mp4',
        fileName: 'p1.mp4',
        createdAt: DateTime(2026, 12, 26, 10, 30),
        localPath: '/data/qased_media/local/p1/downloads/p1.mp4',
        progress: 0.42,
        totalBytes: 123456,
        state: VideoDownloadState.downloading,
        retryCount: 2,
      );
      final restored = VideoDownloadItem.fromJson(item.toJson());
      expect(restored.id, item.id);
      expect(restored.poemId, item.poemId);
      expect(restored.label, item.label);
      expect(restored.localPath, item.localPath);
      expect(restored.progress, closeTo(0.42, 0.0001));
      expect(restored.totalBytes, 123456);
      expect(restored.state, VideoDownloadState.downloading);
      expect(restored.retryCount, 2);
      expect(restored.createdAt, item.createdAt);
    });

    test('حالة غير معروفة تؤول إلى failed (لا تعليق إلى الأبد)', () {
      final item = VideoDownloadItem.fromJson({
        'id': 'd2',
        'poemId': 'p2',
        'label': 'x',
        'url': 'u',
        'fileName': 'f.mp4',
        'createdAt': DateTime(2026).toIso8601String(),
        'state': 'teleporting',
      });
      expect(item.state, VideoDownloadState.failed);
    });
  });

  group('VideoAutoplayService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      VideoAutoplayService.resetCacheForTesting();
    });

    test('الافتراضي معطلة (لا تشغيل تلقائي بلا إذن)', () async {
      expect(await VideoAutoplayService.instance.current(),
          VideoAutoplayService.disabled);
      expect(await VideoAutoplayService.instance.shouldAutoplay(), isFalse);
    });

    test('التفعيل يحفظ ويُرجع online حتى بعد مسح الكاش', () async {
      await VideoAutoplayService.instance.set(VideoAutoplayService.online);
      expect(await VideoAutoplayService.instance.shouldAutoplay(), isTrue);
      VideoAutoplayService.resetCacheForTesting();
      expect(await VideoAutoplayService.instance.shouldAutoplay(), isTrue);
    });

    test('قيمة غير معروفة في التخزين تؤول إلى المعطلة', () async {
      SharedPreferences.setMockInitialValues(
          {'video_autoplay_policy': 'wifi-magic'});
      VideoAutoplayService.resetCacheForTesting();
      expect(await VideoAutoplayService.instance.current(),
          VideoAutoplayService.defaultPolicy);
    });

    test('set يرفض قيمًا غير معروفة', () async {
      await VideoAutoplayService.instance.set('cellular-magic');
      expect(await VideoAutoplayService.instance.current(),
          VideoAutoplayService.disabled);
    });

    test('خيار wifi يُحفظ ويُسترجع، ويفشل مغلقًا بلا إضافة متاحة', () async {
      await VideoAutoplayService.instance.set(VideoAutoplayService.wifi);
      expect(await VideoAutoplayService.instance.current(),
          VideoAutoplayService.wifi);
      VideoAutoplayService.resetCacheForTesting();
      expect(await VideoAutoplayService.instance.current(),
          VideoAutoplayService.wifi);
      // في بيئة الاختبار لا تعمل إضافة connectivity_plus (لا قناة منصة)
      // — السياسة تفشل مغلقًا ولا تبدأ الفيديو تلقائيًا.
      expect(await VideoAutoplayService.instance.shouldAutoplay(), isFalse);
    });
  });

  group('MediaLimits — الفيديو (مرجع الحدود الحالية)', () {
    test('validateVideo يرفض الامتداد غير المدعوم قبل أي حد آخر', () async {
      final dir = Directory.systemTemp.createTempSync('qased_video_limits');
      final bad = File('${dir.path}/clip.avi')..writeAsBytesSync(
          [0x00, 0x00, 0x00, 0x00, 0x66, 0x74, 0x79, 0x70]); // ftyp
      final result = await MediaLimits.validateVideo(bad);
      expect(result.isValid, isFalse);
      expect(result.errors.any((e) => e.contains('avi')), isTrue);
      dir.deleteSync(recursive: true);
    });
  });
}
