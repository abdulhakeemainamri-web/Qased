import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_semantic_colors.dart';

class AdvancedInteractionsWidget extends StatefulWidget {
  final String poemText;
  final String poemTitle;
  final VoidCallback onCopy;

  const AdvancedInteractionsWidget({
    super.key,
    required this.poemText,
    required this.poemTitle,
    required this.onCopy,
  });

  @override
  State<AdvancedInteractionsWidget> createState() =>
      _AdvancedInteractionsWidgetState();
}

class _AdvancedInteractionsWidgetState
    extends State<AdvancedInteractionsWidget> {
  bool _isExpanded = false;

  Future<void> _copyToClipboard() async {
    try {
      final textToCopy = '${widget.poemTitle}\n\n${widget.poemText}';
      await Clipboard.setData(ClipboardData(text: textToCopy));

      if (mounted) {
        widget.onCopy();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              '✓ تم نسخ النص إلى الحافظة',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Copy error: $e');
    }
  }

  Future<void> _copyLine(String line) async {
    try {
      await Clipboard.setData(ClipboardData(text: line));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              '✓ تم نسخ البيت الشعري',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            duration: const Duration(milliseconds: 1500),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Copy line error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.poemText.split('\n').where((l) => l.isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: context.semanticColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.brandTextColor.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
                HapticFeedback.lightImpact();
              },
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  Icon(
                    _isExpanded
                        ? Icons.unfold_less_rounded
                        : Icons.unfold_more_rounded,
                    size: 18,
                    color: context.brandTextColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isExpanded
                        ? 'إخفاء خيارات النسخ'
                        : 'عرض خيارات النسخ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: context.brandTextColor,
                    ),
                  ),
                  const Spacer(),
                  if (_isExpanded)
                    IconButton(
                      onPressed: _copyToClipboard,
                      icon: const Icon(Icons.content_copy_rounded),
                      iconSize: 18,
                      color: context.brandTextColor,
                      tooltip: 'نسخ الكل',
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_isExpanded) ...[
          const SizedBox(height: 12),
          ...List.generate(
            lines.length,
            (index) => _buildCopyableLine(lines[index], index),
          ),
        ],
      ],
    );
  }

  Widget _buildCopyableLine(String line, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onLongPress: () {
            _copyLine(line);
          },
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'اضغط طويل لنسخ البيت الشعري',
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
                duration: const Duration(milliseconds: 1500),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.semanticColors.surfaceSubtle.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: context.brandTextColor.withValues(alpha: 0.18),
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                Text(
                  '${index + 1}.',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.brandTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    line,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.poetryTextColor,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: context.brandTextColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
