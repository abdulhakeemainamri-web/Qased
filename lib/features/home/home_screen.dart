import 'package:flutter/material.dart';
import '../../core/theme/app_design_tokens.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/models/poem_model.dart';
import '../../core/models/poem_source.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/data/repositories/poems_repository.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/app_logo.dart';
import '../search/search_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';
import '../create_poem/create_poem_screen.dart';
import '../poem_details/poem_details_screen.dart';
import '../settings/settings_screen.dart';
import '../poetry_archive/poetry_archive_screen.dart';
import '../poetry_matching/poetry_match_arena_screen.dart';
import '../poetry_matching/widgets/match_badge.dart';
import '../../core/services/poetry_match_service.dart';
import '../../core/widgets/post_card.dart';
import '../../core/navigation/profile_navigation.dart';
import 'widgets/home_filters.dart';
import '../../core/widgets/app_navigation_bar.dart';
import '../../core/widgets/app_drawer.dart';

/// الصفحة الرئيسية المحسنة بتأثيرات وواجهة عصرية
class EnhancedHomeScreen extends StatefulWidget {
  const EnhancedHomeScreen({super.key});

  @override
  State<EnhancedHomeScreen> createState() => _EnhancedHomeScreenState();
}

class _EnhancedHomeScreenState extends State<EnhancedHomeScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  late Stream<int> _unreadCountStream;
  final List<bool> _filterSelection = [true, false, false, false, false, false];

  /// شارات «مجاراة شعرية» في الرئيسية — دفعة IN واحدة لكل دفعة تظهر.
  Set<String> _feedReplyIds = {};
  String? _feedReplyIdsSignature;

  late PoemsRepository _poemsRepo;

  /// تيار التغذية مخزّن مرة واحدة — إنشاءه داخل `build()` كان يعيد
  /// الاشتراك مع كل إعادة رسم (waiting → فكّك البطاقة → وميض + فشل
  /// تشغيل الفيديو). يُنشأ في initState ويُستبدل فقط عند تبديل التبويب
  /// بين «الكل» و«متابَعون» داخل setState.
  late Stream<List<PoemModel>> _feedStream;

  /// التياران محفوظان — التبديل بينهما لحظي ومع إعادة
  /// استخدام التيار نفسه لا تُفقد الهوية ولا تُعاد البطاقات.
  Stream<List<PoemModel>>? _mainFeedStream;
  Stream<List<PoemModel>>? _followingFeedStream;
  Stream<List<PoemModel>>? _savedFeedStream;

  List<PoemModel> _poems = [];
  bool _isLoading = true;
  String? _errorMessage;

  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  static const bool useStreams = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // إعداد مستمع للتمرير
    _scrollController.addListener(_onScroll);

    // تهيئة المستودع (SQLite أولًا) + تيار التغذية الدائم
    _poemsRepo = ServiceLocator.instance.poemsRepository;
    _mainFeedStream = _poemsRepo.watchFeed(limit: 20);
    _feedStream = _mainFeedStream!;

    // بثّ عدد الإشعارات غير المقروءة (مصدر محلي حقيقي، يتحدث لحظيًا)
    try {
      _unreadCountStream = ServiceLocator.instance.notificationsRepository
          .watch()
          .map((items) => items.where((n) => !n.isRead).length);
    } catch (_) {
      _unreadCountStream = Stream<int>.value(0);
    }

    if (!useStreams) {
      _loadPoems();
    }

    // إضافة اهتزاز ناعم عند التحميل
    Future.delayed(const Duration(milliseconds: 300), () {
      HapticFeedback.lightImpact();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // تحديث البيانات عند العودة للتطبيق
      if (useStreams) {
        setState(() {});
      } else {
        _loadPoems();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;

    if (offset == _scrollOffset) return;
    final crossed = (offset > 300) != (_scrollOffset > 300);
    _scrollOffset = offset;
    // إصلاح وظيفي: زر «العودة للأعلى» لا يظهر إلا بعد setState
    if (crossed && mounted) {
      setState(() {});
    }
  }

  Future<void> _loadPoems() async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoading = true;
      });

      // سحب من السحابة عند التوفر + قراءة محلية (تعمل دون إنترنت)
      final poems = await _poemsRepo.refresh(limit: 20);

      if (mounted) {
        setState(() {
          _poems = poems;
          _isLoading = false;
          _errorMessage = null;
        });

        // اهتزاز ناعم عند اكتمال التحميل
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'فشل تحميل القصائد: $e';
          _poems = [];
        });

        // اهتزاز للإشارة للخطأ
        HapticFeedback.heavyImpact();
      }
      debugPrint('❌ Error loading poems: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkContent;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Theme.of(context).colorScheme.surface,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        extendBody: true,
        drawer: _buildAppDrawer(),
        body: Column(
          children: [
            Consumer<ConnectivityProvider>(
              builder: (context, connectivity, _) {
                if (connectivity.isOffline) {
                  return _buildOfflineBanner();
                }
                return const SizedBox.shrink();
              },
            ),
            Expanded(
              child: _buildEnhancedBody(),
            ),
          ],
        ),
        bottomNavigationBar: AppNavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onNavDestinationSelected,
          unreadStream: _unreadCountStream,
          onCreateTap: _openCreatePoem,
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return SlideInDown(
      duration: const Duration(milliseconds: 300),
      child: Builder(
        builder: (ctx) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: ctx.warningContainerColor,
          child: Row(
            children: [
              Icon(Icons.wifi_off, color: ctx.onWarningContainerColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'بدون اتصال بالإنترنت - البيانات المعروضة قد تكون قديمة',
                  style: TextStyle(
                    color: ctx.onWarningContainerColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedBody() {
    // الفهارس الدلالية ثابتة (0 الرئيسية · 1 بحث · 3 إشعارات · 4 الملف)
    // والموضع 2 محجوز لزر الإنشاء — وIndexedStack يحافظ على حالة التبويبات
    const stackOrder = <int, int>{0: 0, 1: 1, 3: 2, 4: 3};
    final stackIndex = stackOrder[_selectedIndex] ?? 0;

    return IndexedStack(
      index: stackIndex,
      children: [
        _buildEnhancedHomeTab(),
        const SearchScreen(),
        const NotificationsScreen(),
        const ProfileScreen(),
      ],
    );
  }

  Widget _buildEnhancedHomeTab() {
    if (useStreams) {
      return _buildEnhancedHomeTabWithStream();
    }
    return _buildEnhancedHomeTabLegacy();
  }

  /// بناء Home Tab باستخدام Streams (المزامنة الحية)
  Widget _buildEnhancedHomeTabWithStream() {
    return Stack(
      children: [
        CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            _buildSliverAppBar(),

            // شريط الترشيح العائم
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyHeaderDelegate(
                child: HomeFilters(
                  selectedIndex: _filterSelection.indexOf(true),
                  onSelected: _onFilterSelected,
                ),
              ),
            ),

            StreamBuilder<List<PoemModel>>(
              stream: _feedStream,
              builder: (context, snapshot) {
                // أثناء waiting: إن وصلت بيانات من قبل نبني القائمة بها
                // بدل إسقاطها بقفر — يمنع اختفاء/ظهور البطاقات.
                if (!snapshot.hasData &&
                    snapshot.connectionState == ConnectionState.waiting) {
                  return SliverFillRemaining(
                    child: _buildLoadingState(),
                  );
                }

                if (snapshot.hasError) {
                  return SliverFillRemaining(
                    child: _buildErrorState(
                      'خطأ في تحميل البيانات: ${snapshot.error}',
                      _loadPoems,
                    ),
                  );
                }

                final poems = snapshot.data ?? [];
                _scheduleFeedReplyIdsLoad(poems);

                if (poems.isEmpty) {
                  if (_isFollowingStream) {
                    return SliverFillRemaining(
                      child: _buildEmptyState(
                        title: 'لا توجد قصائد من متابَعينك بعد',
                        subtitle:
                            'تابع شعراء من البحث أو «اكتشف الشعراء» — وستظهر قصائدهم هنا دائمًا أولًا',
                        ctaLabel: 'اكتشف الشعراء',
                        onCta: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SearchScreen(),
                              ),
                            ),
                      ),
                    );
                  }
                  if (_isSavedStream) {
                    return SliverFillRemaining(
                      child: _buildEmptyState(
                        title: 'لا توجد قصائد محفوظة بعد',
                        subtitle:
                            'احفظ القصائد التي تعجبك من زر «حفظ في المفضلة» — وستظهر هنا دائمًا',
                        ctaLabel: 'تصفّح الرئيسية',
                        onCta: () => setState(() => _onFilterSelected(0)),
                      ),
                    );
                  }
                  return SliverFillRemaining(
                    child: _buildEmptyState(
                      title: _filterSelection[1]
                          ? 'لا توجد قصائد عمودية في التغذية'
                          : _filterSelection[2]
                              ? 'لا توجد قصائد حرة في التغذية'
                              : _filterSelection[3]
                                  ? 'لا توجد قصائد نثرية في التغذية'
                                  : null,
                      subtitle: _filterSelection[1] ||
                              _filterSelection[2] ||
                              _filterSelection[3]
                          ? 'النطاق مقصور على نوع القصيدة المحدد — جرّب «الكل» لعرض كل القصائد'
                          : null,
                      ctaLabel: _filterSelection[1] ||
                              _filterSelection[2] ||
                              _filterSelection[3]
                          ? 'عرض الكل'
                          : null,
                      onCta: _filterSelection[1] ||
                              _filterSelection[2] ||
                              _filterSelection[3]
                          ? () => setState(() => _onFilterSelected(0))
                          : null,
                    ),
                  );
                }

                return SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final poem = poems[index];
                        final isReply = _feedReplyIds.contains(poem.id);
                        // بلا حركة ظهور متدرجة: تُعيد تشغيل الحركة على كل
                        // إعادة تركيب وتضيف وميضًا عند التمرير — البطاقات
                        // يجب أن تظهر فورًا بثبات.
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (isReply)
                                  const Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 4),
                                      child: MatchBadge(),
                                    ),
                                  ),
                                PostCard(
                                  key: ValueKey(poem.id),
                                  poem: poem,
                                  onTap: () => _handleEnhancedPoemTap(poem),
                                  onAuthorTap: () => openProfile(context, poem.poetId),
                                  // أول بطاقة فيديو في التغذية فقط تقرأ
                                  // سياسة التشغيل التلقائي؛ الباقي lazy دومًا
                                  autoplayVideo: index == 0,
                                ),
                              ],
                            ),
                          );
                      },
                      childCount: poems.length,
                    ),
                  ),
                );
              },
            ),

            // مسافة في الأسفل لحساب شريط التنقل
            SliverPadding(
              padding: EdgeInsets.only(bottom: AppSpacing.bottomNavClearance),
            ),
          ],
        ),

        // زر التمرير للأعلى
        if (_scrollOffset > 300)
          PositionedDirectional(
            bottom: 100,
            end: 16,
            child: FadeInRight(
              child: FloatingActionButton.small(
                onPressed: () {
                  _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                  HapticFeedback.lightImpact();
                },
                tooltip: 'العودة إلى الأعلى',
                backgroundColor: context.brandTextColor,
                foregroundColor: context.brandOnFilledColor,
                elevation: 8,
                child: const Icon(Icons.arrow_upward_rounded),
              ),
            ),
          ),
      ],
    );
  }

  /// بناء Home Tab باستخدام Future (الطريقة القديمة)
  Widget _buildEnhancedHomeTabLegacy() {
    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),

        // فلاتر القصائد المحسنة
        SliverToBoxAdapter(
          child: FadeInLeft(
            duration: const Duration(milliseconds: 500),
            child: HomeFilters(
              selectedIndex: _filterSelection.indexOf(true),
              onSelected: _onFilterSelected,
            ),
          ),
        ),

        // حالة التحميل
        if (_isLoading)
          SliverFillRemaining(
            child: _buildLoadingState(),
          )
        else if (_errorMessage != null)
          SliverFillRemaining(
            child: _buildErrorState(_errorMessage!, _loadPoems),
          )
        else if (_poems.isEmpty)
          SliverFillRemaining(
            child: _buildEmptyState(),
          )
        else
          // قائمة القصائد المحسنة
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  _scheduleFeedReplyIdsLoad(_poems);
                  final poem = _poems[index];
                  final isReply = _feedReplyIds.contains(poem.id);
                  return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isReply)
                            const Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 4),
                                child: MatchBadge(),
                              ),
                            ),
                          PostCard(
                            key: ValueKey(poem.id),
                            poem: poem,
                            onTap: () => _handleEnhancedPoemTap(poem),
                            onAuthorTap: () => openProfile(context, poem.poetId),
                            autoplayVideo: index == 0,
                          ),
                        ],
                      ),
                    );
                },
                childCount: _poems.length,
              ),
            ),
          ),
      ],
    );
  }

  /// تحميل معرّفات الجوابيات ضمن الدفعة الظاهرة — استعلام IN واحد.
  void _scheduleFeedReplyIdsLoad(List<PoemModel> poems) {
    if (poems.isEmpty) return;
    final ids = poems.map((p) => p.id).toList()..sort();
    final signature = ids.join(',');
    if (_feedReplyIdsSignature == signature) return;
    _feedReplyIdsSignature = signature;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final found = await PoetryMatchService.instance.replyIdsAmong(ids);
      if (!mounted) return;
      setState(() => _feedReplyIds = found);
    });
  }

  void _onFilterSelected(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      for (int i = 0; i < _filterSelection.length; i++) {
        _filterSelection[i] = i == index;
      }
      // تبديل مصدر التغذية — كل التبويبات حقيقية الآن (SQLite محلي)
      final Stream<List<PoemModel>> next = switch (index) {
        0 => _mainFeedStream ??= _poemsRepo.watchFeed(limit: 20),
        1 => _poemsRepo.watchFeed(limit: 20, poemType: 'classical'),
        2 => _poemsRepo.watchFeed(limit: 20, poemType: 'free'),
        3 => _poemsRepo.watchFeed(limit: 20, poemType: 'prose'),
        4 => _savedFeedStream ??= _poemsRepo.watchSavedFeed(limit: 20),
        5 => _followingFeedStream ??=
            _poemsRepo.watchFollowingFeed(limit: 20),
        _ => _mainFeedStream!,
      };
      _feedStream = next;
    });
  }

  bool get _isFollowingStream => _filterSelection.length > 5 && _filterSelection[5];
  bool get _isSavedStream => _filterSelection.length > 4 && _filterSelection[4];

  void _handleEnhancedPoemTap(PoemModel poem) {
    HapticFeedback.selectionClick();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PoemDetailsScreen(
          poem: PoemModelSource(poem),
        ),
      ),
    );
  }

  /// بناء شريط التطبيق كـ SliverAppBar
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      floating: true,
      snap: true,
      expandedHeight: 120,
      collapsedHeight: 70,
      backgroundColor:
          Theme.of(context).colorScheme.surface.withValues(alpha: 0.95),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: ContinuousRectangleBorder(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        side: BorderSide(
          color: context.borderSubtleColor,
          width: 1,
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                context.brandTextColor.withValues(alpha: 0.08),
                Colors.transparent,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FadeInDown(
                  duration: const Duration(milliseconds: 800),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppLogo(
                        size: 46,
                        onDarkBackground: context.isDarkContent,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'اتحاد الشعراء',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: context.brandTextColor,
                                fontFamily: 'Amiri',
                                shadows: [
                                  Shadow(
                                    blurRadius: 10,
                                    color: context.semanticColors.shadowColor,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'منصة شعراء المسيرة',
                              style: TextStyle(
                                fontSize: 11,
                                color: context.secondaryText,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: FadeInDown(
            delay: const Duration(milliseconds: 200),
            child: IconButton(
              icon: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.semanticColors.surfaceSubtle,
                  boxShadow: [
                    BoxShadow(
                      color: context.semanticColors.shadowColor,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: context.borderSubtleColor,
                    width: 1,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.notifications_outlined,
                        color: context.primaryIconColor,
                        size: 22,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: StreamBuilder<int>(
                        stream: _unreadCountStream,
                        initialData: 0,
                        builder: (context, snapshot) {
                          final count = snapshot.data ?? 0;
                          if (count <= 0) return const SizedBox.shrink();
                          return Container(
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.error,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color:
                                    Theme.of(context).colorScheme.surface,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              count > 99 ? '+99' : '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Cairo',
                                height: 1.2,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              onPressed: () {
                _switchToNotifications();
              },
            ),
          ),
        ),
      ],
    );
  }

  /// بناء حالة التحميل
  Widget _buildLoadingState() {
    return ShimmerLoadingWrapper(
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // شعار جميل
              Container(
                width: 100,
                height: 100,
                margin: const EdgeInsets.only(bottom: 30),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: context.brandGradient,
                  boxShadow: [
                    BoxShadow(
                      color: context.brandTextColor.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  size: 50,
                  color: context.brandOnGradientColor,
                ),
              ),

              // مؤشر التحميل
              SizedBox(
                width: 60,
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.brandTextColor.withValues(alpha: 0.3),
                      ),
                      strokeWidth: 3,
                    ),
                    CircularProgressIndicator.adaptive(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.brandTextColor,
                      ),
                      strokeWidth: 3,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              Builder(
                builder: (ctx) => Text(
                  'جاري تحميل القصائد...',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ctx.primaryText,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (ctx) => Text(
                  'استمتع بأجمل القصائد العربية',
                  style: TextStyle(
                    fontSize: 14,
                    color: ctx.secondaryText,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// بناء حالة الخطأ
  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // أيقونة الخطأ مع تأثير
              Container(
                width: 90,
                height: 90,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.errorContainerColor,
                  boxShadow: [
                    BoxShadow(
                      color: context.errorColor.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: context.errorColor,
                ),
              ),

              Text(
                'عذراً!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: context.errorColor,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 16),

              Builder(
                builder: (ctx) => Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: ctx.secondaryText,
                    fontFamily: 'Cairo',
                    height: 1.6,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 36),

              // زر إعادة المحاولة
              Container(
                decoration: BoxDecoration(
                  gradient: context.brandGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: context.brandTextColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onRetry,
                    borderRadius: BorderRadius.circular(28),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 36, vertical: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            color: context.brandOnGradientColor,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'حاول مرة أخرى',
                            style: GoogleFonts.cairo(
                              color: context.brandOnGradientColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// بناء حالة عدم وجود بيانات
  Widget _buildEmptyState({String? title, String? subtitle, String? ctaLabel, VoidCallback? onCta}) {

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // رسم توضيحي للفراغ
              Container(
                width: 120,
                height: 120,
                margin: const EdgeInsets.only(bottom: 28),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      context.brandContainerColor.withValues(alpha: 0.6),
                      context.brandContainerColor.withValues(alpha: 0.3),
                    ],
                  ),
                ),
                child: Icon(
                  Icons.library_books_outlined,
                  size: 60,
                  color: context.brandTextColor,
                ),
              ),

              Builder(
                builder: (ctx) => Text(
                  title ?? 'لا توجد قصائد حالياً',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: ctx.primaryText,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),

              Builder(
                builder: (ctx) => Text(
                  subtitle ?? 'كن أول من ينشر قصيدة جميلة وشاركها مع الجميع!',
                  style: TextStyle(
                    fontSize: 15,
                    color: ctx.secondaryText,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),

              // زر البدء
              Container(
                decoration: BoxDecoration(
                  gradient: context.brandGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: context.brandTextColor.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onCta ?? () {
                      HapticFeedback.mediumImpact();
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  const CreatePoemScreen(),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 0.8, end: 1.0)
                                    .animate(animation),
                                child: child,
                              ),
                            );
                          },
                          fullscreenDialog: true,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(28),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            color: context.brandOnGradientColor,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            ctaLabel ?? 'ابدأ الكتابة',
                            style: GoogleFonts.cairo(
                              color: context.brandOnGradientColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _switchToNotifications() {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedIndex = 3;
    });
  }

  /// القائمة الجانبية الموحدة (الهوية الحقيقية للمستخدم + أقسام منظمة)
  Widget _buildAppDrawer() {
    return AppDrawer(
      selectedIndex: _selectedIndex,
      onNavigateTab: (index) {
        Navigator.pop(context);
        if (_selectedIndex != index) {
          setState(() => _selectedIndex = index);
        }
      },
      // القائمة تفتح صفحة الملف الشخصي (فيها زر «تعديل الملف الشخصي» للمالك)
      onOpenProfile: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        );
      },
      onWritePoetry: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CreatePoemScreen(),
            fullscreenDialog: true,
          ),
        );
      },
      onOpenSettings: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        );
      },
      onOpenArchive: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PoetryArchiveScreen()),
        );
      },
      onOpenArena: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PoetryMatchArenaScreen()),
        );
      },
      onSignOut: _handleSignOut,
    );
  }

  /// تبويب موحد بالتمييز الدلالي — يُحاكي تبديل التبويب من الأعلى والدرج
  void _onNavDestinationSelected(int index) {
    if (_selectedIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  /// زر الإنشاء الذهبي — نفس السلوك الأصلي (fullscreenDialog + تحديث بعد العودة)
  void _openCreatePoem() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CreatePoemScreen(),
        fullscreenDialog: true,
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  /// تسجيل الخروج — نفس تدفق التأكيد الأصلي حرفيًا
  Future<void> _handleSignOut() async {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(); // إغلاق الدرج المفتوح أولًا
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج',
            style: TextStyle(fontFamily: 'Cairo')),
        content: const Text('هل تريد تسجيل الخروج من التطبيق؟',
            style: TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء',
                style: TextStyle(fontFamily: 'Cairo')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('تسجيل الخروج',
                style: TextStyle(
                    fontFamily: 'Cairo', color: context.errorColor)),
          ),
        ],
      ),
    );

    if (confirm ?? false) {
      if (mounted) {
        await context.read<AuthProvider>().signOut();
        if (mounted) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/', (route) => false);
        }
      }
    }
  }

}

/// كلاس مساعد للرأس اللاصق
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyHeaderDelegate({required this.child});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: context.scaffoldBackgroundColor,
      alignment: Alignment.center,
      child: child,
    );
  }

  @override
  double get maxExtent => 70;

  @override
  double get minExtent => 70;

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return child != oldDelegate.child;
  }
}

/// تأثير التلألؤ للتحميل
class ShimmerLoadingWrapper extends StatelessWidget {
  final Widget child;
  final bool isLoading;

  const ShimmerLoadingWrapper({
    super.key,
    required this.child,
    this.isLoading = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoading) return child;

    return Shimmer.fromColors(
      baseColor: context.semanticColors.shimmerBase,
      highlightColor: context.semanticColors.shimmerHighlight,
      period: const Duration(seconds: 1),
      child: child,
    );
  }
}
