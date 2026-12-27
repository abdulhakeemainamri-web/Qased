import 'package:flutter/material.dart';
import 'package:video_compress/video_compress.dart';

import '../../../core/theme/app_semantic_colors.dart';
import '../../../core/services/video_compression_service.dart';

class VideoCompressionDialog extends StatefulWidget {
  final String originalSize;
  final VoidCallback onCancel;

  const VideoCompressionDialog({
    super.key,
    required this.originalSize,
    required this.onCancel,
  });

  @override
  State<VideoCompressionDialog> createState() => _VideoCompressionDialogState();
}

class _VideoCompressionDialogState extends State<VideoCompressionDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  double _progress = 0.0;
  bool _isCancelled = false;
  // نفس نمط الخدمة: نوع الاشتراك كما تعرّفه video_compress (subscribe → unsubscribe)
  dynamic _progressSub;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    // تقدّم حقيقي من الحزمة نفسها — بدل شريط متجمّد على 0%
    _progressSub = VideoCompress.compressProgress$.subscribe((p) {
      if (mounted) setState(() => _progress = p / 100);
    });
  }

  @override
  void dispose() {
    _progressSub?.unsubscribe();
    _animationController.dispose();
    super.dispose();
  }

  void _cancel() async {
    setState(() => _isCancelled = true);
    await VideoCompressionService().cancelCompression();
    if (mounted) {
      widget.onCancel();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: context.cardSurfaceColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: context.brandGradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.brandOnGradientColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.compress,
                      color: context.brandOnGradientColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'جاري ضغط الفيديو',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: context.brandOnGradientColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'يرجى عدم إغلاق التطبيق',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.brandOnGradientColor.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.brandContainerColor.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.brandContainerColor.withValues(alpha: 0.7),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'الحجم الأصلي',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: context.secondaryText,
                              ),
                            ),
                            Text(
                              widget.originalSize,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.brandTextColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _progress,
                            minHeight: 8,
                            backgroundColor:
                                context.brandTextColor.withValues(alpha: 0.18),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              context.brandTextColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'التقدم',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: context.secondaryText,
                              ),
                            ),
                            Text(
                              '${(_progress * 100).toStringAsFixed(0)}%',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.brandTextColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isCancelled ? null : _cancel,
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('إلغاء'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.errorContainerColor,
                        foregroundColor: context.onErrorContainerColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
