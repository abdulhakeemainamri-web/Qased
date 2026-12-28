import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/media/media_dimensions.dart';
import 'package:qased/core/services/video_thumbnail_service.dart';

/// اختبارات وحدة لطبقة أبعاد الوسائط المركزية — رياضيات نقية بلا منصة.
/// تُشغَّل بـ `flutter test test/publishing/media_dimensions_test.dart`.
/// (المشغّل نفسه وvideo_compress يحتاجان منصة — موثقان في MEDIA_SYSTEM_INTEGRATION_TESTS.md)
void main() {
  group('applyRotation / effectiveAspectRatio', () {
    test('اتجاه 0/180 لا يقلب الأبعاد', () {
      expect(applyRotation(1920, 1080, 0).aspectRatio, closeTo(16 / 9, 1e-9));
      final r180 = applyRotation(1920, 1080, 180);
      expect(r180.width, 1920);
      expect(r180.height, 1080);
    });

    test('اتجاه 90/270 يقلب العرض مع الارتفاع (فيديو عمودي فعلي)', () {
      final rotated = applyRotation(1920, 1080, 90);
      expect(rotated.width, 1080);
      expect(rotated.height, 1920);
      expect(rotated.aspectRatio, closeTo(9 / 16, 1e-9));

      final rotated270 = applyRotation(1920, 1080, 270);
      expect(rotated270.width, 1080);
      expect(rotated270.height, 1920);
    });

    test('زوايا سالبة/أكبر من 360 تُطبَّع بشكل صحيح', () {
      expect(applyRotation(1920, 1080, -90).aspectRatio, closeTo(9 / 16, 1e-9));
      expect(applyRotation(1920, 1080, 450).aspectRatio, closeTo(9 / 16, 1e-9));
    });

    test('effectiveAspectRatio ‏null عند أبعاد غير صالحة', () {
      expect(effectiveAspectRatio(), isNull);
      expect(effectiveAspectRatio(width: 0, height: 100), isNull);
      expect(effectiveAspectRatio(width: 100, height: -1), isNull);
    });
  });

  group('fitWithin — الحفاظ على النسبة مع سقف الأبعاد', () {
    test('يملأ العرض عندما يكون المسموح ارتفاعًا وفيرًا', () {
      final fit = fitWithin(sourceAspect: 16 / 9, maxWidth: 360, maxHeight: 480);
      expect(fit.width, closeTo(360, 1e-9));
      expect(fit.height, closeTo(360 / (16 / 9), 1e-9));
      expect(fit.width / fit.height, closeTo(16 / 9, 1e-9));
    });

    test('يُقيّد بالارتفاع للنسب العمودية ويضيّق العرض لا يمطّه', () {
      final fit = fitWithin(sourceAspect: 9 / 16, maxWidth: 360, maxHeight: 320);
      expect(fit.height, closeTo(320, 1e-9));
      expect(fit.width, closeTo(320 * 9 / 16, 1e-9));
      expect(fit.width / fit.height, closeTo(9 / 16, 1e-9));
    });

    test('النسبة الشاذة (0/NaN) تسقط على 16:9 بلا استثناء', () {
      final fit = fitWithin(sourceAspect: double.nan, maxWidth: 360, maxHeight: 1000);
      expect(fit.width / fit.height, closeTo(16 / 9, 1e-9));
    });
  });

  group('coverBaseScale / coverPanBounds — منطق التغطية', () {
    test('الصورة العريضة تُغطَّى عبر الارتفاع وتُقصّ جانبيًا', () {
      final base = coverBaseScale(
          imageW: 4000, imageH: 1000, viewportW: 300, viewportH: 300);
      expect(base, closeTo(0.3, 1e-9));
    });

    test('الصورة الطويلة تُغطَّى عبر العرض وتُقصّ علويًا وسفليًا', () {
      final base = coverBaseScale(
          imageW: 1000, imageH: 4000, viewportW: 300, viewportH: 300);
      expect(base, closeTo(0.3, 1e-9));
    });

    test('حدود الإزاحة تُبقي الحواف داخل الإطار (لا فراغات)', () {
      final b = coverPanBounds(
          imageW: 600, imageH: 400, viewportW: 300, viewportH: 300);
      expect(b.minDx, closeTo(-300, 1e-9));
      expect(b.maxDx, 0);
      expect(b.minDy, closeTo(-100, 1e-9));
      expect(b.maxDy, 0);
    });
  });

  group('cropRect — مستطيل القص في بكسلات المصدر', () {
    test('القص بلا تكبير يأخذ مركز الصورة بنسبة الإطار', () {
      final rect = cropRect(
        imageWidth: 4000,
        imageHeight: 1000,
        viewportW: 320,
        viewportH: 180, // 16:9
        scale: 1.0,
        offsetDx: 0,
        offsetDy: 0,
      );
      // تغطية بالتكبير 0.18 (الارتفاع هو العامل)؛ المستطيل بنسبة 16:9
      expect(rect.width / rect.height, closeTo(16 / 9, 0.05));
      expect(rect.left, greaterThan(0)); // ممركز ⇒ جوانب نقص
      expect(rect.top, 0); // الارتفاع مغطّى بالكامل
    });

    test('التكبير البصري (scale=2) يجعل مستطيل المصدر أصغر (تفاصيل أدق)', () {
      final r1 = cropRect(
        imageWidth: 4000,
        imageHeight: 1000,
        viewportW: 320,
        viewportH: 180,
        scale: 1.0,
        offsetDx: 0,
        offsetDy: 0,
      );
      final r2 = cropRect(
        imageWidth: 4000,
        imageHeight: 1000,
        viewportW: 320,
        viewportH: 180,
        scale: 2.0,
        offsetDx: 0,
        offsetDy: 0,
      );
      expect(r2.width, lessThan(r1.width));
      expect(r2.height, lessThan(r1.height));
    });

    test('الإزاحة القصوى لا تُخرج المستطيل خارج الصورة', () {
      final rect = cropRect(
        imageWidth: 1000,
        imageHeight: 1000,
        viewportW: 300,
        viewportH: 200,
        scale: 1.0,
        offsetDx: 99999, // خارج الحدود — يجب التثبيت داخل الصورة
        offsetDy: -99999,
      );
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.left + rect.width, lessThanOrEqualTo(1000));
      expect(rect.top + rect.height, lessThanOrEqualTo(1000));
    });

    test('القص ينتج دائمًا أبعادًا صالحة (≥1px) داخل المصدر', () {
      final rect = cropRect(
        imageWidth: 10,
        imageHeight: 10,
        viewportW: 800,
        viewportH: 100, // نسبة شاذة متعمدة
        scale: 5.0,
        offsetDx: 0,
        offsetDy: 0,
      );
      expect(rect.width, greaterThanOrEqualTo(1));
      expect(rect.height, greaterThanOrEqualTo(1));
      expect(rect.left + rect.width, lessThanOrEqualTo(10));
      expect(rect.top + rect.height, lessThanOrEqualTo(10));
    });
  });

  group('isInvalidFrameStats — استبعاد الإطارات الفارغة', () {
    test('الإطار شبه الأسود يُرفض', () {
      expect(isInvalidFrameStats(mean: 8, stddev: 20), isTrue);
      expect(isInvalidFrameStats(mean: 10, stddev: 60), isTrue);
    });

    test('الإطار المسطح (لون واحد) يُرفض مهما كان متوسطه', () {
      expect(isInvalidFrameStats(mean: 120, stddev: 2), isTrue);
    });

    test('الوهج الأبيض المسطح يُرفض', () {
      expect(isInvalidFrameStats(mean: 248, stddev: 4), isTrue);
      // أبيض لكن بتباين (تفاصيل) → صالح
      expect(isInvalidFrameStats(mean: 248, stddev: 20), isFalse);
    });

    test('إطار عادي بتباين جيد يُقبل', () {
      expect(isInvalidFrameStats(mean: 128, stddev: 45), isFalse);
      expect(isInvalidFrameStats(mean: 30, stddev: 12), isFalse);
    });
  });

  group('VideoFrameCandidate — صلاحية المرشح', () {
    test('المرشح الأسود لا يُعتبر صالحًا حتى لو وُجد الملف', () {
      const failed = VideoFrameCandidate(
        path: '/tmp/frame.jpg',
        positionMs: 500,
        meanLuminance: 5,
        stddev: 3,
      );
      expect(failed.isValid, isFalse);

      const ok = VideoFrameCandidate(
        path: '/tmp/frame.jpg',
        positionMs: 1500,
        meanLuminance: 96,
        stddev: 38,
      );
      expect(ok.isValid, isTrue);
    });
  });

  group('الاتساق التام: نسبة إطار القص == نسبة الفيديو', () {
    test('لمختلف نسب الفيديو (9:16، 16:9، 1:1، 4:5) القص يحافظ على النسبة', () {
      for (final ar in [9 / 16, 16 / 9, 1.0, 4 / 5, 3 / 4]) {
        final viewportW = 1000.0;
        final viewportH = 1000.0 / ar;
        final rect = cropRect(
          imageWidth: 3000,
          imageHeight: 3000,
          viewportW: viewportW,
          viewportH: viewportH,
          scale: 1.0,
          offsetDx: 0,
          offsetDy: 0,
        );
        final producedAr = rect.width / rect.height;
        expect(producedAr, closeTo(ar, 0.08),
            reason: 'نسبة القص $producedAr لا تطابق نسبة الفيديو $ar');
        expect(rect.width, greaterThan(0));
        expect(rect.height, greaterThan(0));
        expect(rect.left + rect.width, lessThanOrEqualTo(3000));
        expect(rect.top + rect.height, lessThanOrEqualTo(3000));
      }
    });

  });
}
