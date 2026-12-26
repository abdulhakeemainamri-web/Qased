import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../theme/app_semantic_colors.dart';
import 'app_card.dart';
import 'package:qased/core/services/app_logger.dart';

class UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onTap;
  final Widget? trailing;

  const UserCard({
    super.key,
    required this.user,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final isPoet = user.userType.toString().split('.').last == 'poet';

    return AppCard(
      onTap: onTap,
      isClickable: onTap != null,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: semantic.surfaceSubtle,
            backgroundImage: NetworkImage(user.getValidAvatarUrl()),
            onBackgroundImageError: (exception, stackTrace) {
              AppLogger.info('Failed to load avatar: $exception');
            },
            child: Icon(
              Icons.person_outline,
              size: 28,
              color: semantic.iconSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: semantic.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 4),
                Text(
                  isPoet ? 'شاعر' : 'قارئ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: semantic.brandText,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
