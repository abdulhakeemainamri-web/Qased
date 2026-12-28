import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_semantic_colors.dart';
import '../theme/app_design_tokens.dart';

/// شريط التنقل الرئيسي الموحد — كبسولة عائمة بزجاج دافئ بدل
/// BottomNavigationBar القياسي.
///
/// الأدوار والفهارس ثابتة من النسخة الأصلية للتطبيق (لا تتغير):
///   0 الرئيسية · 1 بحث · 3 الإشعارات · 4 الملف الشخصي
/// والموضع 2 محجوز لزر الإنشاء الذهبي في منتصف الكبسولة.
///
/// الشارة في الإشعارات حقيقية: تُغذّى ببثّ من مستودع الإشعارات المحلي
/// (لا نقطة ثابتة). المحتوى خلف الشريط يظهر لأن Scaffold يفعّل extendBody.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.unreadStream,
    required this.onCreateTap,
  });

  /// الفهرس الدلالي للتبويب النشط (0، 1، 3، 4).
  final int selectedIndex;

  /// يُستدعى عند اختيار تبويب — دائمًا بفهرسه الدلالي الأصلي.
  final ValueChanged<int> onDestinationSelected;

  /// بث عدد الإشعارات غير المقروءة الحي.
  final Stream<int> unreadStream;

  /// زر الإنشاء الذهبي في منتصف الشريط.
  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final isDark = context.isDarkContent;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final surface =
        isDark ? semantic.cardElevatedSurface : semantic.cardSurface;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: bottomInset > 0 ? bottomInset * 0.6 + 8 : 12,
      ),
      child: SizedBox(
        height: 84,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // الكبسولة العائمة
            SizedBox(
              height: 64,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: surface.withValues(alpha: isDark ? 0.97 : 0.94),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border:
                      Border.all(color: semantic.borderSubtle, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: semantic.shadowColor.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Row(
                    children: [
                      _destination(
                        context,
                        index: 0,
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'الرئيسية',
                      ),
                      _destination(
                        context,
                        index: 1,
                        icon: Icons.search_outlined,
                        activeIcon: Icons.search_rounded,
                        label: 'بحث',
                      ),
                      const SizedBox(width: 72),
                      _destination(
                        context,
                        index: 3,
                        icon: Icons.notifications_outlined,
                        activeIcon: Icons.notifications_rounded,
                        label: 'الإشعارات',
                        showUnreadBadge: true,
                      ),
                      _destination(
                        context,
                        index: 4,
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: 'الملف',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // زر الإنشاء الذهبي — يبرز فوق الكبسولة كمرساة بصرية
            Positioned(
              top: 0,
              child: _GoldenCreateButton(onTap: onCreateTap),
            ),
          ],
        ),
      ),
    );
  }

  Widget _destination(
    BuildContext context, {
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    bool showUnreadBadge = false,
  }) {
    final semantic = context.semanticColors;
    final isSelected = selectedIndex == index;

    Widget buildIcon(IconData shown) {
      if (!showUnreadBadge) {
        return _NavIcon(icon: shown, isSelected: isSelected);
      }
      return StreamBuilder<int>(
        stream: unreadStream,
        initialData: 0,
        builder: (context, snapshot) {
          final count = snapshot.data ?? 0;
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              _NavIcon(icon: shown, isSelected: isSelected),
              if (count > 0)
                PositionedDirectional(
                  top: -6,
                  end: 16,
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 20, minHeight: 20),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: isSelected
                            ? semantic.brandContainer
                            : semantic.cardElevatedSurface,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      count > 99 ? '+99' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Cairo',
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
    }

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: Tooltip(
          message: label,
          child: InkWell(
          onTap: () => onDestinationSelected(index),
          splashColor: semantic.brandContainer.withValues(alpha: 0.55),
          highlightColor: Colors.transparent,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: isSelected
                      ? const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6)
                      : const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? semantic.brandContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: buildIcon(isSelected ? activeIcon : icon),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight:
                        isSelected ? FontWeight.w800 : FontWeight.w500,
                    height: 1.3,
                    color: isSelected
                        ? semantic.brandText
                        : semantic.textSecondary,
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

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.isSelected});

  final IconData icon;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      child: Icon(
        icon,
        key: ValueKey('nav-icon-$icon-$isSelected'),
        size: AppIconSize.medium,
        color: isSelected ? semantic.brandText : semantic.textSecondary,
      ),
    );
  }
}

/// زر الإنشاء الذهبي — مرساة بصرية في منتصف الكبسولة.
///
/// حركة ضغطة واحدة (120ms تصغير 0.92) + هوبطик متوسط: استجابة فورية
/// دون إزاحة تخطيط. التسمية الدلالية تصف ما يحدث فعلًا — يفتح منشئ
/// المنشور الكامل (نص/صور/فيديو/صوت) وليس كتابة قصيدة فقط.
class _GoldenCreateButton extends StatefulWidget {
  const _GoldenCreateButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_GoldenCreateButton> createState() => _GoldenCreateButtonState();
}

class _GoldenCreateButtonState extends State<_GoldenCreateButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Semantics(
      button: true,
      label: 'إنشاء منشور جديد',
      child: Tooltip(
        message: 'إنشاء منشور جديد',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: () {
            HapticFeedback.mediumImpact();
            widget.onTap();
          },
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: Container(
              decoration: BoxDecoration(
                gradient: semantic.brandGradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: semantic.brandText.withValues(alpha: 0.45),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: SizedBox(
                width: 64,
                height: 64,
                child: Icon(
                  Icons.edit_rounded,
                  color: semantic.brandOnGradient,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
