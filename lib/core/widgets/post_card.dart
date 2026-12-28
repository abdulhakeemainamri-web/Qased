import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../models/poem_model.dart';
import '../models/poem_source.dart';
import '../providers/auth_provider.dart';
import '../providers/interactions_provider.dart';
import '../theme/app_semantic_colors.dart';
import '../services/poem_management_service.dart';
import '../services/share_service.dart';
import '../../features/poem_details/poem_details_screen.dart';
import 'app_card.dart';
import 'audio_player_widget.dart';
import 'post_media_gallery.dart';
import 'video_player_widget.dart';
import 'user_avatar.dart';

/// بطاقة منشور موحّدة (إعادة تصميم البطاقات v2).
///
/// تحل محل ثلاث بطاقات منفصلة سابقة (`EnhancedPoemCard` في المغذية،
/// `PoemCard` في البحث/الملف، و`PoemCardWidget` الميتة في core) بتصميم
/// واحد يتكيف مع المحتوى:
/// - الرأس: صورة + اسم (+شارة توثيق عند توفرها فعلياً) + زمن/نوع، وقائمة
///   خيارات لا تُظهر إلا ما يملك المستخدم صلاحيته فعلاً.
/// - النص: عنوان مميز ثم معاينة شعرية (Amiri) قصوى 4 أسطر مع «عرض المزيد»
///   توريدي (لا قصّ رغم كتابة + ellipsis مزدوج كما كان سابقاً).
/// - الوسائط بالترتيب: صور (معرض) ← فيديو ← صوت، كلٌّ عند وجوده فقط.
/// - التفاعلات: إعجاب/تعليق/مشاركة بعرض متساوٍ وهدف لمس 44px، مشاهدات
///   تُخفى عند الصفر (لا أرقام وهمية)، وحفظ مميز عند التفعيل.
///
/// السلوك التفاعلي (مزود التفاعلات) والتوجيه لصفحة التفاصيل كما كان،
/// لكن بلا تحميل عدّادات مكرر (6 طلبات/بطاقة سابقاً ← طلبان كحد أقصى)،
/// وبلا ظلال مزدوجة/تدرج بطاقة ثقيلين كانا يُبطئان التمرير.
class PostCard extends StatefulWidget {
  final PoemModel poem;

  /// النقر على البطاقة. الافتراضي: فتح صفحة تفاصيل القصيدة.
  final VoidCallback? onTap;

  /// طلب تشغيل تلقائي (تفعّله التغذية للبطاقة الأولى فقط) — يُتجاهل
  /// فعليًا ما لم تسمح سياسة الوسائط (إعداد «التشغيل التلقائي»).
  final bool autoplayVideo;

  /// زر التعليقات. الافتراضي: فتح صفحة التفاصيل (حيث التعليقات).
  final VoidCallback? onComment;

  /// النقر على صورة/اسم الشاعر (اختياري).
  final VoidCallback? onAuthorTap;

  /// تظهر فقط عند تمريرها — لا خيار إبلاغ وهمي بلا تنفيذ خلفي.
  final VoidCallback? onReport;

  /// التعديل/الحذف: يظهران فقط لصاحب المنشور وعند تمرير المعالجات.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// شارة التوثيق — لا تُعرض افتراضياً لأن النموذج لا يملك هذا الحقل بعد.
  final bool authorVerified;

  const PostCard({
    super.key,
    required this.poem,
    this.onTap,
    this.autoplayVideo = false,
    this.onComment,
    this.onAuthorTap,
    this.onReport,
    this.onEdit,
    this.onDelete,
    this.authorVerified = false,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _isExpanded = false;
  static bool _localeReady = false;

  @override
  void initState() {
    super.initState();
    if (!_localeReady) {
      timeago.setLocaleMessages('ar', timeago.ArMessages());
      _localeReady = true;
    }
    _loadInteractionData();
  }

  @override
  void didUpdateWidget(PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // القوائم تُعيد تدوير State حسب الموضع؛ بلا هذا كانت البطاقة
    // المعاد تدويرها تعرض حالات إعجاب بطاقة أخرى.
    if (oldWidget.poem.id != widget.poem.id) {
      setState(() => _isExpanded = false);
      _loadInteractionData();
    }
  }

  void _loadInteractionData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final interactions = context.read<InteractionsProvider>();
      final userId = context.read<AuthProvider>().currentUser?.id;
      final poemId = widget.poem.id;
      if (userId != null) {
        // loadLikeStatus يملأ أيضاً كل العدّادات من الصف المحلي.
        interactions.loadLikeStatus(poemId, userId);
        interactions.loadSaveStatus(poemId, userId);
        interactions.recordView(poemId, userId);
      } else {
        interactions.loadLikeCount(poemId);
      }
    });
  }

  bool get _needsExpand {
    final content = widget.poem.content;
    if (content.length > 240) return true;
    final lines =
        content.split('\n').where((l) => l.trim().isNotEmpty).length;
    return lines > 4;
  }

  @override
  Widget build(BuildContext context) {
    final poem = widget.poem;
    final semantic = context.semanticColors;

    final sections = <Widget>[_buildHeader(context)];

    if (poem.title.trim().isNotEmpty) {
      sections.add(const SizedBox(height: 12));
      sections.add(_buildTitle(context));
    }

    sections.add(const SizedBox(height: 8));
    sections.add(_buildBody(context));
    if (_needsExpand) {
      sections.add(_buildExpandButton(context));
    }

    final media = <Widget>[
      if (poem.hasImages) PostMediaGallery(images: poem.images),
      if (poem.hasVideo)
        VideoPlayerWidget(
          videoUrl: poem.videoUrl!,
          videoThumbnail: poem.videoThumbnail,
          autoplay: widget.autoplayVideo,
          downloadPoemId: poem.id,
          downloadLabel: poem.title,
          aspectRatio: poem.videoAspectRatio,
        ),
      if (poem.hasAudio)
        AudioPlayerWidget(audioUrl: poem.audioUrl!, title: 'تلاوة صوتية'),
    ];
    for (var i = 0; i < media.length; i++) {
      sections.add(SizedBox(height: i == 0 ? 12 : 8));
      sections.add(media[i]);
    }

    if (poem.tags.isNotEmpty) {
      sections.add(const SizedBox(height: 12));
      sections.add(_buildTags(context));
    }

    sections.add(const SizedBox(height: 12));
    sections.add(Divider(height: 1, thickness: 1, color: semantic.borderSubtle));
    sections.add(_buildActions(context));

    return AppCard(
      onTap: _openDetails,
      isClickable: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: sections,
      ),
    );
  }

  // ── الرأس ──────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    final poem = widget.poem;
    final semantic = context.semanticColors;
    final theme = Theme.of(context);
    // select بدل watch: البطاقة تُعاد بناؤها فقط عند تغيّر المعرّف
    // فعليًا، لا على كل إشعار من مزوّد المصادقة.
    final currentUserId =
        context.select<AuthProvider, String?>((a) => a.currentUser?.id);
    final isOwnPost = currentUserId != null && currentUserId == poem.poetId;

    final avatar = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: semantic.borderSubtle),
      ),
      child: ClipOval(
        child: UserAvatar(
          radius: 22,
          imageRef: poem.poetImage,
          name: poem.poetName,
          userId: poem.poetId,
        ),
      ),
    );

    final nameAndMeta = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                poem.poetName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: semantic.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (widget.authorVerified) ...[
              const SizedBox(width: 4),
              Icon(Icons.verified, size: 16, color: semantic.brandText),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${timeago.format(poem.createdAt, locale: 'ar')} • ${poem.poemType.arabicName}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: semantic.textSecondary,
          ),
        ),
        // حالة المزامنة الفعلية — لا يُدّعى "نُشر سحابيًا" والصف معلّق محليًا
        if (isOwnPost &&
            poem.syncStatus != null &&
            poem.syncStatus != 'synced')
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_upload_outlined,
                    size: 13, color: semantic.iconSecondary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    _syncStatusLabel(poem.syncStatus!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.iconSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return Row(
      children: [
        if (widget.onAuthorTap != null)
          InkWell(
            onTap: widget.onAuthorTap,
            customBorder: const CircleBorder(),
            child: avatar,
          )
        else
          avatar,
        const SizedBox(width: 12),
        Expanded(
          child: widget.onAuthorTap != null
              ? InkWell(
                  onTap: widget.onAuthorTap,
                  borderRadius: BorderRadius.circular(10),
                  child: nameAndMeta,
                )
              : nameAndMeta,
        ),
        _buildMenu(context, isOwnPost: isOwnPost),
      ],
    );
  }

  /// تسمية حالة المزامنة الظاهرة لصاحب المنشور فقط.
  String _syncStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'بانتظار المزامنة';
      case 'uploading':
        return 'جارٍ الرفع…';
      case 'failed':
        return 'فشلت المزامنة — ستُعاد تلقائيًا';
      case 'conflict':
        return 'تعارض — يتطلب مراجعة';
      case 'local_only':
        return 'محفوظ محليًا على جهازك';
      default:
        return 'بانتظار المزامنة';
    }
  }

  Widget _buildMenu(BuildContext context, {required bool isOwnPost}) {
    final semantic = context.semanticColors;
    final poem = widget.poem;

    PopupMenuItem<String> item(
      String value,
      IconData icon,
      String label, {
      Color? color,
    }) {
      return PopupMenuItem<String>(
        value: value,
        child: Row(
          children: [
            Icon(icon, size: 20, color: color ?? semantic.iconSecondary),
            const SizedBox(width: 10),
            Text(label),
          ],
        ),
      );
    }

    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: semantic.iconSecondary),
      tooltip: 'خيارات المنشور',
      onSelected: (value) {
        switch (value) {
          case 'save':
            _handleSave();
          case 'copy':
            _copyPoemText();
          case 'edit':
            if (widget.onEdit != null) {
              widget.onEdit!();
            } else {
              PoemManagementService.openEdit(context, poem);
            }
          case 'delete':
            if (widget.onDelete != null) {
              widget.onDelete!();
            } else {
              PoemManagementService.confirmAndDelete(context, poem);
            }
          case 'report':
            widget.onReport?.call();
        }
      },
      // تُقرأ الحالة وقت فتح القائمة لا وقت بناء البطاقة — فلا تتقادم.
      itemBuilder: (context) {
        final isSaved = context.read<InteractionsProvider>().isSaved(poem.id);
        return [
        item(
          'save',
          isSaved ? Icons.bookmark : Icons.bookmark_border,
          isSaved ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
        ),
        item('copy', Icons.content_copy_outlined, 'نسخ القصيدة'),
        // التعديل/الحذف للمالك فقط — الافتراضي تنفيذ حقيقي عبر
        // PoemManagementService ما لم يمرّر المستدعي معالجاته الخاصة.
        if (isOwnPost) item('edit', Icons.edit_outlined, 'تعديل المنشور'),
        if (isOwnPost)
          item('delete', Icons.delete_outline, 'حذف المنشور',
              color: context.errorColor),
        if (widget.onReport != null)
          item('report', Icons.flag_outlined, 'الإبلاغ عن المنشور',
              color: context.errorColor),
        ];
      },
    );
  }

  // ── النص ───────────────────────────────────────────────────────────

  Widget _buildTitle(BuildContext context) {
    final semantic = context.semanticColors;
    return Text(
      widget.poem.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: 'Amiri',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.5,
        color: semantic.poetryText,
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final semantic = context.semanticColors;
    final collapsed = _needsExpand && !_isExpanded;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      // النمو رأسي بحت (العرض ثابت) — مرساة محايدة لا تنحاز للغة.
      alignment: Alignment.topCenter,
      child: Text(
        widget.poem.content,
        maxLines: collapsed ? 4 : null,
        overflow: collapsed ? TextOverflow.ellipsis : TextOverflow.visible,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 17,
          height: 1.9,
          color: semantic.poetryText,
        ),
      ),
    );
  }

  Widget _buildExpandButton(BuildContext context) {
    final semantic = context.semanticColors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: true,
        label: _isExpanded ? 'طي القصيدة' : 'عرض القصيدة كاملة',
        child: TextButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            setState(() => _isExpanded = !_isExpanded);
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            minimumSize: const Size(0, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isExpanded ? 'عرض أقل' : 'عرض المزيد',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: semantic.brandText,
                ),
              ),
              const SizedBox(width: 2),
              // مؤشر اتجاه يدور 180° — يتوقع المستخدم ما سيحدث قبل الضغط
              AnimatedRotation(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                turns: _isExpanded ? 0.5 : 0.0,
                child: Icon(Icons.expand_more_rounded,
                    size: 18, color: semantic.brandText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── الوسوم ─────────────────────────────────────────────────────────

  Widget _buildTags(BuildContext context) {
    final semantic = context.semanticColors;
    final theme = Theme.of(context);
    String clean(String tag) => tag.startsWith('#') ? tag.substring(1) : tag;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: widget.poem.tags.take(3).map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: semantic.surfaceSubtle,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: semantic.borderSubtle),
          ),
          child: Text(
            '#${clean(tag)}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: semantic.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── التفاعلات ──────────────────────────────────────────────────────

  Widget _buildActions(BuildContext context) {
    final semantic = context.semanticColors;
    final poem = widget.poem;

    return Selector<InteractionsProvider,
            (bool, int, int, int, int, bool)>(
      // إعادة البناء فقط عند تغيّر أرقام هذه القصيدة تحديدًا —
      // لا على كل تفاعل في أي قصيدة أخرى.
      selector: (context, i) => (
        i.isLiked(poem.id),
        i.getLikeCount(poem.id),
        i.getCommentCount(poem.id),
        i.getShareCount(poem.id),
        i.getViewCount(poem.id),
        i.isSaved(poem.id),
      ),
      builder: (context, snapshot, _) {
        final userId = context.read<AuthProvider>().currentUser?.id;
        final (isLiked, likeCount, commentCount, shareCount, viewCountProvider, isSaved) =
            snapshot;

        int shown(int providerCount, int fallback) =>
            providerCount > 0 ? providerCount : fallback;

        final viewsCount = shown(viewCountProvider, poem.viewsCount);

        return Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: isLiked ? Icons.favorite : Icons.favorite_border,
                label: _formatCount(shown(likeCount, poem.likesCount)),
                activeColor: semantic.like,
                isActive: isLiked,
                semanticsLabel: isLiked ? 'إلغاء الإعجاب' : 'إعجاب',
                onTap: () => _handleLike(userId),
              ),
            ),
            Expanded(
              child: _ActionButton(
                icon: Icons.chat_bubble_outline,
                label: _formatCount(shown(commentCount, poem.commentsCount)),
                semanticsLabel: 'التعليقات',
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (widget.onComment != null) {
                    widget.onComment!();
                  } else {
                    _openDetails();
                  }
                },
              ),
            ),
            Expanded(
              child: _ActionButton(
                icon: Icons.share_outlined,
                label: _formatCount(shown(shareCount, poem.sharesCount)),
                semanticsLabel: 'مشاركة',
                onTap: () => _handleShare(userId),
              ),
            ),
            if (viewsCount > 0) ...[
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.visibility_outlined,
                      size: 17, color: semantic.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    _formatCount(viewsCount),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: semantic.textTertiary,
                        ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
            Semantics(
              button: true,
              label: isSaved ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => _handleSave(userId),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSaved
                          ? semantic.brandContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      size: 21,
                      color: isSaved
                          ? semantic.brandText
                          : semantic.iconSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── الأفعال ─────────────────────────────────────────────────────────

  void _openDetails() {
    HapticFeedback.lightImpact();
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PoemDetailsScreen(
          poem: PoemModelSource(widget.poem),
        ),
      ),
    );
  }

  Future<void> _handleLike(String? userId) async {
    HapticFeedback.lightImpact();
    if (userId == null) {
      _showSnack('يجب تسجيل الدخول أولاً');
      return;
    }
    try {
      await context.read<InteractionsProvider>().toggleLike(widget.poem.id, userId);
    } catch (e) {
      if (mounted) _showSnack('فشل في العملية، سيتم إعادة المحاولة');
    }
  }

  Future<void> _handleSave([String? userId]) async {
    HapticFeedback.lightImpact();
    final uid = userId ?? context.read<AuthProvider>().currentUser?.id;
    if (uid == null) {
      _showSnack('يجب تسجيل الدخول أولاً');
      return;
    }
    final provider = context.read<InteractionsProvider>();
    final wasSaved = provider.isSaved(widget.poem.id);
    try {
      await provider.toggleSave(widget.poem.id, uid);
      if (mounted) {
        _showSnack(wasSaved ? 'تمت الإزالة من المفضلة' : 'تم الحفظ في المفضلة');
      }
    } catch (e) {
      if (mounted) _showSnack('فشل في العملية، سيتم إعادة المحاولة');
    }
  }

  void _handleShare(String? userId) {
    HapticFeedback.mediumImpact();
    final interactions = context.read<InteractionsProvider>();
    final poem = widget.poem;
    final uid = userId ?? 'anonymous';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final semantic = sheetContext.semanticColors;
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(sheetContext).colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مشاركة القصيدة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: semantic.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              if (poem.hasImages || poem.hasVideo || poem.hasAudio)
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: semantic.infoContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.perm_media_outlined,
                        color: semantic.onInfoContainer),
                  ),
                  title: const Text(
                    'مشاركة مع الوسائط',
                    style: TextStyle(
                        fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'إرسال الصور والفيديو والصوت مع النص',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final outcome =
                        await ShareService().sharePoemWithMedia(poem);
                    if (!mounted) return;
                    if (outcome == ShareOutcome.sharedWithFiles ||
                        outcome == ShareOutcome.sharedTextOnly) {
                      await interactions.sharePoem(poem.id, uid);
                    } else if (outcome == ShareOutcome.failed) {
                      _showSnack('تعذّرت المشاركة — حاول مجدداً');
                    }
                  },
                ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: semantic.infoContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.share_outlined,
                      color: semantic.onInfoContainer),
                ),
                title: const Text(
                  'مشاركة النص',
                  style: TextStyle(
                      fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'إرسال نص القصيدة وروابط وسائطها',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final shared = await ShareService().sharePoemText(poem);
                  if (!mounted) return;
                  if (shared) {
                    await interactions.sharePoem(poem.id, uid);
                  }
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: semantic.infoContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.copy, color: semantic.onInfoContainer),
                ),
                title: const Text(
                  'نسخ النص',
                  style: TextStyle(
                      fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'نسخ نص القصيدة للحافظة',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await _copyPoemText();
                  await interactions.sharePoem(poem.id, uid);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _copyPoemText() async {
    final poem = widget.poem;
    final videoLine = poem.hasVideo ? '\n\n🎬 الفيديو: ${poem.videoUrl}' : '';
    final text =
        '${poem.title}\n\n${poem.content}$videoLine\n\n✍️ الشاعر: ${poem.poetName}\n📱 تمت المشاركة عبر تطبيق قاصد';
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _showSnack('تم نسخ النص إلى الحافظة');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static String _formatCount(int count) {
    String trim(double v) =>
        v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
    if (count >= 1000000) return '${trim(count / 1000000)}م';
    if (count >= 1000) return '${trim(count / 1000)}ك';
    return count.toString();
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Color? activeColor;
  final String semanticsLabel;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.semanticsLabel,
    this.isActive = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final theme = Theme.of(context);
    final tint = isActive ? activeColor : null;
    final iconColor = tint ?? semantic.iconSecondary;
    final textColor = tint ?? semantic.textSecondary;

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isActive
                  ? tint!.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: isActive ? 1.12 : 1.0,
                  duration: const Duration(milliseconds: 160),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: textColor,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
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
