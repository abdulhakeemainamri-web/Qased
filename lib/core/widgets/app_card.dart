import 'package:flutter/material.dart';
import '../theme/app_semantic_colors.dart';
import '../theme/app_design_tokens.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final double borderRadius;
  final List<BoxShadow>? shadow;
  final void Function()? onTap;
  final bool isClickable;
  final LinearGradient? gradient;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.borderRadius = AppRadius.lg,
    this.shadow,
    this.onTap,
    this.isClickable = false,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final bgColor = backgroundColor ?? semantic.cardSurface;
    final radius = BorderRadius.circular(borderRadius);
    final boxShadow = shadow ?? [context.cardShadow];

    final content = Container(
      decoration: BoxDecoration(
        color: gradient == null ? bgColor : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(color: semantic.borderSubtle),
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );

    if (!isClickable || onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: content,
      ),
    );
  }
}
