import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/media/media_dimensions.dart';
import '../../core/services/app_logger.dart';
import '../../core/services/image_thumbnail_service.dart';

/// محرر قص غلاف الفيديو — يحترم نسبة الفيديو دائمًا.
///
/// القواعد الهندسية:
/// - إطار القص بنسبة الفيديو الفعالة [aspectRatio] ولا تتغير.
/// - الصورة تُعرض دائمًا بمقياس تغطية (cover) ثم تكبير المستخدم فوقه
///   (1 = ملاءمة التغطية) — لا مناطق فارغة أبدًا.
/// - الإزاحة تُقيَّد بحدود التغطية فتبقى حواف الصورة داخل الإطار.
/// - داخل `compute` يُعاد فكّ القص على الصورة كاملة الدقة
///   (لا «قص لقطة الشاشة») — الناتج JPEG مطابق لما يراه المستخدم.
///
/// يعيد [Navigator.pop] بمسار غلاف دائم (JPEG داخل qased_media) أو null.
class CoverCropScreen extends StatefulWidget {
  final File sourceFile;
  final double aspectRatio;
  final String? poemId;

  const CoverCropScreen({
    super.key,
    required this.sourceFile,
    required this.aspectRatio,
    this.poemId,
  });

  @override
  State<CoverCropScreen> createState() => _CoverCropScreenState();
}

class _CoverCropScreenState extends State<CoverCropScreen> {
  Uint8List? _bytes;       // بايتات النسخة المعروضة (بعد أي تدوير)
  int? _imgW;              // أبعاد النسخة المعروضة
  int? _imgH;
  bool _loading = true;
  bool _rotating = false;
  bool _processing = false;
  String? _loadError;

  double _scale = 1.0;     // تكبير المستخدم فوق مقياس التغطية
  Offset _offset = Offset.zero;
  double _baseScaleAtGestureStart = 1.0;
  Offset _offsetAtGestureStart = Offset.zero;

  double get _ar {
    final ar = widget.aspectRatio;
    return (ar.isFinite && ar > 0) ? ar : 9 / 16;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final bytes = await widget.sourceFile.readAsBytes();
      final dims = await ImageThumbnailService.instance.probeDimensions(bytes);
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _imgW = dims?.width;
        _imgH = dims?.height;
        _loading = false;
        _loadError = dims == null ? 'تعذر قراءة أبعاد الصورة' : null;
      });
    } catch (e) {
      AppLogger.info('CoverCropScreen load failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'تعذر فتح الصورة المختارة';
      });
    }
  }

  /// حجم إطار القص (بكسل منطقي) — يُشتق من حجم الشاشة، ونفس المعادلة
  /// تُستخدم في الحساب النهائي للقص (لا افتراضات بين الواجهة والمعالج).
  ({double vw, double vh}) _viewportFor(Size screen) {
    const maxSidePadding = 24.0;  // 12px من كل جانب
    const verticalReserve = 168.0; // شريط علوي + أزرار تحتية + هوامش
    final maxW = screen.width - maxSidePadding * 2;
    final maxH = screen.height - verticalReserve;
    var vw = maxW;
    var vh = vw / _ar;
    if (vh > maxH && maxH > 0) {
      vh = maxH;
      vw = vh * _ar;
    }
    return (vw: vw, vh: vh);
  }

  /// مقياس التغطية الأساسي + الحدود المسموحة للإزاحة عند مقياس محدد.
  ({double base, double drawW, double drawH}) _geometry(
      double viewportW, double viewportH, double userScale) {
    final w = (_imgW ?? 1).toDouble();
    final h = (_imgH ?? 1).toDouble();
    final base = coverBaseScale(
      imageW: w,
      imageH: h,
      viewportW: viewportW,
      viewportH: viewportH,
    );
    final eff = base * (userScale < 1 ? 1.0 : userScale);
    return (base: base, drawW: w * eff, drawH: h * eff);
  }

  Offset _clampOffset(Offset raw, double viewportW, double viewportH,
      double userScale) {
    final geo = _geometry(viewportW, viewportH, userScale);
    // الإزاحة تُقاس من موضع التوسيط؛ الحدود تجعل حواف الصورة تظل مغطية.
    final maxDx = (geo.drawW - viewportW) / 2;
    final maxDy = (geo.drawH - viewportH) / 2;
    return Offset(
      raw.dx.clamp(-maxDx, maxDx),
      raw.dy.clamp(-maxDy, maxDy),
    );
  }

  void _onScaleStart(ScaleStartDetails _) {
    _baseScaleAtGestureStart = _scale;
    _offsetAtGestureStart = _offset;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, Size screen) {
    if (_bytes == null) return;
    final vp = _viewportFor(screen);
    final nextScale =
        (_baseScaleAtGestureStart * details.scale).clamp(1.0, 5.0);
    final nextOffset = _offsetAtGestureStart + details.focalPointDelta;
    setState(() {
      _scale = nextScale;
      _offset = _clampOffset(nextOffset, vp.vw, vp.vh, nextScale);
    });
  }

  void _onDoubleTap() {
    if (_bytes == null) return;
    setState(() {
      _scale = 1.0;
      _offset = Offset.zero;
    });
  }

  Future<void> _rotate() async {
    if (_bytes == null || _rotating) return;
    setState(() => _rotating = true);
    final rotated =
        await ImageThumbnailService.instance.rotateBytes(_bytes!, 90);
    if (!mounted) return;
    if (rotated == null) {
      setState(() => _rotating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تدوير الصورة')),
      );
      return;
    }
    final dims = await ImageThumbnailService.instance.probeDimensions(rotated);
    if (!mounted) return;
    setState(() {
      _bytes = rotated;
      _imgW = dims?.width;
      _imgH = dims?.height;
      _scale = 1.0;
      _offset = Offset.zero;
      _rotating = false;
    });
  }

  Future<void> _done(Size screen) async {
    if (_bytes == null || _processing) return;
    final vp = _viewportFor(screen);
    setState(() => _processing = true);
    final durable = await ImageThumbnailService.instance.cropToAspectDurable(
      _bytes!,
      aspectRatio: _ar,
      viewportW: vp.vw,
      viewportH: vp.vh,
      scale: _scale,
      offsetDx: _offset.dx,
      offsetDy: _offset.dy,
      poemId: widget.poemId,
    );
    if (!mounted) return;
    if (durable == null) {
      setState(() => _processing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر قص الصورة — حاول مجددًا')),
      );
      return;
    }
    Navigator.pop(context, durable.path);
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final vp = _viewportFor(screen);
    final geo = _geometry(vp.vw, vp.vh, _scale);
    final imgLeft = (vp.vw - geo.drawW) / 2 + _offset.dx;
    final imgTop = (vp.vh - geo.drawH) / 2 + _offset.dy;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('قص الغلاف',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'تدوير ٩٠°',
            icon: const Icon(Icons.rotate_90_degrees_ccw_outlined),
            onPressed: (_bytes == null || _rotating) ? null : _rotate,
          ),
          IconButton(
            tooltip: 'إعادة الضبط',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: _bytes == null ? null : _onDoubleTap,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                'اسحب للتحريك، واضغط بإصبعين للتكبير — الغلاف يحتفظ بنسبة الفيديو تلقائيًا',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12, color: Colors.white.withValues(alpha: 0.75)),
              ),
            ),
            Expanded(
              child: Center(
                child: _buildEditor(screen, vp, geo, imgLeft, imgTop),
              ),
            ),
            _buildBottomPanel(screen),
          ],
        ),
      ),
    );
  }

  Widget _buildEditor(Size screen, ({double vw, double vh}) vp,
      ({double base, double drawW, double drawH}) geo,
      double imgLeft, double imgTop) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_bytes == null || _loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined,
                size: 48, color: Colors.white.withValues(alpha: 0.6)),
            const SizedBox(height: 12),
            Text(_loadError ?? 'تعذر فتح الصورة',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('عودة'),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: (d) => _onScaleUpdate(d, screen),
      onDoubleTap: _onDoubleTap,
      child: SizedBox(
        width: vp.vw,
        height: vp.vh,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // الصورة — موضعها ومقياسها محسوبان يدويًا
              Positioned(
                left: imgLeft,
                top: imgTop,
                width: geo.drawW,
                height: geo.drawH,
                child: Image.memory(
                  _bytes!,
                  fit: BoxFit.fill,
                  gaplessPlayback: true,
                ),
              ),
              // شبكة الثلثين — إرشاد تكوين
              const Positioned.fill(child: CustomPaint(painter: _ThirdsGridPainter())),
              // حدود الإطار
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              if (_rotating)
                Container(
                  color: Colors.black45,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel(Size screen) {
    final zoomPercent = ((_scale - 1) / 4 * 100).round();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Row(
        children: [
          Icon(Icons.zoom_in_rounded,
              size: 18, color: Colors.white.withValues(alpha: 0.7)),
          Expanded(
            child: Slider(
              value: _scale,
              min: 1.0,
              max: 5.0,
              onChanged: _bytes == null
                  ? null
                  : (v) {
                      final vp = _viewportFor(screen);
                      setState(() {
                        _scale = v;
                        _offset = _clampOffset(_offset, vp.vw, vp.vh, v);
                      });
                    },
            ),
          ),
          SizedBox(
            width: 44,
            child: Text('+$zoomPercent%',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 11, color: Colors.white.withValues(alpha: 0.75))),
          ),
          const SizedBox(width: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: (_bytes == null || _processing) ? null : () => _done(screen),
              child: _processing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('تم',
                      style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThirdsGridPainter extends CustomPainter {
  const _ThirdsGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 0.8;
    for (var i = 1; i <= 2; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ThirdsGridPainter oldDelegate) => false;
}
