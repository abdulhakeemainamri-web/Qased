import 'package:flutter/material.dart';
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
import 'widgets/enhanced_poem_card.dart';
import 'widgets/home_filters.dart';

/// الصفحة الرئيسية المحسنة بتأثيرات وواجهة عصرية
class EnhancedHomeScreen extends StatefulWidget {
  const EnhancedHomeScreen({super.key});

  @override
  State<EnhancedHomeScreen> createState() => _EnhancedHomeScreenState();
}

class _EnhancedHomeScreenState extends State<EnhancedHomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _selectedIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fabAnimation;
  final List<bool> _filterSelection = [true, false, false, false, false];

  late PoemsRepository _poemsRepo;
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

    // تهيئة المتحكمات الرسومية
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fabAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );

    _animationController.forward();

    // إعداد مستمع للتمرير
    _scrollController.addListener(_onScroll);

    // تهيئة المستودع (SQLite أولًا)
    _poemsRepo = ServiceLocator.instance.poemsRepository;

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
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;

    if (_scrollOffset != offset) {
      _scrollOffset = offset;

      if (_scrollOffset > 100) {
        _animationController.animateTo(1.0,
            duration: const Duration(milliseconds: 200));
      } else {
        _animationController.animateTo(_scrollOffset / 100,
            duration: const Duration(milliseconds: 200));
      }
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
        bottomNavigationBar: _buildEnhancedBottomNav(),
        floatingActionButton: _buildEnhancedFloatingButton(),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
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
    switch (_selectedIndex) {
      case 0:
        return _buildEnhancedHomeTab();
      case 1:
        return _buildSearchTab();
      case 3:
        return _buildNotificationsTab();
      case 4:
        return _buildProfileTab();
      default:
        return _buildEnhancedHomeTab();
    }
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
              stream: _poemsRepo.watchFeed(limit: 20),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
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

                if (poems.isEmpty) {
                  return SliverFillRemaining(
                    child: _buildEmptyState(),
                  );
                }

                return SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final poem = poems[index];
                        return GestureDetector(
                          onTap: () => _handleEnhancedPoemTap(poem),
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.9,
                              end: 1.0,
                            ).animate(
                              CurvedAnimation(
                                parent: _animationController,
                                curve: Interval(
                                  0.1 * index,
                                  1.0,
                                  curve: Curves.easeOutBack,
                                ),
                              ),
                            ),
                            child: FadeInUp(
                              duration: const Duration(milliseconds: 600),
                              delay: Duration(milliseconds: 100 * index),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                child: EnhancedPoemCard(
                                  poem: poem,
                                  index: index,
                                ),
                              ),
                            ),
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
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 80),
            ),
          ],
        ),

        // زر التمرير للأعلى
        if (_scrollOffset > 300)
          Positioned(
            bottom: 100,
            right: 20,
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
                  return GestureDetector(
                    onTap: () => _handleEnhancedPoemTap(_poems[index]),
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.9,
                        end: 1.0,
                      ).animate(
                        CurvedAnimation(
                          parent: _animationController,
                          curve: Interval(
                            0.1 * index,
                            1.0,
                            curve: Curves.easeOutBack,
                          ),
                        ),
                      ),
                      child: FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        delay: Duration(milliseconds: 100 * index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: EnhancedPoemCard(
                            poem: _poems[index],
                            index: index,
                          ),
                        ),
                      ),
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

  void _onFilterSelected(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      for (int i = 0; i < _filterSelection.length; i++) {
        _filterSelection[i] = i == index;
      }
    });
  }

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
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: context.errorColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.surface,
                            width: 1.5,
                          ),
                        ),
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
  Widget _buildEmptyState() {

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
                  'لا توجد قصائد حالياً',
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
                  'كن أول من ينشر قصيدة جميلة وشاركها مع الجميع!',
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
                    onTap: () {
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
                            'ابدأ الكتابة',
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

  Widget _buildEnhancedBottomNav() {
    final navBgColor = context.cardSurfaceColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: navBgColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: context.semanticColors.shadowColor,
            blurRadius: 30,
            offset: const Offset(0, 5),
            spreadRadius: 2,
          ),
          BoxShadow(
            color: context.brandTextColor.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, 0),
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ColorFilter.mode(navBgColor, BlendMode.srcOver),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              if (index != 2) {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedIndex = index;
                });
              }
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: navBgColor.withValues(alpha: 0.8),
            elevation: 0,
            selectedItemColor: context.brandTextColor,
            unselectedItemColor: context.secondaryText,
            selectedLabelStyle: const TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
              fontSize: 12,
              height: 1.5,
            ),
            unselectedLabelStyle: const TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w500,
              fontSize: 11,
              height: 1.5,
            ),
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: [
              _buildBottomNavItem(
                Icons.home_outlined,
                Icons.home_rounded,
                'الرئيسية',
                0,
              ),
              _buildBottomNavItem(
                Icons.search_outlined,
                Icons.search_rounded,
                'بحث',
                1,
              ),
              const BottomNavigationBarItem(
                icon: SizedBox.shrink(),
                label: '',
              ),
              _buildBottomNavItem(
                Icons.notifications_outlined,
                Icons.notifications_rounded,
                'الإشعارات',
                3,
                showBadge: true,
              ),
              _buildBottomNavItem(
                Icons.person_outlined,
                Icons.person_rounded,
                'الملف',
                4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildBottomNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index, {
    bool showBadge = false,
  }) {
    final isSelected = _selectedIndex == index;

    return BottomNavigationBarItem(
      icon: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? context.brandContainerColor
                  : Colors.transparent,
            ),
            child: Icon(
              icon,
              size: 22,
              color: isSelected
                  ? context.brandTextColor
                  : context.secondaryText,
            ),
          ),
          if (showBadge && index == 3)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: context.errorColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.cardSurfaceColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
      activeIcon: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: context.brandGradient,
          boxShadow: [
            BoxShadow(
              color: context.brandTextColor.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          activeIcon,
          size: 22,
          color: context.brandOnGradientColor,
        ),
      ),
      label: label,
    );
  }

  Widget _buildEnhancedFloatingButton() {
    return ScaleTransition(
      scale: _fabAnimation,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: context.brandGradient,
          boxShadow: [
            BoxShadow(
              color: context.brandTextColor.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 2,
            ),
            BoxShadow(
              color: context.semanticColors.shadowColor,
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CreatePoemScreen(),
                fullscreenDialog: true,
              ),
            ).then((_) {
              // تحديث البيانات بعد العودة
              if (useStreams) {
                setState(() {});
              } else {
                _loadPoems();
              }
            });
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.circle,
                size: 62,
                color: context.semanticColors.cardElevatedSurface,
              ),
              Icon(
                Icons.edit_rounded,
                size: 28,
                color: context.brandTextColor,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Icon(
                  Icons.add_circle,
                  size: 16,
                  color: context.brandTextColor,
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

  // شاشات أخرى
  Widget _buildSearchTab() {
    return const SearchScreen();
  }

  Widget _buildNotificationsTab() {
    return const NotificationsScreen();
  }

  Widget _buildProfileTab() {
    return const ProfileScreen();
  }

  /// بناء الحائط الجانبي
  Widget _buildAppDrawer() {
    return Drawer(
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // رأس الحائط
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: context.brandGradient,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppLogo(
                    size: 62,
                    onDarkBackground: context.isDarkContent,
                  ),
                  const SizedBox(height: 12),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      return Text(
                        authProvider.currentUser?.name ?? 'مستخدم',
                        style: TextStyle(
                          color: context.brandOnGradientColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                        textDirection: TextDirection.rtl,
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      final userType = authProvider.currentUser?.userType
                              .toString()
                              .split('.')
                              .last ??
                          '';
                      return Text(
                        userType == 'poet' ? 'شاعر' : 'قارئ',
                        style: TextStyle(
                          color: context.brandOnGradientColor.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontFamily: 'Cairo',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // بنود القائمة
            ListTile(
              leading:
                  Icon(Icons.home_rounded, color: context.brandTextColor),
              title: const Text('الصفحة الرئيسية',
                  style: TextStyle(fontFamily: 'Cairo')),
              onTap: () {
                Navigator.pop(context);
                if (_selectedIndex != 0) {
                  setState(() => _selectedIndex = 0);
                }
              },
            ),

            ListTile(
              leading: Icon(Icons.search_rounded, color: context.brandTextColor),
              title: const Text('بحث', style: TextStyle(fontFamily: 'Cairo')),
              onTap: () {
                Navigator.pop(context);
                if (_selectedIndex != 1) {
                  setState(() => _selectedIndex = 1);
                }
              },
            ),

            Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                if (authProvider.currentUser?.userType
                        .toString()
                        .contains('poet') ??
                    false) {
                  return ListTile(
                    leading: Icon(Icons.edit_rounded, color: context.brandTextColor),
                    title: const Text('كتابة قصيدة',
                        style: TextStyle(fontFamily: 'Cairo')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CreatePoemScreen()),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            ListTile(
              leading: Icon(Icons.person_rounded, color: context.brandTextColor),
              title: const Text('ملفي الشخصي',
                  style: TextStyle(fontFamily: 'Cairo')),
              onTap: () {
                Navigator.pop(context);
                if (_selectedIndex != 4) {
                  setState(() => _selectedIndex = 4);
                }
              },
            ),

            ListTile(
              leading: Icon(Icons.settings_rounded, color: context.brandTextColor),
              title: const Text('الإعدادات',
                  style: TextStyle(fontFamily: 'Cairo')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),

            ListTile(
              leading: Icon(Icons.note_outlined, color: context.brandTextColor),
              title: const Text('أرشيف الملاحظات',
                  style: TextStyle(fontFamily: 'Cairo')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PoetryArchiveScreen()),
                );
              },
            ),

            const Divider(height: 24, indent: 16, endIndent: 16),

            // تسجيل الخروج
            ListTile(
              leading: Icon(Icons.logout_rounded, color: context.errorColor),
              title: Text('تسجيل الخروج',
                  style: TextStyle(fontFamily: 'Cairo', color: context.errorColor)),
              onTap: () async {
                Navigator.pop(context);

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
              },
            ),
          ],
        ),
      ),
    );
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
