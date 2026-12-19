import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poem_source.dart';
import '../../core/models/comment_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/interactions_provider.dart';
import '../../core/widgets/offline_indicator.dart';
import '../home/widgets/video_player_widget.dart';
import 'package:qased/core/services/app_logger.dart';

class PoemDetailsScreen extends StatefulWidget {
  final PoemSource poem;

  const PoemDetailsScreen({super.key, required this.poem});

  @override
  State<PoemDetailsScreen> createState() => _PoemDetailsScreenState();
}

class _PoemDetailsScreenState extends State<PoemDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  late ScrollController _scrollController;
  bool isLiked = false;
  bool isSaved = false;
  bool isPlaying = false;
  bool _isLikeLoading = false;
  bool _isLoadingComments = true;

  late List<CommentModel> comments;

  String get poemId => widget.poem.id;
  String get poemTitle => widget.poem.title;
  String get poemContent => widget.poem.content;
  String get poemType => widget.poem.poemType;
  String get authorName => widget.poem.authorName;
  String get authorAvatar => widget.poem.authorAvatar;
  DateTime get createdAt => widget.poem.createdAt;
  int get likesCount => widget.poem.likesCount;
  int get commentsCount => widget.poem.commentsCount;
  int get sharesCount => widget.poem.sharesCount;
  int get viewsCount => widget.poem.viewsCount;
  List<String> get tags => widget.poem.tags;
  bool get hasAudio => widget.poem.hasAudio;
  bool get hasMusic => widget.poem.hasMusic;
  bool get hasVideo => widget.poem.hasVideo;
  String? get videoUrl => widget.poem.videoUrl;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    isLiked = widget.poem.isLiked;
    isSaved = widget.poem.isSaved;
    comments = [];

    _scrollController.addListener(_onScroll);

    // استخدام addPostFrameCallback لضمان توفر السياق
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLikeStatus();
      _loadCounts();
      _loadComments();
      _recordView();
    });
  }

  Future<void> _loadCounts() async {
    final interactionsProvider = context.read<InteractionsProvider>();
    await Future.wait([
      interactionsProvider.loadLikeCount(poemId),
      interactionsProvider.loadCommentCount(poemId),
      interactionsProvider.loadShareCount(poemId),
      interactionsProvider.loadViewCount(poemId),
    ]);
  }

  Future<void> _recordView() async {
    final authProvider = context.read<AuthProvider>();
    final interactionsProvider = context.read<InteractionsProvider>();
    final userId = authProvider.currentUser?.id ?? 'anonymous';

    await interactionsProvider.recordView(poemId, userId);
  }

  void _onScroll() {
    final interactionsProvider = context.read<InteractionsProvider>();

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 500) {
      if (interactionsProvider.hasMoreComments(poemId) &&
          !interactionsProvider.isLoadingMoreComments(poemId)) {
        interactionsProvider.loadMoreComments(poemId);
      }
    }
  }

  Future<void> _loadComments() async {
    try {
      final interactionsProvider = context.read<InteractionsProvider>();
      await interactionsProvider.loadComments(poemId);

      if (mounted) {
        setState(() {
          comments = interactionsProvider.getComments(poemId);
          _isLoadingComments = false;
        });
      }
    } catch (e) {
      AppLogger.info('❌ Error loading comments: $e');
      if (mounted) {
        setState(() {
          _isLoadingComments = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _checkLikeStatus() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) return;

    final interactionsProvider = context.read<InteractionsProvider>();
    await interactionsProvider.loadLikeStatus(
        poemId, authProvider.currentUser!.id);
    await interactionsProvider.loadSaveStatus(
        poemId, authProvider.currentUser!.id);
  }

  void _toggleLike() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
      );
      return;
    }

    setState(() => _isLikeLoading = true);

    try {
      final interactionsProvider = context.read<InteractionsProvider>();
      await interactionsProvider.toggleLike(
          poemId, authProvider.currentUser!.id);

      if (mounted) {
        setState(() {
          _isLikeLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLikeLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
      AppLogger.info('❌ Error toggling like: $e');
    }
  }

  void _toggleSave() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
      );
      return;
    }

    try {
      final interactionsProvider = context.read<InteractionsProvider>();
      await interactionsProvider.toggleSave(
          poemId, authProvider.currentUser!.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  void _toggleAudioPlay() {
    setState(() {
      isPlaying = !isPlaying;
    });
  }

  Future<void> _sharePoem() async {
    final interactionsProvider = context.read<InteractionsProvider>();
    final authProvider = context.read<AuthProvider>();
    
    try {
      final shareText = _buildShareText();
      
      Clipboard.setData(ClipboardData(text: shareText));
      
      await interactionsProvider.sharePoem(poemId, authProvider.currentUser?.id ?? 'anonymous');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم نسخ رابط المشاركة إلى الحافظة'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      AppLogger.info('❌ Share error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في المشاركة: $e')),
        );
      }
    }
  }

  String _buildShareText() {
    final text = '''
📖 $poemTitle
✍️ للشاعر: $authorName

🎬 ${hasVideo ? 'يتضمن فيديو' : ''}

"${poemContent.substring(0, (poemContent.length > 100 ? 100 : poemContent.length))}..."

#الشعر #قاسد #Qased
''';
    return text.trim();
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
      );
      return;
    }

    final commentText = _commentController.text.trim();
    _commentController.clear();

    try {
      final interactionsProvider = context.read<InteractionsProvider>();
      await interactionsProvider.addComment(
        poemId: poemId,
        userId: authProvider.currentUser!.id,
        userName: authProvider.currentUser!.name,
        userImage: authProvider.currentUser!.getValidAvatarUrl(),
        content: commentText,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم إضافة التعليق بنجاح')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في إضافة التعليق: $e')),
        );
      }
      AppLogger.info('❌ Error adding comment: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // AppBar مع تأثير الشفافية
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      FadeInDown(
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.grey[300],
                          backgroundImage: NetworkImage(authorAvatar),
                          onBackgroundImageError: (exception, stackTrace) {
                            AppLogger.info(
                                '⚠️ Failed to load author avatar: $exception');
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeInDown(
                        delay: const Duration(milliseconds: 200),
                        child: Text(
                          authorName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      FadeInDown(
                        delay: const Duration(milliseconds: 300),
                        child: Text(
                          timeago.format(createdAt, locale: 'ar'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // OfflineIndicator
            SliverToBoxAdapter(
              child: OfflineIndicator(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              ),
            ),

            // محتوى القصيدة
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // عنوان القصيدة
                  FadeInUp(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        boxShadow: [AppColors.cardShadow],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            poemTitle,
                            style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(
                                      fontFamily: 'Amiri',
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                      height: 1.8,
                                    ) ??
                                TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                  height: 1.8,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildChip(
                                poemType,
                                AppColors.primary,
                                Icons.category_outlined,
                              ),
                              if (hasAudio)
                                _buildChip(
                                  'تسجيل صوتي',
                                  AppColors.accent,
                                  Icons.mic,
                                ),
                              if (hasMusic)
                                _buildChip(
                                  'موسيقى',
                                  Colors.purple,
                                  Icons.music_note,
                                ),
                              if (hasVideo)
                                _buildChip(
                                  'فيديو',
                                  Colors.cyan,
                                  Icons.videocam,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // مشغل الصوت (إذا كان متوفراً)
                  if (hasAudio)
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppColors.poeticGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _toggleAudioPlay,
                              icon: Icon(
                                isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_filled,
                                size: 48,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'استمع للقصيدة بصوت الشاعر',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  LinearProgressIndicator(
                                    value: isPlaying ? 0.3 : 0,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.3),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // مشغل الفيديو (إذا كان متوفراً)
                  if (hasVideo && videoUrl != null && videoUrl!.isNotEmpty)
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: VideoPlayerWidget(
                          videoUrl: videoUrl!,
                          isDark: Theme.of(context).brightness == Brightness.dark,
                          lazy: false,
                        ),
                      ),
                    ),

                  // نص القصيدة
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Theme.of(context).colorScheme.surface
                            : AppColors.secondaryCream,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColors.primary
                                .withValues(alpha: isDark ? 0.2 : 0.3),
                            width: 2),
                        boxShadow: [AppColors.cardShadow],
                      ),
                      child: Text(
                        poemContent,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 20,
                          height: 2.2,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.9)
                              : AppColors.textDark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                  // الوسوم
                  if (tags.isNotEmpty)
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: tags
                              .map((tag) => Chip(
                                    label: Text('#$tag'),
                                    backgroundColor: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    labelStyle: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 14,
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),

                  // أزرار التفاعل
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        boxShadow: [AppColors.cardShadow],
                      ),
                      child: Consumer<InteractionsProvider>(
                        builder: (context, interactionsProvider, _) {
                          final isLiked = interactionsProvider.isLiked(poemId);
                          final isSaved = interactionsProvider.isSaved(poemId);
                          final likesCount =
                              interactionsProvider.getLikeCount(poemId);
                          final commentsCount =
                              interactionsProvider.getCommentCount(poemId);
                          final sharesCount =
                              interactionsProvider.getShareCount(poemId);

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildActionButton(
                                icon: isLiked
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                label: _formatNumber(likesCount > 0
                                    ? likesCount
                                    : this.likesCount),
                                color: Colors.red,
                                onTap: _toggleLike,
                                isLoading: _isLikeLoading,
                              ),
                              _buildActionButton(
                                icon: Icons.comment_outlined,
                                label: _formatNumber(commentsCount > 0
                                    ? commentsCount
                                    : this.commentsCount),
                                color: Colors.blue,
                                onTap: () {},
                              ),
                              _buildActionButton(
                                icon: Icons.share_outlined,
                                label: _formatNumber(sharesCount > 0
                                    ? sharesCount
                                    : this.sharesCount),
                                color: Colors.green,
                                onTap: _sharePoem,
                              ),
                              _buildActionButton(
                                icon: isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                label: isSaved ? 'محفوظة' : 'حفظ',
                                color: AppColors.primary,
                                onTap: _toggleSave,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // قسم التعليقات
                  FadeInUp(
                    delay: const Duration(milliseconds: 500),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      color: Theme.of(context).colorScheme.surface,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.comment, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text(
                                'التعليقات (${comments.length})',
                                style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge
                                                  ?.color ??
                                              AppColors.textDark,
                                        ) ??
                                    TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.95)
                                          : AppColors.textDark,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_isLoadingComments)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator.adaptive(),
                            )
                          else if (comments.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.comment_outlined,
                                        size: 48,
                                        color: Theme.of(context)
                                            .iconTheme
                                            .color
                                            ?.withValues(alpha: 0.5)),
                                    const SizedBox(height: 12),
                                    Text(
                                      'لا توجد تعليقات بعد',
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.grey[400]
                                            : Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'كن أول من يعلق على هذه القصيدة',
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.grey[500]
                                            : Colors.grey[500],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Consumer<InteractionsProvider>(
                              builder: (context, interactionsProvider, _) {
                                final commentsData =
                                    interactionsProvider.getComments(poemId);
                                final isLoadingMore = interactionsProvider
                                    .isLoadingMoreComments(poemId);
                                final hasMore = interactionsProvider
                                    .hasMoreComments(poemId);

                                return Column(
                                  children: [
                                    ...commentsData.map((comment) =>
                                        _buildCommentItem(comment)),
                                    if (hasMore) ...[
                                      const SizedBox(height: 16),
                                      if (isLoadingMore)
                                        const Padding(
                                          padding: EdgeInsets.all(16),
                                          child: CircularProgressIndicator
                                              .adaptive(),
                                        )
                                      else
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 16),
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              interactionsProvider
                                                  .loadMoreComments(poemId);
                                            },
                                            icon: const Icon(Icons.expand_more),
                                            label: const Text(
                                                'تحميل المزيد من التعليقات'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 24,
                                                vertical: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ],
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
        bottomSheet: Builder(builder: (context) {
          final authProvider = context.read<AuthProvider>();
          final userAvatar = authProvider.currentUser?.getValidAvatarUrl() ??
              'https://i.pravatar.cc/150?img=10';
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .secondary
                        .withValues(alpha: 0.3),
                    backgroundImage: NetworkImage(userAvatar),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.95)
                            : AppColors.textDark,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتب تعليقك...',
                        hintStyle: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[500],
                        ),
                        filled: true,
                        fillColor: isDark
                            ? Colors.black.withValues(alpha: 0.2)
                            : Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.2)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              BorderSide(color: AppColors.primary, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      shape: BoxShape.circle,
                      boxShadow: [AppColors.goldShadow],
                    ),
                    child: IconButton(
                      onPressed: _addComment,
                      icon: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildChip(String label, Color color, IconData icon) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.1),
      labelStyle: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            if (isLoading)
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              )
            else
              Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey[300],
                backgroundImage: NetworkImage(comment.getValidAvatarUrl()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          comment.userName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Text(
                          timeago.format(comment.createdAt, locale: 'ar'),
                          style: TextStyle(
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.content,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: isDark ? Colors.grey[300] : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        InkWell(
                          onTap: () {},
                          child: Row(
                            children: [
                              Icon(Icons.favorite_border,
                                  size: 16,
                                  color: isDark
                                      ? Colors.grey[500]
                                      : Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(
                                _formatNumber(comment.likesCount),
                                style: TextStyle(
                                    color: isDark
                                        ? Colors.grey[500]
                                        : Colors.grey[600],
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: () {},
                          child: Text(
                            'رد',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}م';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}ك';
    }
    return number.toString();
  }
}
