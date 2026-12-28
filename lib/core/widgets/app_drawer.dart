import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_semantic_colors.dart';
import '../theme/app_design_tokens.dart';
import '../providers/auth_provider.dart';
import 'app_logo.dart';
import 'user_avatar.dart';

/// القائمة الجانبية الموحدة — هوية حقيقية واحدة + أقسام منظمة.
///
/// الهوية تُقرأ حصريًا من [AuthProvider] (الاسم، النوع، البلد، النبذة،
/// الصورة الحقيقية عبر [UserAvatar.getValidAvatarUrl]) — **لا بيانات
/// شكلية ولا اسم وهمي**. الأقسام:
///   حسابي  : الملف الشخصي · تعديل الملف الشخصي
///   محتواي : كتابة قصيدة (للشعراء) · أرشيف الملاحظات
///   التطبيق: الإعدادات (تتضمن المظهر والثيمات)
///   الجلسة : تسجيل الخروج (نمط خطر موحد مع تأكيد من المستدعي)
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onNavigateTab,
    required this.onOpenProfile,
    required this.onWritePoetry,
    required this.onOpenSettings,
    required this.onOpenArchive,
    required this.onOpenArena,
    required this.onSignOut,
  });

  /// الفهرس الدلالي للتبويب لتحديد البند النشط بصريًا.
  final int selectedIndex;

  /// التنقل لتبويب بفهرسه الدلالي (0/1/3/4).
  final ValueChanged<int> onNavigateTab;

  /// فتح شاشة تعديل الملف الشخصي.
  final VoidCallback onOpenProfile;

  /// فتح شاشة إنشاء/كتابة قصيدة جديدة (بند الشعراء).
  final VoidCallback onWritePoetry;

  /// فتح شاشة الإعدادات.
  final VoidCallback onOpenSettings;

  /// فتح شاشة أرشيف الملاحظات الشعرية.
  final VoidCallback onOpenArchive;

  /// فتح «ساحة المجاراة» (استكشاف المجاريات على الجهاز).
  final VoidCallback onOpenArena;

  /// تسجيل الخروج — التأكيد يُدار في المُستدعي (Behavior محفوظ حرفيًا).
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final topInset = MediaQuery.viewPaddingOf(context).top;

    return Drawer(
      backgroundColor: semantic.scaffoldBackground,
      width: 300,
      child: Material(
        color: Colors.transparent,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildHeader(context, topInset),
            const SizedBox(height: AppSpacing.sm),
            _sectionLabel(context, 'حسابي'),
            _item(
              context,
              icon: Icons.person_rounded,
              label: 'ملفي الشخصي',
              active: selectedIndex == 4,
              onTap: () => onNavigateTab(4),
            ),
            _item(
              context,
              icon: Icons.edit_note_rounded,
              label: 'تعديل الملف الشخصي',
              onTap: onOpenProfile,
            ),
            _sectionLabel(context, 'محتواي'),
            Consumer<AuthProvider>(
              builder: (context, auth, _) {
                final isPoet = auth.currentUser?.userType
                        .toString()
                        .contains('poet') ??
                    false;
                if (!isPoet) return const SizedBox.shrink();
                return _item(
                  context,
                  icon: Icons.edit_rounded,
                  label: 'كتابة قصيدة',
                  onTap: onWritePoetry,
                );
              },
            ),
            _item(
              context,
              icon: Icons.menu_book_rounded,
              label: 'أرشيف الملاحظات',
              onTap: onOpenArchive,
            ),
            _item(
              context,
              icon: Icons.diversity_3_rounded,
              label: 'ساحة المجاراة',
              trailing: 'كل المجاريات المتزامنة',
              onTap: onOpenArena,
            ),
            _sectionLabel(context, 'التطبيق'),
            _item(
              context,
              icon: Icons.settings_rounded,
              label: 'الإعدادات',
              trailing: 'يشمل المظهر والثيمات',
              onTap: onOpenSettings,
            ),
            _sectionLabel(context, 'الجلسة'),
            _signOutItem(context),
            const SizedBox(height: AppSpacing.xl2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl3),
              child: Divider(
                height: 1,
                thickness: 1,
                color: semantic.borderSubtle,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(child: AppLogo(size: 30, onDarkBackground: context.isDarkContent)),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: Text(
                'اتحاد الشعراء · منصة شعراء المسيرة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  color: semantic.textTertiary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double topInset) {
    final semantic = context.semanticColors;

    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final user = auth.currentUser;
        final userType =
            user?.userType.toString().split('.').last ?? 'reader';
        final typeLabel = userType.contains('poet') ? 'شاعر' : 'قارئ';
        final country = (user?.country ?? '').trim();
        final bio = (user?.bio ?? '').trim();
        final name = (user?.name ?? '').trim().isEmpty
            ? 'مستخدم'
            : user!.name.trim();

        return Container(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            topInset + AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          decoration: BoxDecoration(gradient: semantic.brandGradient),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: widget.onOpenProfile,
                    borderRadius: BorderRadius.circular(44),
                    child: Semantics(
                      button: true,
                      label: 'الملف الشخصي',
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: semantic.brandOnGradient
                                .withValues(alpha: 0.55),
                            width: 2.5,
                          ),
                        ),
                        child: UserAvatar(
                          imageRef: user?.getValidAvatarUrl(),
                          name: name,
                          userId: user?.id,
                          radius: 34,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: semantic.brandOnGradient,
                            fontFamily: 'Cairo',
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          country.isEmpty ? typeLabel : '$typeLabel · $country',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: semantic.brandOnGradient
                                .withValues(alpha: 0.88),
                            fontFamily: 'Cairo',
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (bio.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  bio,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                        semantic.brandOnGradient.withValues(alpha: 0.92),
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: () => onNavigateTab(4),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                splashColor:
                    semantic.brandOnGradient.withValues(alpha: 0.20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color:
                          semantic.brandOnGradient.withValues(alpha: 0.45),
                    ),
                    color:
                        semantic.brandOnGradient.withValues(alpha: 0.12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'عرض الملف الشخصي',
                        style: TextStyle(
                          color: semantic.brandOnGradient,
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.arrow_back_rounded,
                        size: 14,
                        color: semantic.brandOnGradient,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    final semantic = context.semanticColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xs + 2,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: semantic.textTertiary,
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
    String? trailing,
  }) {
    final semantic = context.semanticColors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 2,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          splashColor: semantic.brandContainer.withValues(alpha: 0.6),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md - 2,
            ),
            decoration: BoxDecoration(
              color: active
                  ? semantic.brandContainer.withValues(alpha: 0.5)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: active
                  ? Border.all(color: semantic.borderStrong, width: 1)
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: AppIconSize.defaultIcon,
                  color: active ? semantic.brandText : semantic.iconPrimary,
                ),
                const SizedBox(width: AppSpacing.md + 2),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.5,
                      fontWeight:
                          active ? FontWeight.w800 : FontWeight.w600,
                      color: active
                          ? semantic.brandText
                          : semantic.textPrimary,
                    ),
                  ),
                ),
                if (trailing != null)
                  Text(
                    trailing,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      color: semantic.textTertiary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _signOutItem(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 2,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSignOut,
          borderRadius: BorderRadius.circular(AppRadius.md),
          splashColor: error.withValues(alpha: 0.12),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md - 2,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .errorContainer
                  .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.logout_rounded,
                  size: AppIconSize.defaultIcon,
                  color: error,
                ),
                const SizedBox(width: AppSpacing.md + 2),
                Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: error,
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
