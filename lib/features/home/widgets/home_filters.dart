import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';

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
        ],
      ),
    );
  }

  Widget _buildEnhancedFilterChip(BuildContext context, String label, int index, IconData icon) {
    final isSelected = selectedIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.goldGradient : null,
                color: isSelected 
                    ? null 
                    : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected 
                      ? Colors.transparent 
                      : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade300),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: isSelected 
                        ? Colors.white 
                        : (isDark ? Colors.white70 : AppColors.textSecondary),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected 
                          ? Colors.white 
                          : (isDark ? Colors.white : AppColors.textPrimary),
                      fontFamily: 'Cairo',
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
