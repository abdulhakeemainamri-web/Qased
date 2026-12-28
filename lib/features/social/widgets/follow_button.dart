import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/data/di/service_locator.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_semantic_colors.dart';

/// زر المتابعة/إلغاء المتابعة — مركزي، لا يُعيد بناء الشاشة.
/// يدير الحالات: غير مسجّل / ذات / جارٍ التنفيذ / يتابع / لا يتابع.
class FollowButton extends StatefulWidget {
  const FollowButton({
    super.key,
    required this.userId,
    this.initialFollowing,
    this.onChanged,
    this.compact = false,
    this.dense = false,
  });

  /// المعرّف الثابت للحساب الهدف (لا الاسم).
  final String userId;

  /// إن توفرت تعرف مسبقًا (مثلاً من صف القائمة) — تُعفى من استعلام أولي.
  final bool? initialFollowing;

  /// يُستدعى بعد نجاح التبديل (متبوعًا بالحالة الجديدة).
  final ValueChanged<bool>? onChanged;
  final bool compact;
  final bool dense;

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  bool _following = false;
  bool _busy = false;
  bool _loaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialFollowing;
    if (initial != null) {
      _following = initial;
      _loaded = true;
    } else {
      _resolve();
    }
  }

  @override
  void didUpdateWidget(covariant FollowButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.initialFollowing != widget.initialFollowing) {
      final initial = widget.initialFollowing;
      if (initial != null) {
        setState(() {
          _following = initial;
          _loaded = true;
          _error = null;
        });
      } else {
        _loaded = false;
        _resolve();
      }
    }
  }

  Future<void> _resolve() async {
    final me = context.read<AuthProvider>().currentUser?.id;
    if (me == null || me == widget.userId) {
      if (mounted) {
        setState(() {
          _loaded = true; // الزر يُخفى لاحقًا للزائر/الذات
        });
      }
      return;
    }
    try {
      final repo = ServiceLocator.instance.socialRepository;
      repo.currentUserId ??= me;
      final following = await repo.isFollowing(widget.userId);
      if (!mounted) return;
      setState(() {
        _following = following;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loaded = true;
        _error = 'تعذّرت معرفة حالة المتابعة';
      });
    }
  }

  Future<void> _toggle() async {
    final me = context.read<AuthProvider>().currentUser?.id;
    if (me == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سجّل الدخول لمتابعة الشعراء')),
      );
      return;
    }
    if (me == widget.userId || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final wasFollowing = _following;
    // تفاؤل: انعكس فورًا؛ عند الفشل نعيد الحالة.
    setState(() => _following = !wasFollowing);
    try {
      final repo = ServiceLocator.instance.socialRepository;
      repo.currentUserId = me;
      if (wasFollowing) {
        await repo.unfollow(widget.userId);
      } else {
        await repo.follow(widget.userId);
      }
      widget.onChanged?.call(!wasFollowing);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _following = wasFollowing;
        _error = e is ArgumentError ? e.message?.toString() : 'تعذّرت المتابعة — تحقق من الاتصال';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthProvider>().currentUser?.id;
    if (me == null || me == widget.userId) return const SizedBox.shrink();

    final textColor = _following ? null : context.brandOnFilledColor;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          Text(
            _error!,
            style: TextStyle(
              color: context.errorColor,
              fontSize: 11,
              fontFamily: 'Cairo',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
        ],
        FilledButton(
          onPressed: _busy ? null : _toggle,
          style: FilledButton.styleFrom(
            backgroundColor:
                _following ? context.subtleSurfaceColor : context.brandColor,
            foregroundColor:
                _following ? context.primaryText : context.brandOnFilledColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: _following
                  ? BorderSide(color: context.borderSubtleColor)
                  : BorderSide.none,
            ),
            minimumSize: Size(0, widget.dense ? 32 : 40),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 12 : 16,
              vertical: widget.dense ? 6 : 10,
            ),
          ),
          child: _busy
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator.adaptive(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _following ? context.primaryText : textColor ?? Colors.white,
                    ),
                  ),
                )
              : Text(
                  !_loaded
                      ? '…'
                      : _following
                          ? 'تتم المتابعة'
                          : 'متابعة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: widget.dense ? 12 : 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ],
    );
  }
}
