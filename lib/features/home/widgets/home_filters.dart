import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_semantic_colors.dart';

class HomeFilters extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const HomeFilters({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildEnhancedFilterChip(context, 'الكل', 0, Icons.all_inclusive_rounded),
          _buildEnhancedFilterChip(context, 'عمودي', 1, Icons.format_quote_rounded),
          _buildEnhancedFilterChip(context, 'حر', 2, Icons.auto_awesome_rounded),
          _buildEnhancedFilterChip(context, 'نثري', 3, Icons.text_format_rounded),
          _buildEnhancedFilterChip(context, 'مفضلة', 4, Icons.favorite_rounded),
          // خلاصة حقيقية: قصائد من تتابع — مصدرها SQLite (follows join poems)
          _buildEnhancedFilterChip(context, 'متابَعون', 5, Icons.group_outlined),
        ],
      ),
    );
  }

  Widget _buildEnhancedFilterChip(
    BuildContext context,
    String label,
    int index,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final isSelected = selectedIndex == index;
    final foreground =
        isSelected ? semantic.brandOnGradient : semantic.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onSelected(index);
          },
          borderRadius: BorderRadius.circular(25),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: isSelected ? semantic.brandGradient : null,
              color: isSelected ? null : semantic.surfaceSubtle,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: isSelected ? Colors.transparent : semantic.borderSubtle,
                width: 1,
              ),
              boxShadow: isSelected ? [context.subtleShadow] : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
