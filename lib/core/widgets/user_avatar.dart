import 'package:flutter/material.dart';
import 'package:qased/core/theme/app_semantic_colors.dart';
import 'package:qased/core/utils/image_helper.dart';

/// صورة المستخدم الموحدة في كل مواضع التطبيق.
///
/// الترتيب الصارم:
/// 1. صورة حقيقية مرتبطة بالحساب — ملف محلي دائم (يعمل دون اتصال) أو
///    رابط شبكة، عبر [ImageHelper.getImageProvider] الذي يصنّف المرجع.
/// 2. عند غياب الصورة أو فشل تحميلها: أحرف افتتاحية من اسم المستخدم —
///    **لا صورة stock موحدة أبداً** (أُزيلت pravatar نهائياً).
///
/// يُعاد ضبط حالة الفشل عند تغير المرجع/المالك، والمفتاح فريد لكل
/// (مستخدم، مرجع) لمنع ظهور صورة مستخدم آخر عند إعادة تدوير الويدجت.
class UserAvatar extends StatefulWidget {
  /// مرجع الصورة الحقيقية: مسار محلي دائم أو رابط شبكة أو فارغ.
  final String? imageRef;

  /// اسم العرض لاشتقاق الأحرف الافتتاحية عند غياب الصورة.
  final String name;

  /// معرّف المالك — يدخل في مفتاح الكاش لمنع التلوث بين المستخدمين.
  final String? userId;

  final double radius;

  const UserAvatar({
    super.key,
    required this.imageRef,
    required this.name,
    this.userId,
    this.radius = 22,
  });

  @override
  State<UserAvatar> createState() => _UserAvatarState();
}

class _UserAvatarState extends State<UserAvatar> {
  bool _loadFailed = false;

  @override
  void didUpdateWidget(UserAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageRef != widget.imageRef ||
        oldWidget.userId != widget.userId) {
      _loadFailed = false;
    }
  }

  String get _initials {
    final trimmed = widget.name.trim();
    if (trimmed.isEmpty) return '؟';
    final parts =
        trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) {
      final word = parts.first;
      return word.length == 1 ? word : word.substring(0, 2);
    }
    return '${parts[0][0]}${parts[1][0]}';
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final provider =
        _loadFailed ? null : ImageHelper.getImageProvider(widget.imageRef);
    return CircleAvatar(
      key: ValueKey('avatar_${widget.userId ?? ''}_${widget.imageRef ?? ''}'),
      radius: widget.radius,
      backgroundColor: semantic.surfaceSubtle,
      backgroundImage: provider,
      onBackgroundImageError: provider == null
          ? null
          : (exception, stackTrace) {
              if (mounted) setState(() => _loadFailed = true);
            },
      child: provider == null
          ? Text(
              _initials,
              style: TextStyle(
                fontSize: widget.radius * 0.85,
                fontWeight: FontWeight.w700,
                color: semantic.brandText,
              ),
            )
          : null,
    );
  }
}
