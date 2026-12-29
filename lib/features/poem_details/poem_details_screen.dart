
import 'package:qased/core/widgets/user_avatar.dart';
import '../../core/navigation/profile_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:provider/provider.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/models/poem_model.dart';
import '../../core/models/poem_source.dart';
import '../../core/services/media_playback_manager.dart';
import '../../core/models/comment_model.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/interactions_provider.dart';
import '../../core/widgets/offline_indicator.dart';
import '../../core/services/poem_management_service.dart';
import '../../core/services/share_service.dart';
import '../../core/widgets/audio_player_widget.dart';
import '../../core/widgets/post_media_gallery.dart';
import '../../core/widgets/video_player_widget.dart';
import 'package:qased/core/services/app_logger.dart';
import '../../core/models/poetry_match_model.dart';
import '../../core/services/poetry_match_service.dart';
import '../poetry_matching/poetry_match_composer_screen.dart';
import '../poetry_matching/widgets/original_poem_reference_card.dart';
import '../poetry_matching/widgets/poetry_replies_section.dart';

class PoemDetailsScreen extends StatefulWidget {
  final PoemSource poem;

  const PoemDetailsScreen({super.key, required this.poem});

  @override
  State<PoemDetailsScreen> createState() => _PoemDetailsScreenState();
}

class _PoemDetailsScreenState extends State<PoemDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  late ScrollController _scrollController;
  bool isLiked = false;
  bool isSaved = false;
  bool _isLikeLoading = false;
  bool _isLoadingComments = true;
  bool _isFollowingPoet = false;
  bool _followBusy = false;

  /// رباط هذه القصيدة كمجاراة لأصل آخر (إن وُجد) — يُحمَّل من SQLite محليًا.
  PoeticReply? _linkedReply;
  PoemModel? _linkedOriginal;
  bool _linkLoaded = false;

  /// يُمرَّر كمفتاح للقسم لإعادة تحميل المجاريات بعد العودة من الإنشاء.
  int _matchReloadToken = 0;

  late List<CommentModel> comments;

  /// نسخة النموذج الكاملة لإدارة المالك (تعديل/حذف/مشاركة الوسائط)
  late final PoemModel _poemModel = widget.poem.toPoemModel();
  bool get _isOwnerPost =>
      PoemManagementService.isOwner(context, _poemModel);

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
  String? get videoThumbnail => widget.poem.videoThumbnail;
  double? get videoAspectRatio => widget.poem.videoAspectRatio;
  String? get audioUrl => widget.poem.audioUrl;
  List<String> get images => widget.poem.images;

  @override
  void initState() {
    super.initState();
    // أي صوت فيديو تلقائي خلفنا يتوقف فور دخول صفحة التفاصيل
    MediaPlaybackManager.instance.pauseAll();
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
      _loadPoetFollowState();
      _loadLinkedReply();
    });
  }

  /// حالة متابعة صاحب القصيدة من قاعدة البيانات — لا افتراضاً.
  Future<void> _loadPoetFollowState() async {
    final currentUserId = context.read<AuthProvider>().currentUser?.id;
    if (currentUserId == null || currentUserId == _poemModel.poetId) return;
    try {
      final social = ServiceLocator.instance.socialRepository
        ..currentUserId = currentUserId;
      final following = await social.isFollowing(_poemModel.poetId);
      if (!mounted) return;
      setState(() => _isFollowingPoet = following);
    } catch (e) {
      AppLogger.info('⚠️ Follow state load failed: $e');
    }
  }

  Future<void> _toggleFollowPoet() async {
    if (_followBusy) return;
    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.currentUser?.id;
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
      );
      return;
    }
    setState(() => _followBusy = true);
    try {
      final social = ServiceLocator.instance.socialRepository
        ..currentUserId = currentUserId;
      if (_isFollowingPoet) {
        await social.unfollow(_poemModel.poetId);
      } else {
        await social.follow(_poemModel.poetId);
      }
      final following = await social.isFollowing(_poemModel.poetId);
      if (!mounted) return;
      setState(() {
        _isFollowingPoet = following;
        _followBusy = false;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      if (!mounted) return;
      setState(() => _followBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحديث المتابعة: $e')),
      );
    }
  }

  /// قراءة رباط المجاراة لهذه القصيدة (إن وُجد) + القصيدة الأساس نفسها.
  Future<void> _loadLinkedReply() async {
    try {
      final reply = await PoetryMatchService.instance.replyFor(poemId);
      PoemModel? original;
      if (reply != null) {
        original =
            await ServiceLocator.instance.poemsRepository.getPoem(reply.originalPoemId);
      }
      if (!mounted) return;
      setState(() {
        _linkedReply = reply;
        _linkedOriginal = original;
        _linkLoaded = true;
      });
    } catch (e) {
      AppLogger.info('⚠️ Linked reply load failed: $e');
      if (mounted) setState(() => _linkLoaded = true);
    }
  }

  /// فتح شاشة الإنشاء مربوطة بهذه القصيدة كقصيدة أساس.
  Future<void> _openMatchComposer() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول أولًا للمجاراة')),
      );
      return;
    }
    final published = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PoetryMatchComposerScreen(originalPoem: widget.poem),
      ),
    );
    if (published == true && mounted) {
      setState(() => _matchReloadToken++);
    }
  }

  /// فتح القصيدة الأساس (لمستخدمي بطاقة المرجع).
  void _openLinkedOriginal() {
    final original = _linkedOriginal;
    if (original == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PoemDetailsScreen(poem: PoemModelSource(original)),
      ),
    );
  }

  Future<void> _loadCounts() async {
    final interactionsProvider = context.read<InteractionsProvider>();
    // استدعاء واحد يكفي: الأربعة كانت تقرأ نفس الصف من القاعدة أربع مرات.
    await interactionsProvider.loadLikeCount(poemId);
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
    _commentFocus.dispose();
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

  Future<void> _sharePoem() async {
    final interactionsProvider = context.read<InteractionsProvider>();
    final authProvider = context.read<AuthProvider>();

    // مشاركة نظام حقيقية (نص + وسائط عند توفرها) — لا ادعاء «رابط»
    // وهمي كما كان. العدّاد يزيد عند النجاح الفعلي فقط.
    final outcome = await ShareService().sharePoemWithMedia(_poemModel);
    if (!mounted) return;

    if (outcome == ShareOutcome.sharedWithFiles ||
        outcome == ShareOutcome.sharedTextOnly) {
      await interactionsProvider.sharePoem(
          poemId, authProvider.currentUser?.id ?? 'anonymous');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت مشاركة القصيدة'),
          duration: Duration(seconds: 2),
        ),
      );
    } else if (outcome == ShareOutcome.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّرت المشاركة — حاول مجدداً')),
      );
    }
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

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // AppBar مع تأثير الشفافية
            SliverAppBar(
              expandedHeight: 218,
              pinned: true,
              backgroundColor: context.brandTextColor,
              actions: [
                if (_isOwnerPost)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: context.brandOnGradientColor,
                    ),
                    tooltip: 'إدارة القصيدة',
                    onSelected: (value) async {
                      if (value == 'edit') {
                        final updated =
                            await PoemManagementService.openEdit(
                                context, _poemModel);
                        if (updated != null && context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PoemDetailsScreen(
                                poem: PoemModelSource(updated),
                              ),
                            ),
                          );
                        }
                      } else if (value == 'delete') {
                        final deleted =
                            await PoemManagementService.confirmAndDelete(
                                context, _poemModel);
                        if (deleted) {
                          // احترم استقلالية الجوابية: احذف الرباط فقط لا القصيدة الأصلية
                          await PoetryMatchService.instance
                              .unlinkReply(_poemModel.id);
                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 10),
                            Text('تعديل القصيدة'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'حذف القصيدة',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // خلفية متدرجة مع دوائر زخرفية خفيفة — عمق بصري بلا ضوضاء
                    Container(
                      decoration: BoxDecoration(
                        gradient: context.brandGradient,
                      ),
                    ),
                    PositionedDirectional(
                      top: -46,
                      end: -38,
                      child: Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.brandOnGradientColor
                              .withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: -58,
                      start: -46,
                      child: Container(
                        width: 172,
                        height: 172,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.brandOnGradientColor
                              .withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 42),
                        FadeInDown(
                          child: GestureDetector(
                            onTap: () =>
                                openProfile(context, _poemModel.poetId),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: context.brandOnGradientColor
                                      .withValues(alpha: 0.65),
                                  width: 2.5,
                                ),
                              ),
                              child: UserAvatar(
                                radius: 40,
                                imageRef:
                                    authorAvatar.isEmpty ? null : authorAvatar,
                                name: authorName,
                                userId: _poemModel.poetId,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        FadeInDown(
                          delay: const Duration(milliseconds: 120),
                          child: GestureDetector(
                            onTap: () =>
                                openProfile(context, _poemModel.poetId),
                            child: Text(
                              authorName,
                              style: TextStyle(
                                color: context.brandOnGradientColor,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        // سطر واحد: الزمن • المشاهدات — طالما موجودة
                        FadeInDown(
                          delay: const Duration(milliseconds: 220),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                timeago.format(createdAt, locale: 'ar'),
                                style: TextStyle(
                                  color: context.brandOnGradientColor
                                      .withValues(alpha: 0.85),
                                  fontSize: 12,
                                ),
                              ),
                              if (viewsCount > 0) ...[
                                Text(
                                  '  •  ',
                                  style: TextStyle(
                                    color: context.brandOnGradientColor
                                        .withValues(alpha: 0.5),
                                    fontSize: 12,
                                  ),
                                ),
                                Icon(
                                  Icons.remove_red_eye_outlined,
                                  size: 13,
                                  color: context.brandOnGradientColor
                                      .withValues(alpha: 0.85),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  _formatNumber(viewsCount),
                                  style: TextStyle(
                                    color: context.brandOnGradientColor
                                        .withValues(alpha: 0.9),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (!_isOwnerPost)
                          FadeInDown(
                            delay: const Duration(milliseconds: 300),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: TextButton.icon(
                                onPressed:
                                    _followBusy ? null : _toggleFollowPoet,
                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      context.brandOnGradientColor,
                                  backgroundColor: context.brandOnGradientColor
                                      .withValues(alpha: 0.2),
                                  side: BorderSide(
                                    color: context.brandOnGradientColor
                                        .withValues(alpha: 0.35),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                icon: Icon(
                                  _isFollowingPoet
                                      ? Icons.person_remove_outlined
                                      : Icons.person_add_outlined,
                                  size: 17,
                                ),
                                label: Text(
                                  _followBusy
                                      ? '...'
                                      : (_isFollowingPoet
                                          ? 'إلغاء المتابعة'
                                          : 'متابعة الشاعر'),
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // OfflineIndicator
            SliverToBoxAdapter(
              child: OfflineIndicator(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              ),
            ),

            // بطاقة «هذه مجاراة لـ» — تظهر فقط إن كان هذه القصيدة جوابية
            if (_linkLoaded && _linkedReply != null)
              SliverToBoxAdapter(
                child: _linkedOriginal != null
                    ? InkWell(
                        onTap: _openLinkedOriginal,
                        child: OriginalPoemReferenceCard(
                          originalPoem: PoemModelSource(_linkedOriginal!),
                          titleOverride: 'هذه مجاراة لـ',
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: Row(
                          children: [
                            Icon(Icons.link_off,
                                size: 16,
                                color: context.semanticColors.textSecondary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'القصيدة الأساس غير متاحة على هذا الجهاز',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.semanticColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: context.cardSurfaceColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: context.semanticColors.borderSubtle),
                        boxShadow: [context.cardShadow],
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
                                      color: context.brandTextColor,
                                      height: 1.8,
                                    ) ??
                                TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: context.brandTextColor,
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
                                context.brandTextColor,
                                Icons.category_outlined,
                              ),
                              if (_linkLoaded && _linkedReply != null)
                                _buildChip(
                                  'مجاراة شعرية',
                                  context.brandTextColor,
                                  Icons.auto_awesome,
                                ),
                              if (hasAudio)
                                _buildChip(
                                  'تسجيل صوتي',
                                  Theme.of(context).colorScheme.tertiary,
                                  Icons.mic,
                                ),
                              if (hasMusic)
                                _buildChip(
                                  'موسيقى',
                                  Theme.of(context).colorScheme.tertiary,
                                  Icons.music_note,
                                ),
                              if (hasVideo)
                                _buildChip(
                                  'فيديو',
                                  context.infoColor,
                                  Icons.videocam,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // مشغل الصوت (إذا كان متوفراً) — مشغّل حقيقي؛ السابق كان وهمياً (أيقونة + شريط تقدّم ثابت)
                  if (hasAudio && audioUrl != null)
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        child: AudioPlayerWidget(
                          audioUrl: audioUrl!,
                          title: 'استمع للقصيدة بصوت الشاعر',
                        ),
                      ),
                    ),

                  // مشغل الفيديو (إذا كان متوفراً) — محلي دون اتصال أو سحابي
                  if (hasVideo && videoUrl != null && videoUrl!.isNotEmpty)
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [context.cardShadow],
                        ),
                        child: VideoPlayerWidget(
                          videoUrl: videoUrl!,
                          lazy: false,
                          videoThumbnail: videoThumbnail,
                          downloadPoemId: widget.poem.id,
                          downloadLabel: widget.poem.title,
                          aspectRatio: videoAspectRatio,
                        ),
                      ),
                    ),

                  // معرض الصور — يعمل من ملفات محلية دون إنترنت عبر PostMediaGallery
                  if (images.isNotEmpty)
                    FadeInUp(
                      delay: const Duration(milliseconds: 175),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(Icons.photo_library_outlined,
                                      size: 18, color: context.brandTextColor),
                                  const SizedBox(width: 6),
                                  Text(
                                    'معرض الصور (${images.length})',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: context.brandTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PostMediaGallery(images: images),
                          ],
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
                        color: context.semanticColors.poetrySurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: context.brandTextColor.withValues(alpha: 0.25),
                            width: 2),
                        boxShadow: [context.cardShadow],
                      ),
                      child: Text(
                        poemContent,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 20,
                          height: 2.2,
                          color: context.poetryTextColor,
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
                                    backgroundColor: context.brandContainerColor,
                                    labelStyle: TextStyle(
                                      color: context.onBrandContainerColor,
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
                      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.cardSurfaceColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: context.semanticColors.borderSubtle),
                        boxShadow: [context.cardShadow],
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
                                color: context.likeColor,
                                onTap: _toggleLike,
                                isLoading: _isLikeLoading,
                              ),
                              _buildActionButton(
                                icon: Icons.comment_outlined,
                                label: _formatNumber(commentsCount > 0
                                    ? commentsCount
                                    : this.commentsCount),
                                color: context.commentColor,
                                // يركّز حقل التعليق في الشريط السفلي بدل سكوت شكلي
                                onTap: () => _commentFocus.requestFocus(),
                              ),
                              _buildActionButton(
                                icon: Icons.share_outlined,
                                label: _formatNumber(sharesCount > 0
                                    ? sharesCount
                                    : this.sharesCount),
                                color: context.shareColor,
                                onTap: _sharePoem,
                              ),
                              _buildActionButton(
                                icon: isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                label: isSaved ? 'محفوظة' : 'حفظ',
                                color: context.brandTextColor,
                                onTap: _toggleSave,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  // زر «جارِ هذه القصيدة» — مرتبط بالسياق؛
                  // العمق = 1 في هذا الإصدار (لا مجاراة-لمجاراة)
                  if (!(_linkLoaded && _linkedReply != null))
                  FadeInUp(
                    delay: const Duration(milliseconds: 425),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: context.brandTextColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: TextButton.icon(
                          onPressed: _openMatchComposer,
                          style: TextButton.styleFrom(
                            foregroundColor: context.brandTextColor,
                            minimumSize: const Size.fromHeight(48),
                            textStyle: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 20),
                          label: const Text('جارِ هذه القصيدة'),
                        ),
                      ),
                    ),
                  ),

                  // قسم «مجاريات هذه القصيدة» — الأحدث أولًا؛
                  // مخفي إن كانت هذه القصيدة نفسها جوابية (العمق = 1)
                  if (!(_linkLoaded && _linkedReply != null))
                  PoetryRepliesSection(
                    key: ValueKey('replies_$_matchReloadToken'),
                    originalPoemId: poemId,
                    onCompose: _openMatchComposer,
                  ),

                  const SizedBox(height: 8),

                  // قسم التعليقات
                  FadeInUp(
                    delay: const Duration(milliseconds: 500),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      color: context.cardSurfaceColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.comment, color: context.brandTextColor),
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
                                              context.primaryText,
                                        ) ??
                                    TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: context.primaryText,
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
                                        color: context.secondaryText,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'كن أول من يعلق على هذه القصيدة',
                                      style: TextStyle(
                                        color: context.semanticColors.textTertiary,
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
                                              backgroundColor: context.brandTextColor,
                                              foregroundColor: context.brandOnFilledColor,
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
          final userAvatar = authProvider.currentUser?.getValidAvatarUrl() ?? '';

          return Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: context.cardSurfaceColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
              border: Border(
                top: BorderSide(color: context.semanticColors.borderSubtle),
              ),
              boxShadow: [
                BoxShadow(
                  color: context.semanticColors.shadowColor,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  UserAvatar(
                    radius: 20,
                    imageRef: userAvatar.isEmpty ? null : userAvatar,
                    name: authProvider.currentUser?.name ?? '',
                    userId: authProvider.currentUser?.id,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      focusNode: _commentFocus,
                      style: TextStyle(
                        color: context.primaryText,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتب تعليقك...',
                        hintStyle: TextStyle(
                          color: context.secondaryText,
                        ),
                        filled: true,
                        fillColor: context.semanticColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                              color: context.brandTextColor.withValues(alpha: 0.2)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                              color: context.brandTextColor.withValues(alpha: 0.2)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              BorderSide(color: context.brandTextColor, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      gradient: context.brandGradient,
                      shape: BoxShape.circle,
                      boxShadow: [context.cardShadow],
                    ),
                    child: IconButton(
                      onPressed: _addComment,
                      icon: Icon(Icons.send, color: context.brandOnGradientColor),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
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
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    )
                  : Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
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

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(10, 10, 12, 12),
          decoration: BoxDecoration(
            color: context.semanticColors.inputFill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.semanticColors.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => openProfile(context, comment.userId),
                child: UserAvatar(
                  radius: 20,
                  imageRef: comment.getValidAvatarUrl(),
                  name: comment.userName,
                  userId: comment.userId,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => openProfile(context, comment.userId),
                          child: Text(
                            comment.userName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: context.primaryText,
                            ),
                          ),
                        ),
                        Text(
                          timeago.format(comment.createdAt, locale: 'ar'),
                          style: TextStyle(
                            color: context.secondaryText,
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
                        color: context.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // العدد للعرض فقط — لا زر إعجاب وهمي بلا تنفيذ
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: context.semanticColors.cardSurface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: context.semanticColors.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.favorite_border,
                                  size: 13,
                                  color: context.secondaryText),
                              const SizedBox(width: 4),
                              Text(
                                _formatNumber(comment.likesCount),
                                style: TextStyle(
                                    color: context.secondaryText,
                                    fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: () => _commentFocus.requestFocus(),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child: Text(
                              'رد',
                              style: TextStyle(
                                color: context.brandTextColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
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
