import 'package:flutter/material.dart';

import '../../core/services/video_download_service.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/services/video_compression_service.dart';
import '../../core/widgets/video_player_widget.dart';
import '../../core/widgets/empty_state.dart';
import 'dart:io';

/// شاشة «التنزيلات»: الجارية / المكتملة / الفاشلة — إجراءات حقيقية
/// (إلغاء/إعادة/حذف/تشغيل الملف المحلي). لا بيانات وهمية ولا شاشات
/// فارغة بلا معنى.
class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  final _service = VideoDownloadService.instance;

  @override
  void initState() {
    super.initState();
    _service.load();
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('التنزيلات',
            style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        actions: [
          ListenableBuilder(
            listenable: _service,
            builder: (context, _) {
              if (_service.completed.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'مسح المكتملة (يُحذف الملفات محليًا)',
                icon: const Icon(Icons.delete_sweep_outlined),
                onPressed: () => _confirmClearAll(context),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          final active = _service.active;
          final completed = _service.completed;
          final failed = _service.failed;

          if (active.isEmpty && completed.isEmpty && failed.isEmpty) {
            return const EmptyState(
              icon: Icons.download_rounded,
              title: 'لا توجد تنزيلات بعد',
              description:
                  'نزّل الفيديوهات من زر التنزيل على أي بطاقة فيديو — ستجدها هنا وتعمل دون إنترنت.',
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              if (active.isNotEmpty) ...[
                _sectionHeader(semantic, 'قيد التنزيل', active.length),
                for (final item in active) _buildActiveTile(semantic, item),
                const SizedBox(height: 16),
              ],
              if (failed.isNotEmpty) ...[
                _sectionHeader(semantic, 'فشلت أو أُلغيت', failed.length),
                for (final item in failed) _buildFailedTile(semantic, item),
                const SizedBox(height: 16),
              ],
              if (completed.isNotEmpty) ...[
                _sectionHeader(semantic, 'مكتملة', completed.length),
                for (final item in completed) _buildCompletedTile(semantic, item),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeader(AppSemanticColors semantic, String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: semantic.textSecondary)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: semantic.surfaceSubtle,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$count',
                style: TextStyle(fontSize: 11, color: semantic.textTertiary)),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required AppSemanticColors semantic,
    required VideoDownloadItem item,
    required Widget trailing,
    Widget? subtitle,
    double? progress,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: semantic.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: semantic.borderSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 72,
                decoration: BoxDecoration(
                  color: semantic.mediaScrim,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.movie_outlined,
                    color: semantic.mediaForeground.withValues(alpha: 0.6)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: semantic.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (subtitle != null) subtitle,
                    if (progress != null) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress > 0 ? progress : null,
                          minHeight: 5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTile(AppSemanticColors semantic, VideoDownloadItem item) {
    final percent = (item.progress * 100).toStringAsFixed(0);
    return _tile(
      semantic: semantic,
      item: item,
      progress: item.progress,
      subtitle: Text(
        item.totalBytes != null ? '$percent% — جارٍ التنزيل…' : 'جارٍ الاتصال…',
        style: TextStyle(fontSize: 11.5, color: semantic.textTertiary),
      ),
      trailing: IconButton(
        tooltip: 'إلغاء التنزيل',
        icon: const Icon(Icons.cancel_outlined),
        color: semantic.iconSecondary,
        onPressed: () => _service.cancel(item.id),
      ),
    );
  }

  Widget _buildFailedTile(AppSemanticColors semantic, VideoDownloadItem item) {
    final reason = item.error ?? 'سبب غير معروف';
    return _tile(
      semantic: semantic,
      item: item,
      subtitle: Text(
        reason,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11.5, color: semantic.iconSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'إعادة المحاولة',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _service.retry(item.id),
          ),
          IconButton(
            tooltip: 'حذف',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _service.deleteLocal(item.id),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedTile(
      AppSemanticColors semantic, VideoDownloadItem item) {
    return _tile(
      semantic: semantic,
      item: item,
      onTap: () => _openLocal(context, item),
      subtitle: Text(
        'جاهز للتشغيل دون إنترنت',
        style: TextStyle(fontSize: 11.5, color: semantic.textTertiary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'حذف من الجهاز',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, item),
          ),
        ],
      ),
    );
  }

  void _openLocal(BuildContext context, VideoDownloadItem item) {
    final path = item.localPath;
    if (path == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(item.label,
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          body: Center(
            // نسبة العرض تُقرأ من الملف نفسه (getMediaInfo: أبعاد +
            // orientation مصححة) — بلا نسبة مخزنة في سجل التنزيل.
            child: _ProbedLocalVideoPlayer(path: path),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, VideoDownloadItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف التنزيل؟'),
        content: const Text(
            'سيُحذف الملف من جهازك وستحتاج لتنزيله من جديد لمشاهدته دون إنترنت.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _service.deleteLocal(item.id);
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح كل التنزيلات المكتملة؟'),
        content: const Text(
            'ستُحذف كل ملفات الفيديو المكتملة من جهازك (لا تؤثر على المنشورات نفسها).'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('مسح الكل'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _service.clearCompleted();
    }
  }
}


/// مشغّل ملف محلي يقرأ نسبة أبعاده الفعلية مرة واحدة من الملف
/// (أبعاد مصححة بالدوران — نفس مصدر editor/meta) بدل 16/9 placeholder
/// ثم نسبة المشغّل الخام التي قد تحمل أبعادًا غير مصححة.
class _ProbedLocalVideoPlayer extends StatefulWidget {
  final String path;
  const _ProbedLocalVideoPlayer({required this.path});

  @override
  State<_ProbedLocalVideoPlayer> createState() =>
      _ProbedLocalVideoPlayerState();
}

class _ProbedLocalVideoPlayerState extends State<_ProbedLocalVideoPlayer> {
  double? _ratio;

  @override
  void initState() {
    super.initState();
    _probe();
  }

  Future<void> _probe() async {
    try {
      final info = await VideoCompressionService()
          .getMediaInfo(File(widget.path));
      final ar = info?.effectiveAspectRatio;
      if (ar != null && ar.isFinite && ar > 0 && mounted) {
        setState(() => _ratio = ar);
      }
    } catch (_) {
      // تبقى النسبة null ⇒ placeholder ثم نسبة المشغّل بعد التهيئة
    }
  }

  @override
  Widget build(BuildContext context) {
    return VideoPlayerWidget(
      videoUrl: widget.path,
      lazy: false,
      maxHeight: null,
      aspectRatio: _ratio,
    );
  }
}
