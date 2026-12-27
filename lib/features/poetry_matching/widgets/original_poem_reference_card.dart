import 'package:flutter/material.dart';

import '../../../core/models/poem_source.dart';
import '../../../core/theme/app_semantic_colors.dart';
import '../../../core/widgets/user_avatar.dart';

/// بطاقة مرجع القصيدة الأساس عند عرض المجاراة (أو معاينة الأصل في الإنشاء).
///
/// تُبيّن العلاقة بوضوح: عنوان الأصل + صاحبه + مقتطف + سهم بصري دائم
/// (لا شجرة للمجاراة الواحدة — العمق مقصود = 1 في هذا الإصدار).
enum OriginalPoemReferenceCardStyle { compact, full }

class OriginalPoemReferenceCard extends StatelessWidget {
  const OriginalPoemReferenceCard({
    super.key,
    required this.originalPoem,
    this.style = OriginalPoemReferenceCardStyle.full,
    this.titleOverride,
  });

  final PoemSource originalPoem;
  final OriginalPoemReferenceCardStyle style;

  /// نص علوي اختياري (مثل: «مجاراة لـ») بدل النص الافتراضي.
  final String? titleOverride;

  String get _excerpt {
    final content = originalPoem.content.trim().replaceAll('\n', ' — ');
    if (content.length <= 140) return content;
    return '${content.substring(0, 140)}…';
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final poem = originalPoem.toPoemModel();
    final avatar = poem.getValidAvatarUrl();
    final isCompact = style == OriginalPoemReferenceCardStyle.compact;

    return Semantics(
      button: true,
      label: 'القصيدة الأصلية: ${poem.title} للشاعر ${poem.poetName}',
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: isCompact ? 0 : 16,
          vertical: isCompact ? 0 : 8,
        ),
        padding: EdgeInsets.all(isCompact ? 10 : 14),
        decoration: BoxDecoration(
          color: semantic.poetrySurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: context.brandTextColor.withValues(alpha: 0.35),
          ),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.subdirectory_arrow_left_rounded,
                      size: 16, color: context.brandTextColor),
                  const SizedBox(width: 6),
                  Text(
                    titleOverride ?? 'مجاراة لـ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: context.brandTextColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.menu_book_outlined,
                      size: 14, color: semantic.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'قصيدة أساس',
                    style: TextStyle(
                      fontSize: 11,
                      color: semantic.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserAvatar(
                    radius: isCompact ? 16 : 20,
                    imageRef: avatar.isEmpty ? null : avatar,
                    name: poem.poetName,
                    userId: poem.poetId,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          poem.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: isCompact ? 15 : 17,
                            fontWeight: FontWeight.bold,
                            color: context.brandTextColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          poem.poetName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isCompact ? 11 : 12.5,
                            color: semantic.textSecondary,
                          ),
                        ),
                        if (!isCompact) ...[
                          const SizedBox(height: 6),
                          Text(
                            _excerpt,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 13,
                              height: 1.7,
                              color: context.poetryTextColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.brandContainerColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      originalPoem.poemType,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.onBrandContainerColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
