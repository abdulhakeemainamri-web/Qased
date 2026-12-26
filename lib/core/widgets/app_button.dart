import 'package:flutter/material.dart';
import '../theme/app_semantic_colors.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;
  final double? width;
  final double height;
  final ButtonVariant variant;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.width,
    this.height = 56,
    this.variant = ButtonVariant.primary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final enabled = isEnabled && !isLoading;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    ButtonStyle styleFor(ButtonVariant variant) {
      return ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(width ?? 48, height)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        shape: WidgetStatePropertyAll(shape),
        textStyle: WidgetStatePropertyAll(
          Theme.of(context).textTheme.labelLarge,
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return scheme.surfaceContainerHighest;
          }
          return switch (variant) {
            ButtonVariant.primary => scheme.primary,
            ButtonVariant.secondary => scheme.secondaryContainer,
            ButtonVariant.outline => Colors.transparent,
          };
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return semantic.textDisabled;
          }
          return switch (variant) {
            ButtonVariant.primary => scheme.onPrimary,
            ButtonVariant.secondary => scheme.onSecondaryContainer,
            ButtonVariant.outline => semantic.brandText,
          };
        }),
        side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
          if (variant != ButtonVariant.outline) return null;
          return BorderSide(
            color: states.contains(WidgetState.disabled)
                ? semantic.borderSubtle
                : scheme.primary,
            width: 1.5,
          );
        }),
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return (variant == ButtonVariant.primary
                    ? scheme.onPrimary
                    : semantic.brandText)
                .withValues(alpha: 0.12);
          }
          return null;
        }),
      );
    }

    final buttonChild = isLoading
        ? SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == ButtonVariant.primary
                    ? scheme.onPrimary
                    : semantic.brandText,
              ),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final button = switch (variant) {
      ButtonVariant.primary => ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: styleFor(variant),
          child: buttonChild,
        ),
      ButtonVariant.secondary => FilledButton(
          onPressed: enabled ? onPressed : null,
          style: styleFor(variant),
          child: buttonChild,
        ),
      ButtonVariant.outline => OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: styleFor(variant),
          child: buttonChild,
        ),
    };

    return SizedBox(width: width ?? double.infinity, height: height, child: button);
  }
}

enum ButtonVariant { primary, secondary, outline }
