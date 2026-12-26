import 'package:flutter/material.dart';
import '../models/poem_model.dart';
import '../theme/app_semantic_colors.dart';
import 'app_card.dart';

class PoemCardWidget extends StatelessWidget {
  final PoemModel poem;
  final VoidCallback? onTap;
  final Widget? trailing;

  const PoemCardWidget({
    super.key,
    required this.poem,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return AppCard(
      onTap: onTap,
      isClickable: onTap != null,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      poem.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: semantic.poetryText,
                        fontFamily: 'Amiri',
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      poem.poetName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.brandText,
                        fontWeight: FontWeight.w700,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            poem.content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: semantic.poetrySecondaryText,
              height: 1.85,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatChip(
                context,
                Icons.favorite,
                poem.likesCount.toString(),
                semantic.like,
              ),
              _buildStatChip(
                context,
                Icons.chat_bubble,
                poem.commentsCount.toString(),
                semantic.commentAction,
              ),
              _buildStatChip(
                context,
                Icons.share,
                poem.sharesCount.toString(),
                semantic.share,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(
    BuildContext context,
    IconData icon,
    String count,
    Color iconColor,
  ) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        Text(
          count,
          style: theme.textTheme.bodySmall?.copyWith(
            color: semantic.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
