import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/theme/app_colors.dart';
import '../../../core/models/poem_model.dart';
import '../../../core/providers/interactions_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/widgets/theme_extensions.dart';
import '../../../core/utils/image_helper.dart';
import '../../comments/comments_screen.dart';

/// كارت عرض القصيدة
class PoemCard extends StatefulWidget {
  final PoemModel poem;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback onTap;

  const PoemCard({
    super.key,
    required this.poem,
    this.onLike,
    this.onComment,
    this.onShare,
    required this.onTap,
  });

  @override
  State<PoemCard> createState() => _PoemCardState();
}

class _PoemCardState extends State<PoemCard> {
  late InteractionsProvider _interactionsProvider;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeInteractions();
  }

  void _initializeInteractions() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      _interactionsProvider = context.read<InteractionsProvider>();

      if (!_isInitialized && authProvider.currentUser != null) {
        _isInitialized = true;
        final userId = authProvider.currentUser!.id;

        // تحميل حالات التفاعلات
        _interactionsProvider.loadLikeStatus(widget.poem.id, userId);
        _interactionsProvider.loadSaveStatus(widget.poem.id, userId);

        // تسجيل المشاهدة
        _interactionsProvider.recordView(widget.poem.id, userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // تعيين اللغة العربية لـ timeago
    timeago.setLocaleMessages('ar', timeago.ArMessages());

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: context.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [context.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // هيدر الكارت (معلومات الشاعر)
            _buildHeader(),

            // محتوى القصيدة
            _buildContent(),

            // معلومات إضافية (نوع القصيدة، الوسوم)
            _buildMetadata(),

            Divider(
              height: 1,
              color: context.dividerColor,
            ),

            // أزرار التفاعل
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // صورة الشاعر (مع fallback)
          CircleAvatar(
            radius: 25,
            backgroundColor: AppColors.primaryGold.withValues(alpha: 0.2),
            backgroundImage: ImageHelper.getImageProvider(widget.poem.poetImage),
            child: Icon(
              Icons.person,
              color: AppColors.primaryGold,
              size: 28,
            ),
          ),

          const SizedBox(width: 12),

          // معلومات الشاعر
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.poem.poetName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.primaryText,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  timeago.format(widget.poem.createdAt, locale: 'ar'),
                  style: TextStyle(
                    fontSize: 12,
                    color: context.secondaryText.withValues(alpha: 0.7),
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),

          // زر القائمة
          IconButton(
            icon: const Icon(Icons.more_vert),
            color: context.iconColor,
            onPressed: () {
              // TODO: عرض قائمة الخيارات
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القصيدة
          Text(
            widget.poem.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGold,
              fontFamily: 'Amiri',
              height: 1.6,
            ),
          ),

          const SizedBox(height: 12),

          // محتوى القصيدة (معاينة)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.secondaryBackground.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryGold.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Text(
              widget.poem.preview,
              style: TextStyle(
                fontSize: 16,
                color: context.primaryText,
                fontFamily: 'Amiri',
                height: 1.8,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(height: 12),

          // زر قراءة المزيد
          if (widget.poem.content.split('\n').length > 2)
            Center(
              child: TextButton(
                onPressed: widget.onTap,
                child: const Text(
                  'قراءة المزيد',
                  style: TextStyle(
                    color: AppColors.primaryGold,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetadata() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          // نوع القصيدة
          _buildChip(
            label: widget.poem.poemType.arabicName,
            icon: Icons.category_outlined,
            color: AppColors.primaryGold,
          ),

          // الوسوم
          ...widget.poem.tags.take(3).map((tag) => _buildChip(
                label: '#$tag',
                icon: Icons.tag,
                color: AppColors.commentBlue,
              )),

          // أيقونة الصوت إذا كان هناك تسجيل صوتي
          if (widget.poem.audioUrl != null)
            _buildChip(
              label: 'تسجيل صوتي',
              icon: Icons.mic_rounded,
              color: AppColors.shareGreen,
            ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Consumer<InteractionsProvider>(
      builder: (context, interactionsProvider, _) {
        final authProvider = context.read<AuthProvider>();
        final userId = authProvider.currentUser?.id ?? '';

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              // الإعجاب
              _buildActionButton(
                icon: interactionsProvider.isLiked(widget.poem.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                label: _formatCount(
                    interactionsProvider.getLikeCount(widget.poem.id)),
                color: AppColors.likeRed,
                onPressed: () => _handleLike(interactionsProvider, userId),
                isActive: interactionsProvider.isLiked(widget.poem.id),
              ),

              const SizedBox(width: 8),

              // التعليق
              _buildActionButton(
                icon: Icons.comment_outlined,
                label: _formatCount(widget.poem.commentsCount),
                color: AppColors.commentBlue,
                onPressed: () => _handleComment(),
              ),

              const SizedBox(width: 8),

              // المشاركة
              _buildActionButton(
                icon: Icons.share_outlined,
                label: _formatCount(widget.poem.sharesCount),
                color: AppColors.shareGreen,
                onPressed: () => _handleShare(interactionsProvider, userId),
              ),

              const Spacer(),

              // عدد المشاهدات
              Row(
                children: [
                  Icon(
                    Icons.visibility_outlined,
                    size: 18,
                    color: context.secondaryText.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatCount(widget.poem.viewsCount),
                    style: TextStyle(
                      fontSize: 13,
                      color: context.secondaryText.withValues(alpha: 0.6),
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 8),

              // زر الحفظ
              IconButton(
                icon: Icon(
                  interactionsProvider.isSaved(widget.poem.id)
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  color: interactionsProvider.isSaved(widget.poem.id)
                      ? AppColors.primaryGold
                      : context.iconColor,
                ),
                onPressed: () => _handleSave(interactionsProvider, userId),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleLike(InteractionsProvider provider, String userId) async {
    try {
      await provider.toggleLike(widget.poem.id, userId);
      if (mounted) {
        widget.onLike?.call();
        final isLiked = provider.isLiked(widget.poem.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isLiked ? '❤️ أعجبت بالقصيدة' : '💔 أزلت الإعجاب',
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor:
                isLiked ? AppColors.likeRed : AppColors.textSecondary,
            duration: const Duration(milliseconds: 500),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('خطأ في العملية'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _handleSave(InteractionsProvider provider, String userId) async {
    try {
      await provider.toggleSave(widget.poem.id, userId);
      if (mounted) {
        final isSaved = provider.isSaved(widget.poem.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isSaved ? '📚 تم حفظ القصيدة' : '🗑️ تم حذف من المحفوظات',
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: isSaved ? AppColors.success : AppColors.warning,
            duration: const Duration(milliseconds: 500),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('خطأ في العملية'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _handleShare(InteractionsProvider provider, String userId) async {
    try {
      await provider.sharePoem(widget.poem.id, userId);
      if (mounted) {
        widget.onShare?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              '✅ تم مشاركة القصيدة',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: AppColors.shareGreen,
            duration: const Duration(milliseconds: 500),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('خطأ في العملية'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _handleComment() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommentsScreen(poem: widget.poem),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
    bool isActive = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: isActive
              ? BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: color,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: color,
                  fontFamily: 'Cairo',
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}م';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}ك';
    }
    return count.toString();
  }
}
