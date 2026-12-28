import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/services/media_limits.dart';
import 'package:qased/core/services/storage_upload_service.dart';

/// اختبارات وحدوية لحدود وسائط النشر ومسارات التخزين (نقية + ملفات مؤقتة).
/// لا تحتاج شبكة ولا Supabase — تُشغَّل بـ `flutter test test/publishing`.
void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('qased_limits_test');
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  File writeBytes(String name, List<int> head, {int totalBytes = 2048}) {
    final file = File('${tempDir.path}/$name');
    final bytes = List<int>.filled(totalBytes, 0);
    for (var i = 0; i < head.length && i < totalBytes; i++) {
      bytes[i] = head[i];
    }
    file.writeAsBytesSync(bytes);
    return file;
  }

  group('MediaLimits — helpers', () {
    test('extensionOf و mimeForPath', () {
      expect(MediaLimits.extensionOf('/a/b/Clip.MP4'), 'mp4');
      expect(MediaLimits.extensionOf('noext'), '');
      expect(MediaLimits.mimeForPath('x.mov'), 'video/quicktime');
      expect(MediaLimits.mimeForPath('x.unknown'), 'application/octet-stream');
    });
  });

  group('MediaLimits.validateImage', () {
    test('JPEG صحيح يُقبل', () async {
      final f = writeBytes('a.jpg', [0xFF, 0xD8, 0xFF, 0xE0]);
      final r = await MediaLimits.validateImage(f);
      expect(r.isValid, isTrue, reason: '${r.errors}');
      expect(r.mimeType, 'image/jpeg');
    });

    test('PNG بتوقيع خاطئ داخل .jpg يُرفض', () async {
      final f = writeBytes('fake.jpg', [0x89, 0x50, 0x4E, 0x47]);
      final r = await MediaLimits.validateImage(f);
      expect(r.isValid, isFalse);
      expect(r.errors.join(), contains('لا يطابق'));
    });

    test('امتداد غير مدعوم يُرفض', () async {
      final f = writeBytes('a.gif', [0x47, 0x49, 0x46]);
      final r = await MediaLimits.validateImage(f);
      expect(r.isValid, isFalse);
    });

    test('صورة أكبر من الحد الأقصى تُرفض', () async {
      final f = writeBytes(
        'big.jpg',
        [0xFF, 0xD8],
        totalBytes: MediaLimits.imageMaxBytes + 1,
      );
      final r = await MediaLimits.validateImage(f);
      expect(r.isValid, isFalse);
      expect(r.errors.join(), contains('يتجاوز الحد'));
    });
  });

  group('MediaLimits.validateVideo', () {
    final mp4Head = [0, 0, 0, 24, 0x66, 0x74, 0x79, 0x70, 0x6D, 0x70, 0x34, 0x32];

    test('MP4 صحيح يُقبل', () async {
      final f = writeBytes('v.mp4', mp4Head, totalBytes: 200 * 1024);
      final r = await MediaLimits.validateVideo(
        f,
        duration: const Duration(minutes: 3),
      );
      expect(r.isValid, isTrue, reason: '${r.errors}');
    });

    test('مدة أطول من الحد تُرفض', () async {
      final f = writeBytes('v.mp4', mp4Head, totalBytes: 200 * 1024);
      final r = await MediaLimits.validateVideo(
        f,
        duration: Duration(seconds: MediaLimits.videoMaxSeconds + 1),
      );
      expect(r.isValid, isFalse);
      expect(r.errors.join(), contains('المدة'));
    });

    test('avi لم يعد مدعوماً (غير قابل للتشغيل على الهواتف)', () async {
      final f = writeBytes('v.avi', mp4Head, totalBytes: 200 * 1024);
      final r = await MediaLimits.validateVideo(f);
      expect(r.isValid, isFalse);
    });

    test('ملف صغير جداً يُرفض كتالف محتمل', () async {
      final f = writeBytes('v.mp4', mp4Head, totalBytes: 1024);
      final r = await MediaLimits.validateVideo(f);
      expect(r.isValid, isFalse);
    });
  });

  group('MediaLimits.validateAudio', () {
    test('MP3 بحجم مقبول يُقبل', () async {
      final f = writeBytes('a.mp3', [0x49, 0x44, 0x33], totalBytes: 100 * 1024);
      final r = await MediaLimits.validateAudio(f);
      expect(r.isValid, isTrue, reason: '${r.errors}');
    });

    test('ملف صوتي صغير جداً يُرفض', () async {
      final f = writeBytes('a.m4a', [0, 0], totalBytes: 1024);
      final r = await MediaLimits.validateAudio(
        f,
        duration: const Duration(minutes: 40),
      );
      expect(r.isValid, isFalse);
    });
  });

  group('StorageUploadService — مسارات نقية', () {
    test('تطهير الأسماء العربية والمسافات', () {
      expect(
        StorageUploadService.sanitizeObjectName('صورة القصيدة ١.jpg'),
        isNot(contains(' ')),
      );
      expect(
        StorageUploadService.sanitizeObjectName('my clip (1).mp4'),
        'my_clip_1_.mp4',
      );
      expect(StorageUploadService.sanitizeObjectName(''), 'file');
      expect(StorageUploadService.sanitizeObjectName('/a/b/../../x.png'),
          'x.png');
    });

    test('مسار ثابت بلا طابع زمني (إعادة المحاولة تستبدل نفس الكائن)', () {
      final a = StorageUploadService.stableObjectPath(
        uid: 'u1',
        folder: 'media/image/p1',
        fileName: 'img 1.jpg',
      );
      final b = StorageUploadService.stableObjectPath(
        uid: 'u1',
        folder: 'media/image/p1',
        fileName: 'img 1.jpg',
      );
      expect(a, b);
      expect(a, 'u1/media/image/p1/img_1.jpg');
    });

    test('استخراج مسار الكائن من رابط موقّع', () {
      const url =
          'https://xyz.supabase.co/storage/v1/object/sign/poems-media/u1/media/image/p1/a.jpg?token=abc';
      expect(
        StorageUploadService.objectPathFromSignedUrl(url),
        'u1/media/image/p1/a.jpg',
      );
      expect(
        StorageUploadService.objectPathFromSignedUrl('https://other/x.jpg'),
        isNull,
      );
    });
  });
}
