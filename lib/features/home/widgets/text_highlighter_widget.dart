import 'package:flutter/material.dart';
import '../../../core/theme/app_semantic_colors.dart';

class TextHighlighterWidget extends StatelessWidget {
  final String text;
  final List<String> highlightWords;
  final TextStyle baseStyle;
  final Color? highlightColor;

  const TextHighlighterWidget({
    super.key,
    required this.text,
    this.highlightWords = const [],
    required this.baseStyle,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final effectiveHighlight = highlightColor ?? semantic.poetryHighlight;
    final effectiveIsDark = context.isDarkContent;
    if (highlightWords.isEmpty) {
      return Text(text, style: baseStyle);
    }

    final words = text.split(' ');
    final spans = <InlineSpan>[];

    for (var word in words) {
      final shouldHighlight = highlightWords.any(
        (hw) => word.toLowerCase().contains(hw.toLowerCase()),
      );

      if (shouldHighlight) {
        spans.add(
          WidgetSpan(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
              decoration: BoxDecoration(
                color: effectiveHighlight.withValues(
                  alpha: effectiveIsDark ? 0.5 : 0.55,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                word,
                style: baseStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  backgroundColor: effectiveHighlight.withValues(
                    alpha: effectiveIsDark ? 0.35 : 0.4,
                  ),
                ),
              ),
            ),
          ),
        );
      } else {
        spans.add(TextSpan(text: word, style: baseStyle));
      }

      if (word != words.last) {
        spans.add(TextSpan(text: ' ', style: baseStyle));
      }
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }
}

class KeywordExtractor {
  static List<String> extractKeywords(String text) {
    final words = text
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 3)
        .map(
            (word) => word.replaceAll(RegExp(r'[^\u0600-\u06FFa-zA-Z0-9]'), ''))
        .where((word) => word.isNotEmpty)
        .toList();

    final Map<String, int> frequency = {};
    for (var word in words) {
      final lowerWord = word.toLowerCase();
      frequency[lowerWord] = (frequency[lowerWord] ?? 0) + 1;
    }

    final sortedWords = frequency.entries.where((e) => e.value >= 2).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedWords.take(5).map((e) => e.key).toList();
  }
}
