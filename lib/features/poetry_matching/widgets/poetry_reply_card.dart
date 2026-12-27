import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/models/poem_model.dart';
import '../../../core/theme/app_semantic_colors.dart';
import '../../../core/widgets/user_avatar.dart';

/// بطاقة جوابية في قوائم المجاريات — هوية مغايرة عن بطاقات المنشور:
/// حد ذهبي رقيق + شارة «مجاراة شعرية» + سطر مرجع الأصل.
class PoetryReplyCard extends StatelessWidget {
  const PoetryReplyCard({
    super.key,
    required this.reply,
    this.originalTitle,
    this.originalAuthorName,
    this.onOpen,
    this.onOpenOriginal,
  });

  final PoemModel reply;

  /// عنوان الأصل — يعرض عندما يكون المزوّد خارج سياق الأصل نفسه.
  final String? originalTitle;
  final String? originalAuthorName;

  final VoidCallback? onOpen;
  final VoidCallback? onOpenOriginal;

  String get _excerpt {
    final content = reply.content.trim().replaceAll('\n', ' — ');
    if (content.length <= 120) return content;
    return '${content.substring(0, 120)}…';
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final avatar = reply.getValidAvatarUrl();

    return Semantics(
      button: true,
      label: 'مجاراة ${reply.title} للشاعر ${reply.poetName}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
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
                      // شارة «مجاراة شعرية»
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: context.brandGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.auto_awesome,
                                size: 12, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'مجاراة شعرية',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        timeago.format(reply.createdAt, locale: 'ar'),
                        style: TextStyle(
                          fontSize: 11,
                          color: semantic.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      UserAvatar(
                        radius: 18,
                        imageRef: avatar.isEmpty ? null : avatar,
                        name: reply.poetName,
                        userId: reply.poetId,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reply.poetName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: semantic.textPrimary,
                              ),
                            ),
                            Text(
                              'الشاعر المجاري',
                              style: TextStyle(
                                fontSize: 10,
                                color: semantic.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (reply.likesCount > 0) ...[
                        Icon(Icons.favorite,
                            size: 14, color: context.likeColor),
                        const SizedBox(width: 3),
                        Text(
                          '${reply.likesCount}',
                          style: TextStyle(
                            fontSize: 11,
                            color: semantic.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    reply.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: context.brandTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 12.5,
                      height: 1.8,
                      color: context.poetryTextColor,
                    ),
                  ),
                  if ((originalTitle ?? '').isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.subdirectory_arrow_left_rounded,
                            size: 13, color: semantic.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'مجاراة لـ «$originalTitle»'
                            '${(originalAuthorName ?? '').isEmpty ? '' : ' — $originalAuthorName'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: semantic.textSecondary,
                            ),
                          ),
                        ),
                        if (onOpenOriginal != null)
                          InkWell(
                            onTap: onOpenOriginal,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 2),
                              child: Text(
                                'عرض الأصل',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: context.brandTextColor,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
