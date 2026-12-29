import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:qased/core/services/media_storage_service.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';

/// معرض صور المنشور: تخطيط مختلف حسب العدد بدل قالب واحد قسري.
///
/// - صورة واحدة: نسبة طبيعية مقروءة من الصورة نفسها (بدل 16:10 القسرية).
/// - صورتان: صفّ متجاور بنصف العرض لكل منهما.
/// - ثلاث فأكثر: صورة رئيسية علوية + صف سفلي، والأخيرة تحمل شارة «+N».
/// يفتح النقر عارضاً بملء الشاشة (PageView + تكبير بالقرص).
class PostMediaGallery extends StatelessWidget {
  final List<String> images;

  const PostMediaGallery({super.key, required this.images});

  static const double _radius = 14;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (images.length == 1) {
          return _AdaptiveSingleImage(
            ref: images[0],
            width: width,
            onOpen: () => _openViewer(context, 0),
          );
        }
        if (images.length == 2) {
          final tileW = (width - _gap) / 2;
          final tileH = tileW * 10 / 16;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _tile(context, 0, tileW, tileH)),
              const SizedBox(width: _gap),
              Expanded(child: _tile(context, 1, tileW, tileH)),
            ],
          );
        }
        final bigH = width * 10 / 16;
        final smallW = (width - _gap) / 2;
        final smallH = smallW * 10 / 16;
        final remaining = images.length - 3;
        return Column(
          children: [
            _tile(context, 0, width, bigH),
            const SizedBox(height: _gap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _tile(context, 1, smallW, smallH)),
                const SizedBox(width: _gap),
                Expanded(
                  child: _tile(
                    context,
                    2,
                    smallW,
                    smallH,
                    badge: remaining > 0 ? '+$remaining' : null,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _tile(
    BuildContext context,
    int index,
    double width,
    double height, {
    String? badge,
  }) {
    final semantic = context.semanticColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openViewer(context, index),
        borderRadius: BorderRadius.circular(_radius),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _MediaImage(ref: images[index], fit: BoxFit.cover),
                if (badge != null)
                  Container(
                    color: semantic.mediaScrim.withValues(alpha: 0.55),
                    alignment: Alignment.center,
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: semantic.mediaForeground,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openViewer(BuildContext context, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _GalleryViewer(
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}

/// صورة منفردة تُعرض بنسبة أبعادها الحقيقية: تُقرأ مرة واحدة (وتُخزَّن
/// في كاش ثابت على طول الجلسة) بدل ارتفاع قسري 16:10 — فلا قصّ للمحتوى
/// المهم لا للعموديات ولا للصور البانورامية. تُقيَّد النسبة بين عمودية
/// طويلة (0.62) وأفقية عريضة (2.0) حتى لا تنتفخ بطاقة التغذية؛ وما قبل
/// اكتمال القراءة يُعرض بنفس شكل 16:10 السابقة (لا قفز بصري مزعج).
class _AdaptiveSingleImage extends StatefulWidget {
  const _AdaptiveSingleImage({
    required this.ref,
    required this.width,
    required this.onOpen,
  });

  final String ref;
  final double width;
  final VoidCallback onOpen;

  @override
  State<_AdaptiveSingleImage> createState() => _AdaptiveSingleImageState();
}

class _AdaptiveSingleImageState extends State<_AdaptiveSingleImage> {
  static final Map<String, double> _aspectCache = <String, double>{};

  static const double _minAspect = 0.62;
  static const double _maxAspect = 2.0;
  static const double _fallbackAspect = 16 / 10;

  double? _aspect;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void initState() {
    super.initState();
    _aspect = _aspectCache[widget.ref];
    if (_aspect == null) _resolve();
  }

  @override
  void dispose() {
    final stream = _stream;
    final listener = _listener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    super.dispose();
  }

  void _resolve() {
    final ref = widget.ref;
    final provider =
        MediaStorageService.classifyRef(ref) == MediaRefKind.localFile
            ? (FileImage(File(MediaStorageService.stripFileScheme(ref.trim())))
                as ImageProvider)
            : (CachedNetworkImageProvider(ref) as ImageProvider);
    _listener = ImageStreamListener(
      (info, _) {
        final w = info.image.width;
        final h = info.image.height;
        if (w > 0 && h > 0) {
          final aspect = (w / h).clamp(_minAspect, _maxAspect);
          _aspectCache[ref] = aspect;
          if (mounted) setState(() => _aspect = aspect);
        }
      },
      onError: (_, __) {
        // تُبقي الارتفاع الافتراضي؛ حدود الخطأ في _MediaImage تشرح نفسها
      },
    );
    _stream = provider.resolve(const ImageConfiguration());
    _stream!.addListener(_listener!);
  }

  @override
  Widget build(BuildContext context) {
    final aspect = _aspect ?? _fallbackAspect;
    final height = widget.width / aspect;
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onOpen,
          borderRadius: BorderRadius.circular(PostMediaGallery._radius),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(PostMediaGallery._radius),
            child: SizedBox(
              width: widget.width,
              height: height,
              child: _MediaImage(ref: widget.ref, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _GalleryViewer({required this.images, required this.initialIndex});

  @override
  State<_GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<_GalleryViewer> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Scaffold(
      backgroundColor: semantic.mediaScrim,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: semantic.mediaForeground,
        title: Text(
          '${_index + 1} / ${widget.images.length}',
          style: TextStyle(color: semantic.mediaForeground, fontSize: 14),
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Center(
              child: _MediaImage(ref: widget.images[index], fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}

/// صورة منشور واحدة بمصدر محلول حسب طبيعة المرجع:
/// رابط شبكة ← كاش شبكة؛ مسار محلي دائم ← ملف (يعمل دون اتصال)؛
/// ملف مفقود/تالف ← حالة خطأ واضحة بدل صورة مكسورة صامتة.
class _MediaImage extends StatelessWidget {
  final String ref;
  final BoxFit fit;

  const _MediaImage({required this.ref, required this.fit});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final error = Container(
      color: semantic.surfaceSubtle,
      child: Icon(
        Icons.broken_image_outlined,
        color: semantic.iconSecondary,
        size: 40,
      ),
    );
    if (MediaStorageService.classifyRef(ref) == MediaRefKind.localFile) {
      return Image.file(
        File(MediaStorageService.stripFileScheme(ref.trim())),
        fit: fit,
        errorBuilder: (context, err, stackTrace) => error,
      );
    }
    return CachedNetworkImage(
      imageUrl: ref,
      fit: fit,
      placeholder: (context, url) => Container(
        color: semantic.shimmerBase,
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (context, url, err) => error,
    );
  }
}
