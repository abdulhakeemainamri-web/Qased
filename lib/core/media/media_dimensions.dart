/// أدوات أبعاد الوسائط المركزية — المصدر المرجعي الوحيد لأي حساب
/// عرض/ارتفاع يجب أن يحافظ على نسبة المحتوى.
///
/// المبدأ الهندسي: **الفيديو/الصورة هو المصدر المرجعي للأبعاد**،
/// وكل حاوية عرض يجب أن تتكيف معه — لا العكس أبدًا.
///
/// كل الدوال هنا نقية (بلا Flutter ولا IO) وقابلة للاختبار الوحدوي.
class OrientedDims {
  final int width;
  final int height;

  const OrientedDims(this.width, this.height);

  double get aspectRatio => width / height;
  bool get isPortrait => height > width;
  bool get isSquare => width == height;
  bool get isLandscape => width > height;
}

/// تطبيق Rotation Metadata (0/90/180/270) على أبعاد الخام —
/// اتجاه 90/270 يقلب العرض مع الارتفاع، 0/180 يبقيهما كما هما.
OrientedDims applyRotation(int width, int height, int? rotationDegrees) {
  var w = width;
  var h = height;
  if (w <= 0 || h <= 0) return OrientedDims(width, height);
  final r = ((rotationDegrees ?? 0) % 360 + 360) % 360;
  if (r == 90 || r == 270) {
    final t = w;
    w = h;
    h = t;
  }
  return OrientedDims(w, h);
}

/// النسبة الفعالة بعد مراعاة الاتجاه — null عند تعذر القراءة.
double? effectiveAspectRatio({
  int? width,
  int? height,
  int? rotationDegrees,
}) {
  if (width == null || height == null || width <= 0 || height <= 0) {
    return null;
  }
  return applyRotation(width, height, rotationDegrees).aspectRatio;
}

/// المساحة داخل البطاقة: النسبة تُحفظ دائمًا؛ الناتج قد يضيّق العرض
/// (لو الارتفاع سيتجاوز السقف) أو الارتفاع — ولا يُشبَّك/يُقص أبدًا.
class FitResult {
  final double width;
  final double height;
  const FitResult(this.width, this.height);
}

/// يحسب (width, height) بحيث:
/// - النسبة = [sourceAspect] بدقة (بلا تشويه)،
/// - الناتج ≤ [maxWidth] عرضًا و≤ [maxHeight] ارتفاعًا،
/// - التقليل يأخذ المقياس الأصغر (fit contain — لا crop).
FitResult fitWithin({
  required double sourceAspect,
  required double maxWidth,
  double maxHeight = double.infinity,
}) {
  final ratio = (sourceAspect.isNaN || sourceAspect.isInfinite || sourceAspect <= 0)
      ? 16 / 9
      : sourceAspect;
  var width = maxWidth;
  var height = width / ratio;
  if (height > maxHeight && maxHeight.isFinite) {
    height = maxHeight;
    width = height * ratio;
  }
  return FitResult(width, height);
}

/// نطاق إزاحة [dx, dy] بحيث تُبقي الصورة دائمًا مغطية لإطار القص
/// (لا مناطق فارغة) — تُستخدم في محرر القص التفاعلي.
/// [imageW/H] حجم الصورة المعروضة بالبكسلات المنطقية (بعد الضرب في المقياس)،
/// [viewportW/H] حجم إطار القص. الإزاحة الموجبة تحرّك الصورة للأسفل/اليمين.
({double minDx, double maxDx, double minDy, double maxDy}) coverPanBounds({
  required double imageW,
  required double imageH,
  required double viewportW,
  required double viewportH,
}) {
  // الصورة أكبر من إطار القص على الأقل بالمحورين حين تغطي (cover)
  final minDx = viewportW - imageW; // سالب أو صفر
  final maxDx = 0.0;
  final minDy = viewportH - imageH;
  final maxDy = 0.0;
  return (minDx: minDx, maxDx: maxDx, minDy: minDy, maxDy: maxDy);
}

/// مقياس الأساس للتغطية: أصغر مقياس يجعل الصورة تغطي الإطار كاملًا.
double coverBaseScale({
  required double imageW,
  required double imageH,
  required double viewportW,
  required double viewportH,
}) {
  if (imageW <= 0 || imageH <= 0) return 1;
  return viewportW / imageW > viewportH / imageH
      ? viewportW / imageW
      : viewportH / imageH;
}

/// مستطيل القص (في بكسلات الصورة المصدر) لإطار تغطية كاملًا.
/// [offset] = إزاحة الصورة في الإطار بالبكسلات المنطقية،
/// [scale] = مضاعف تكبير المستخدم فوق مقياس التغطية (1 = بلا تكبير).
/// تُقص الحدود لتبقى داخل الصورة — لا مناطق فارغة أبدًا.
({int left, int top, int width, int height}) cropRect({
  required int imageWidth,
  required int imageHeight,
  required double viewportW,
  required double viewportH,
  required double scale,
  required double offsetDx,
  required double offsetDy,
}) {
  final base = coverBaseScale(
    imageW: imageWidth.toDouble(),
    imageH: imageHeight.toDouble(),
    viewportW: viewportW,
    viewportH: viewportH,
  );
  final effScale = base * (scale < 1 ? 1 : scale);

  final drawW = imageWidth * effScale;
  final drawH = imageHeight * effScale;
  // موضع الصورة داخل الإطار حين offset = 0: ممركزة
  final leftInViewport = (viewportW - drawW) / 2 + offsetDx;
  final topInViewport = (viewportH - drawH) / 2 + offsetDy;

  final rectW = viewportW / effScale;
  final rectH = viewportH / effScale;

  var left = -leftInViewport / effScale;
  var top = -topInViewport / effScale;

  left = left.clamp(0.0, (imageWidth - rectW).clamp(0.0, double.infinity));
  top = top.clamp(0.0, (imageHeight - rectH).clamp(0.0, double.infinity));

  final int iLeft = left.round().clamp(0, imageWidth - 1);
  final int iTop = top.round().clamp(0, imageHeight - 1);
  final int iWidth = rectW.round().clamp(1, imageWidth - iLeft);
  final int iHeight = rectH.round().clamp(1, imageHeight - iTop);

  return (left: iLeft, top: iTop, width: iWidth, height: iHeight);
}

/// تحديد هل الصورة داكنة/مسطحة بحيث تُرفض كإطار غلاف.
/// [mean] متوسط اللمعان 0-255، [stddev] انحرافه المعياري.
bool isInvalidFrameStats({required double mean, required double stddev}) {
  if (mean < 26) return true; // شبه سوداء
  if (mean > 240 && stddev < 8) return true; // شبه بيضاء ومسطحة (وهج/شاشة فارغة)
  if (stddev < 8) return true; // مسطحة تمامًا (لون واحد)
  return false;
}
