import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/poem_model.dart';
import '../../../core/models/poem_source.dart';
import '../../../core/providers/interactions_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/utils/image_helper.dart';
import '../../poem_details/poem_details_screen.dart';
import 'video_player_widget.dart';
import 'audio_player_widget.dart';
import 'text_highlighter_widget.dart' show TextHighlighterWidget, KeywordExtractor;
import 'advanced_interactions_widget.dart';

class EnhancedPoemCard extends StatefulWidget {
  final PoemModel poem;
  final int index;
  final VoidCallback? onTap;

  const EnhancedPoemCard({
    super.key,
    required this.poem,
    required this.index,
    this.onTap,
  });

  @override
  State<EnhancedPoemCard> createState() => _EnhancedPoemCardState();
}

class _EnhancedPoemCardState extends State<EnhancedPoemCard> {
  bool _isExpanded = false;
  bool _showHighlight = false;
  List<String> _highlightedWords = [];
  late List<String> _extractedKeywords;

  @override
  void initState() {
    super.initState();
    _loadInteractionData();
    _extractedKeywords = KeywordExtractor.extractKeywords(widget.poem.content);
    _highlightedWords = _extractedKeywords;
  }

  Future<void> _loadInteractionData() async {
    final interactionsProvider = context.read<InteractionsProvider>();
    final authProvider = context.read<AuthProvider>();

    // Initialize counts from poem model if provider is empty (optimistic init)
    if (interactionsProvider.getLikeCount(widget.poem.id) == 0 &&
        widget.poem.likesCount > 0) {
      // We can't easily set private map, but we can rely on the fact that
      // if we call loadLikeCount it will fetch.
      // Ideally provider should have a 'setInitialCounts' method or we just wait for load.
    }

    if (authProvider.currentUser != null) {
      await interactionsProvider.loadLikeStatus(
          widget.poem.id, authProvider.currentUser!.id);
      await interactionsProvider.loadSaveStatus(
          widget.poem.id, authProvider.currentUser!.id);
    }

    // Load fresh counts
    await Future.wait([
      interactionsProvider.loadLikeCount(widget.poem.id),
      interactionsProvider.loadCommentCount(widget.poem.id),
      interactionsProvider.loadShareCount(widget.poem.id),
      interactionsProvider.loadViewCount(widget.poem.id),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InteractionsProvider>(
      builder: (context, interactionsProvider, _) {
        final isLiked = interactionsProvider.isLiked(widget.poem.id);
        final isSaved = interactionsProvider.isSaved(widget.poem.id);
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return _buildPoemCardContent(
            widget.poem, widget.index, isLiked, isSaved, isDark);
      },
    );
  }

  Widget _buildPoemCardContent(
    PoemModel poem,
    int index,
    bool isLiked,
    bool isSaved,
    bool isDark,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF2A2A3E),
                  const Color(0xFF1F1F2E),
                ]
              : [
                  Colors.white,
                  Colors.grey.shade50,
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 30,
            offset: const Offset(0, 12),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: AppColors.primaryGold.withValues(alpha: isDark ? 0.1 : 0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
            spreadRadius: 1,
          ),
          BoxShadow(
            color: AppColors.primaryGold.withValues(alpha: 0.02),
            blurRadius: 3,
            offset: const Offset(0, 0),
            spreadRadius: 3,
          ),
        ],
        border: Border.all(
          color: AppColors.primaryGold.withValues(alpha: isDark ? 0.2 : 0.08),
          width: 0.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: widget.onTap ?? () => _handleEnhancedPoemTap(poem),
          borderRadius: BorderRadius.circular(24),
          splashColor: AppColors.primaryGold.withValues(alpha: 0.15),
          highlightColor: AppColors.primaryGold.withValues(alpha: 0.08),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCardHeader(poem, isLiked, isSaved, isDark),
                    const SizedBox(height: 16),
                    _buildTitleSection(poem, isDark),
                    const SizedBox(height: 20),
                    _buildContentSection(poem, isDark),
                  ],
                ),
              ),
              if (poem.hasAudio) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(
                        height: 24,
                        thickness: 1,
                        color: AppColors.primaryGold.withValues(alpha: 0.1),
                      ),
                      AudioPlayerWidget(
                        audioUrl: poem.audioUrl!,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ],
              if (poem.hasVideo) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(
                        height: 24,
                        thickness: 1,
                        color: AppColors.primaryGold.withValues(alpha: 0.1),
                      ),
                      VideoPlayerWidget(
                        videoUrl: poem.videoUrl!,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(
                      height: 24,
                      thickness: 1,
                      color: AppColors.primaryGold.withValues(alpha: 0.1),
                    ),
                    _buildInteractionBar(poem, isLiked),
                    const SizedBox(height: 16),
                    AdvancedInteractionsWidget(
                      poemText: poem.content,
                      poemTitle: poem.title,
                      isDark: isDark,
                      onCopy: () {
                        HapticFeedback.mediumImpact();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(
    PoemModel poem,
    bool isLiked,
    bool isSaved,
    bool isDark,
  ) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
          ),
          child: ClipOval(
            child: CircleAvatar(
              backgroundImage:
                  ImageHelper.getImageProvider(poem.poetImage),
              backgroundColor: Colors.grey[400],
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                poem.poetName,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 12,
                    color: AppColors.textSecondary
                        .withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(poem.createdAt),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                      color: AppColors.textSecondary
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getPoemTypeString(poem.poemType),
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                        color: AppColors.primaryGold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.more_vert_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'save',
              child: Row(
                children: [
                  Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: AppColors.primaryGold,
                  ),
                  const SizedBox(width: 8),
                  Text(isSaved ? 'إزالة الحفظ' : 'حفظ القصيدة',
                      style: const TextStyle(fontFamily: 'Cairo')),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  const Icon(Icons.flag_outlined,
                      color: Colors.red),
                  const SizedBox(width: 8),
                  const Text('الإبلاغ',
                      style: TextStyle(fontFamily: 'Cairo')),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            HapticFeedback.lightImpact();
            if (value == 'save') {
              _handleEnhancedSave(poem);
            }
          },
        ),
      ],
    );
  }

  Widget _buildTitleSection(PoemModel poem, bool isDark) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [Colors.white, Colors.white.withValues(alpha: 0.9)]
            : [
                AppColors.textPrimary,
                AppColors.textPrimary.withValues(alpha: 0.95)
              ],
      ).createShader(bounds),
      child: Text(
        poem.title,
        style: const TextStyle(
          fontFamily: 'Amiri',
          fontWeight: FontWeight.w900,
          fontSize: 24,
          color: Colors.white,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildContentSection(PoemModel poem, bool isDark) {
    final displayText = _isExpanded || poem.content.length <= 150
        ? poem.content
        : '${poem.content.substring(0, 150)}...';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_showHighlight)
          TextHighlighterWidget(
            text: displayText,
            highlightWords: _highlightedWords,
            baseStyle: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              height: 1.7,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.8)
                  : AppColors.textSecondary,
            ),
            highlightColor: AppColors.primaryGold,
            isDark: isDark,
          )
        else
          Text(
            displayText,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w400,
              fontSize: 14,
              height: 1.7,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.8)
                  : AppColors.textSecondary,
            ),
            maxLines: _isExpanded ? null : 3,
            overflow: _isExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            if (poem.content.length > 150)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                  HapticFeedback.lightImpact();
                },
                child: Text(
                  _isExpanded ? 'إظهار أقل' : 'قراءة المزيد',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: AppColors.primaryGold,
                  ),
                ),
              ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showHighlight = !_showHighlight;
                });
                HapticFeedback.lightImpact();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _showHighlight
                      ? AppColors.primaryGold.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _showHighlight
                        ? AppColors.primaryGold
                        : AppColors.primaryGold.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showHighlight ? Icons.highlight_outlined : Icons.highlight,
                      size: 14,
                      color: _showHighlight
                          ? AppColors.primaryGold
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _showHighlight ? 'إيقاف' : 'تسليط',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                        color: _showHighlight
                            ? AppColors.primaryGold
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInteractionBar(PoemModel poem, bool isLiked) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Consumer<InteractionsProvider>(
            builder: (context, interactionsProvider, _) {
              final likesCount =
                  interactionsProvider.getLikeCount(poem.id);
              return _buildEnhancedInteractionButton(
                isLiked
                    ? Icons.favorite_rounded
                    : Icons.favorite_outline_rounded,
                likesCount,
                isLiked
                    ? Colors.red.shade500
                    : AppColors.textSecondary,
                () => _handleEnhancedLike(poem),
                isActive: isLiked,
              );
            },
          ),
          const SizedBox(width: 8),
          Consumer<InteractionsProvider>(
            builder: (context, interactionsProvider, _) {
              final commentsCount =
                  interactionsProvider.getCommentCount(poem.id);
              return _buildEnhancedInteractionButton(
                Icons.chat_bubble_outline_rounded,
                commentsCount,
                AppColors.commentBlue,
                () => _handleEnhancedComment(poem),
              );
            },
          ),
          const SizedBox(width: 8),
          Consumer<InteractionsProvider>(
            builder: (context, interactionsProvider, _) {
              final sharesCount =
                  interactionsProvider.getShareCount(poem.id);
              return _buildEnhancedInteractionButton(
                Icons.share_outlined,
                sharesCount > 0
                    ? sharesCount
                    : poem.sharesCount,
                Colors.green.shade500,
                () => _handleEnhancedShare(poem),
              );
            },
          ),
          const SizedBox(width: 8),
          Consumer<InteractionsProvider>(
            builder: (context, interactionsProvider, _) {
              final viewsCount =
                  interactionsProvider.getViewCount(poem.id);
              return _buildEnhancedInteractionButton(
                Icons.visibility_outlined,
                viewsCount > 0 ? viewsCount : poem.viewsCount,
                Colors.purple.shade500,
                () {},
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedInteractionButton(
    IconData icon,
    int count,
    Color color,
    VoidCallback onTap, {
    bool isActive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(20),
        splashColor: color.withValues(alpha: 0.2),
        highlightColor: color.withValues(alpha: 0.1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isActive
                ? color.withValues(alpha: isDark ? 0.25 : 0.12)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.transparent),
            border: Border.all(
              color: isActive
                  ? color.withValues(alpha: 0.4)
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.transparent),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isActive ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  icon,
                  size: 22,
                  color: isActive
                      ? color
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.7)
                          : color.withValues(alpha: 0.7)),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatCount(count),
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  color: isActive
                      ? color
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.6)
                          : AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count < 1000) return count.toString();
    if (count < 1000000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '${(count / 1000000).toStringAsFixed(1)}M';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 30) {
      return '${difference.inDays ~/ 30} شهر';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} دقيقة';
    } else {
      return 'الآن';
    }
  }

  String _getPoemTypeString(PoemType type) {
    switch (type) {
      case PoemType.classical:
        return 'شعر عمودي';
      case PoemType.free:
        return 'شعر حر';
      case PoemType.prose:
        return 'شعر نثري';
    }
  }

  void _handleEnhancedPoemTap(PoemModel poem) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PoemDetailsScreen(
          poem: PoemModelSource(poem),
        ),
      ),
    );
  }

  void _handleEnhancedLike(PoemModel poem) async {
    HapticFeedback.lightImpact();

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب تسجيل الدخول أولاً'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      final interactionsProvider = context.read<InteractionsProvider>();
      await interactionsProvider.toggleLike(
          poem.id, authProvider.currentUser!.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'فشل في الإعجاب، سيتم إعادة المحاولة',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      }
    }
  }

  void _handleEnhancedSave(PoemModel poem) async {
    HapticFeedback.lightImpact();

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب تسجيل الدخول أولاً'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      final interactionsProvider = context.read<InteractionsProvider>();
      final wasSaved = interactionsProvider.isSaved(poem.id);

      await interactionsProvider.toggleSave(
          poem.id, authProvider.currentUser!.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              !wasSaved
                  ? 'تم حفظ القصيدة في المفضلة'
                  : 'تم إزالة القصيدة من المفضلة',
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: AppColors.primaryGold,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'فشل في حفظ القصيدة، سيتم إعادة المحاولة',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      }
    }
  }

  void _handleEnhancedComment(PoemModel poem) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PoemDetailsScreen(
          poem: PoemModelSource(poem),
        ),
      ),
    );
  }

  void _handleEnhancedShare(PoemModel poem) async {
    HapticFeedback.mediumImpact();

    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id ?? 'anonymous';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'مشاركة القصيدة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.copy, color: Colors.blue),
              ),
              title: const Text(
                'نسخ النص',
                style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'نسخ نص القصيدة للحافظة',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
              ),
              onTap: () async {
                if (mounted) {
                  Navigator.pop(context);
                }
                await _copyToClipboard(poem);
                if (!mounted) return;
                // ignore: use_build_context_synchronously
                final interactionsProvider = context.read<InteractionsProvider>();
                await interactionsProvider.sharePoem(poem.id, userId);
              },
            ),
            // يمكن إضافة المزيد من خيارات المشاركة هنا مستقبلاً
          ],
        ),
      ),
    );
  }

  Future<void> _copyToClipboard(PoemModel poem) async {
    final videoInfo = poem.hasVideo ? '\n\n🎬 الفيديو: ${poem.videoUrl}' : '';
    final textToShare =
        '${poem.title}\n\n${poem.content}$videoInfo\n\n✍️ الشاعر: ${poem.poetName}\n📱 تمت المشاركة عبر تطبيق قاصد';
    await Clipboard.setData(ClipboardData(text: textToShare));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(poem.hasVideo 
              ? 'تم نسخ القصيدة والفيديو إلى الحافظة'
              : 'تم نسخ النص إلى الحافظة'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
