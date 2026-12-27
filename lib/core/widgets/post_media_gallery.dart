import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:qased/core/services/media_storage_service.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';

/// معرض صور المنشور: تخطيط مختلف حسب العدد بدل قالب واحد قسري.
///
/// - صورة واحدة: عرض كامل بنسبة 16:10 (يستغل العرض دون اقتصاص عنيف).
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
          return _tile(context, 0, width, width * 10 / 16);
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
        errorBuilder: (context, error, stackTrace) => error,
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
