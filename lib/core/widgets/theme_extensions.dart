import 'package:flutter/material.dart';

extension ThemeColorsExt on BuildContext {
  // ============ خلفيات ============
  Color get primaryBackground => Theme.of(this).colorScheme.surface;
  Color get secondaryBackground => Theme.of(this).colorScheme.surfaceContainer;
  Color get cardBackground => Theme.of(this).colorScheme.surfaceContainerHigh;
  Color get appBarBackground => Theme.of(this).colorScheme.primary;
  
  // ============ النصوص ============
  Color get primaryText => Theme.of(this).colorScheme.onSurface;
  Color get secondaryText => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get hintText => Theme.of(this).colorScheme.outline;
  
  // ============ العناصر ============
  Color get iconColor => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get primaryIcon => Theme.of(this).colorScheme.primary;
  Color get dividerColor => Theme.of(this).colorScheme.outlineVariant;
  Color get borderColor => Theme.of(this).colorScheme.outline;
  
  // ============ الحالات ============
  Color get disabledColor => Theme.of(this).colorScheme.onSurface.withValues(alpha: 0.38);
  Color get successColor => const Color(0xFF4CAF50);
  Color get errorColor => Theme.of(this).colorScheme.error;
  Color get warningColor => const Color(0xFFF39C12);
  Color get infoColor => Theme.of(this).colorScheme.secondary;
  
  // ============ فحص الوضع ============
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Brightness get brightness => Theme.of(this).brightness;
  
  // ============ التدرجات ============
  LinearGradient get cardGradient {
    if (isDark) {
      return LinearGradient(
        colors: [
          cardBackground,
          cardBackground.withValues(alpha: 0.8),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else {
      return LinearGradient(
        colors: [
          cardBackground,
          cardBackground.withValues(alpha: 0.9),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
  }
  
  // ============ Shadows ============
  BoxShadow get cardShadow {
    return BoxShadow(
      color: isDark 
        ? Colors.black.withValues(alpha: 0.3)
        : Colors.black.withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    );
  }
  
  BoxShadow get subtleShadow {
    return BoxShadow(
      color: isDark 
        ? Colors.black.withValues(alpha: 0.15)
        : Colors.black.withValues(alpha: 0.05),
      blurRadius: 8,
      offset: const Offset(0, 2),
    );
  }
}
