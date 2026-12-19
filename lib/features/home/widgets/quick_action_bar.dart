import 'package:flutter/material.dart';

typedef QuickActionCallback = Future<void> Function();

class QuickActionItem {
  final IconData icon;
  final String label;
  final Color color;
  final QuickActionCallback onTap;

  QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class QuickActionBar extends StatefulWidget {
  final List<QuickActionItem> actions;
  final bool isDark;

  const QuickActionBar({
    super.key,
    required this.actions,
    this.isDark = false,
  });

  @override
  State<QuickActionBar> createState() => _QuickActionBarState();
}

class _QuickActionBarState extends State<QuickActionBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        widget.actions.length,
        (index) => _buildQuickActionButton(
          widget.actions[index],
          index,
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(QuickActionItem action, int index) {
    final isHovered = _hoveredIndex == index;

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _hoveredIndex = index;
        });
      },
      onExit: (_) {
        setState(() {
          _hoveredIndex = null;
        });
      },
      child: AnimatedScale(
        scale: isHovered ? 1.1 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isHovered
                ? action.color.withValues(alpha: 0.2)
                : Colors.transparent,
            border: Border.all(
              color: isHovered
                  ? action.color
                  : action.color.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: action.color.withValues(alpha: 0.3),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                try {
                  await action.onTap();
                } catch (e) {
                  debugPrint('❌ Quick action error: $e');
                }
              },
              borderRadius: BorderRadius.circular(50),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  action.icon,
                  color: isHovered ? action.color : action.color.withValues(alpha: 0.7),
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
