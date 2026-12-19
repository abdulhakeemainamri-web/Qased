import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/poem_model.dart';
import '../theme/app_colors.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                      style: GoogleFonts.amiri(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textLight
                            : AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      poem.poetName,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppColors.primaryGold,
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
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: isDark
                  ? Colors.grey[300]
                  : AppColors.textSecondary,
              height: 1.8,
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
                isDark,
              ),
              _buildStatChip(
                context,
                Icons.chat_bubble,
                poem.commentsCount.toString(),
                isDark,
              ),
              _buildStatChip(
                context,
                Icons.share,
                poem.sharesCount.toString(),
                isDark,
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
    bool isDark,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.primaryGold,
        ),
        const SizedBox(width: 4),
        Text(
          count,
          style: GoogleFonts.cairo(
            fontSize: 12,
            color: isDark
                ? Colors.grey[400]
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
