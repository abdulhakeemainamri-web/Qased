import 'package:flutter/material.dart';
import '../theme/app_semantic_colors.dart';

class UnifiedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final double elevation;
  final LinearGradient? gradient;
  final VoidCallback? onBackPressed;

  const UnifiedAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.elevation = 0,
    this.gradient,
    this.onBackPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Container(
      decoration: BoxDecoration(
        gradient: gradient ?? semantic.headerGradient,
        border: Border(
          bottom: BorderSide(color: semantic.borderSubtle),
        ),
        boxShadow: elevation > 0 ? [context.subtleShadow] : null,
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: semantic.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: centerTitle,
        leading: leading ??
            (Navigator.of(context).canPop()
                ? IconButton(
                    tooltip: 'رجوع',
                    icon: const Icon(Icons.arrow_back_ios_new),
                    color: semantic.iconPrimary,
                    onPressed: onBackPressed ?? () => Navigator.pop(context),
                  )
                : null),
        title: Text(
          title,
          textDirection: TextDirection.rtl,
          style: theme.appBarTheme.titleTextStyle ??
              theme.textTheme.titleLarge,
        ),
        actions: actions,
        iconTheme: IconThemeData(color: semantic.iconPrimary),
      ),
    );
  }
}
