
import 'package:qased/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/models/user_model.dart';
import '../../core/models/poem_model.dart';
import '../../core/models/poem_source.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/services/offline_data_service.dart';
import 'package:qased/core/services/app_logger.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/offline_indicator.dart';
import '../../core/widgets/post_card.dart';
import '../../core/navigation/profile_navigation.dart';
import '../../core/services/share_service.dart';
import '../social/screens/follows_screen.dart';
import '../social/widgets/follow_button.dart';
import '../poem_details/poem_details_screen.dart';
import 'edit_profile_screen.dart';
import '../poetry_matching/widgets/poetry_profile_matches_section.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId; // null = الملف الشخصي الحالي

  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isFollowing = false;
  bool _followLoaded = false;
  bool isCurrentUser = true;
  late OfflineDataService _offlineData;
  UserModel? user;
  List<PoemModel> savedPoems = [];
  List<PoemModel> likedPoems = [];
  Stream<UserModel>? _userStreamMemo;
  String? _userStreamMemoFor;
  Stream<List<PoemModel>>? _poetPoemsStream;
  bool _savedLikedLoaded = false;
  bool _poetPullDone = false;
  bool _loadingSavedLiked = false;
  // إحصاءات حقيقية محسوبة من قاعدة البيانات (لا أعمدة denormalized واقفة)
  int? _statPoems;
  int? _statFollowers;
  int? _statFollowing;
  bool _statsLoading = false;
  bool _statsLoaded = false;

  @override
  void initState() {
    super.initState();
    _offlineData = OfflineDataService();
    isCurrentUser = widget.userId == null;
    // المالك يرى ثلاث تبويبات (القصائد/المحفوظات/الإعجابات)؛ الزائر يرى القصائد فقط
    _tabController = TabController(
        length: isCurrentUser ? 3 : 1, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    // المحفوظات/الإعجابات — تبويبا المالك فقط: يُحمَّلان عند أول وصول إليهما
    if (!_tabController.indexIsChanging) return;
    if (isCurrentUser && (_tabController.index == 1 || _tabController.index == 2)) {
      _loadSavedAndLiked();
    }
  }

  /// إحصاءات محسوبة من قاعدة البيانات فعلياً:
  /// - القصائد: COUNT من جدول poems (countByPoet)
  /// - المتابعون/المتابَعون: COUNT من جدول follows (محلي) مع الأخذ بالأعلى
  ///   بين القيمة المحلية وعمود الخادم المنسوخ (غير المتزامن قد يزيد)
  Future<void> _loadRealStats(String userId, {bool force = false}) async {
    if (_statsLoading) return;
    if (_statsLoaded && !force) return; // بلا حلقة setState ↔ build
    _statsLoading = true;
    try {
      final poemsRepo = ServiceLocator.instance.poemsRepository;
      final social = ServiceLocator.instance.socialRepository;
      final poems = await poemsRepo.countByPoet(userId);
      final followers = await social.followersCount(userId);
      final following = await social.followingCount(userId);
      if (!mounted) return;
      setState(() {
        _statPoems = poems;
        _statFollowers =
            followers > (user?.followersCount ?? 0) ? followers : user?.followersCount;
        _statFollowing =
            following > (user?.followingCount ?? 0) ? following : user?.followingCount;
        _statsLoaded = true;
      });
    } catch (e) {
      AppLogger.info('⚠️ Profile stats load failed: $e');
    } finally {
      _statsLoading = false;
    }
  }

  /// تعبئة تبويبَي المحفوظات والإعجابات من SQLite — بلا بيانات شكلية.
  Future<void> _loadSavedAndLiked() async {
    if (_loadingSavedLiked) return;
    setState(() => _loadingSavedLiked = true);
    try {
      final repo = ServiceLocator.instance.poemsRepository;
      final saved = await repo.getSavedPoems();
      final liked = await repo.getLikedPoems();
      if (!mounted) return;
      setState(() {
        savedPoems = saved;
        likedPoems = liked;
        _savedLikedLoaded = true;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _savedLikedLoaded = true); // يظهر الفارغ — لا كذب
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تحميل المحفوظات: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingSavedLiked = false);
    }
  }

  /// تحميل حالة المتابعة الفعلية من القاعدة — كانت تبقى false مهما كانت.
  Future<void> _loadFollowState(String targetUserId) async {
    if (_followLoaded || isCurrentUser) return;
    try {
      final social = ServiceLocator.instance.socialRepository;
      final uid = context.read<AuthProvider>().currentUser?.id;
      if (uid == null) return;
      social.currentUserId = uid;
      final following = await social.isFollowing(targetUserId);
      if (!mounted) return;
      setState(() {
        isFollowing = following;
        _followLoaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _followLoaded = true);
    }
  }



  /// تدفق بيانات المستخدم: سحب من السحابة عند التوفر ثم بث محلي مستمر.
  /// يُبنى مرة واحدة لكل معرّف (memoized) — كان يُنشأ في build فيعيد
  /// StreamBuilder الاشتراك، ومعه refreshUser (طلب سحابي) مع كل setState.
  Stream<UserModel> _userStreamFor(String userId) {
    if (_userStreamMemoFor == userId && _userStreamMemo != null) {
      return _userStreamMemo!;
    }
    final repo = ServiceLocator.instance.usersRepository;
    _userStreamMemoFor = userId;
    _userStreamMemo = () async* {
      await repo.refreshUser(userId); // best-effort pull
      yield* repo
          .watchUser(userId)
          .where((u) => u != null)
          .cast<UserModel>();
    }();
    return _userStreamMemo!;
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = isCurrentUser
        ? context.read<AuthProvider>().currentUser?.id
        : widget.userId;

    if (userId == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: context.errorColor,
              ),
              const SizedBox(height: 20),
              const Text(
                'لم يتم تسجيل الدخول',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('رجوع'),
              ),
            ],
          ),
        ),
      );
    }

    return StreamBuilder<UserModel>(
      stream: _userStreamFor(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator.adaptive(),
            ),
          );
        }

        if (snapshot.hasError) {
          return FutureBuilder<UserModel?>(
            future: _offlineData.getCachedUser(userId),
            builder: (context, cacheSnapshot) {
              if (cacheSnapshot.hasData && cacheSnapshot.data != null) {
                user = cacheSnapshot.data!;
                return Scaffold(
                  body: Stack(
                    children: [
                      _buildProfileContent(context),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Builder(
                          builder: (ctx) => Container(
                            color: ctx.warningContainerColor,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Icon(Icons.wifi_off, color: ctx.onWarningContainerColor, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'عرض من الذاكرة المؤقتة - بدون اتصال بالإنترنت',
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
                      ),
                    ],
                  ),
                );
              }
              
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 80,
                        color: context.errorColor,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'خطأ: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('رجوع'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }

        if (!snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 80,
                    color: context.semanticColors.textTertiary,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'لم يتم العثور على المستخدم',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        user = snapshot.data!;
        return _buildProfileContent(context);
      },
    );
  }

  Widget _buildProfileContent(BuildContext context) {
    // تهيئة المسار البياني مرة واحدة (idempotent):
    // بث قصائد الشاعر من SQLite + سحب سحابي best-effort + حالة المتابعة
    final profileUserId = user!.id;
    _poetPoemsStream ??=
        ServiceLocator.instance.poemsRepository
            .watchPoetPoems(profileUserId, limit: 50);
    _loadFollowState(profileUserId);
    if (isCurrentUser && !_savedLikedLoaded && !_loadingSavedLiked) {
      // المالك: تُعبأ المحفوظات والإعجابات من SQLite عند الفتح
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadSavedAndLiked());
    }
    if (!_poetPullDone) {
      _poetPullDone = true;
      // سحب سحابي best-effort مرة واحدة عند الفتح
      ServiceLocator.instance
          .poemsRepository
          .refreshPoetPoems(profileUserId, limit: 50)
          .catchError((_) {});
    }
    _loadRealStats(profileUserId);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: context.brandTextColor,
              actions: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    tooltip: 'مشاركة الملف الشخصي',
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.semanticColors.cardElevatedSurface
                            .withValues(alpha: 0.92),
                      ),
                      child: Icon(
                        Icons.share_outlined,
                        color: context.brandTextColor,
                        size: 20,
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      final displayName = (user?.name ?? '').trim();
                      final handle = (user?.username?.trim().isNotEmpty ??
                              false)
                          ? ' (@${user!.username!.trim()})'
                          : '';
                      ShareService.instance.shareText(
                        '$displayName$handle — على قاصد، منصة الشعر العربي',
                      );
                    },
                  ),
                ),
                if (isCurrentUser)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.semanticColors.cardElevatedSurface.withValues(alpha: 0.92),
                        ),
                        child: Icon(
                          Icons.settings_outlined,
                          color: context.brandTextColor,
                          size: 20,
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        if (isCurrentUser && user != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditProfileScreen(user: user!),
                            ),
                          );
                        }
                      },
                    ),
                  ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: context.brandGradient,
                      ),
                    ),

                    Positioned(
                      bottom: 20,
                      right: 0,
                      left: 0,
                      child: Column(
                        children: [
                          FadeInDown(
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: context.brandOnGradientColor, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: context.semanticColors.shadowColor,
                                    blurRadius: 20,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: UserAvatar(
                                radius: 60,
                                imageRef: user!.getValidAvatarUrl(),
                                name: user!.name,
                                userId: user!.id,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          FadeInUp(
                            child: Text(
                              user!.name,
                              style: TextStyle(
                                color: context.brandOnGradientColor,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: context.semanticColors.shadowColor,
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (user!.username != null &&
                              user!.username!.trim().isNotEmpty)
                            FadeInUp(
                              child: Text(
                                '@${user!.username}',
                                style: TextStyle(
                                  color: context.brandOnGradientColor
                                      .withValues(alpha: 0.95),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  shadows: [
                                    Shadow(
                                      color: context
                                          .semanticColors.shadowColor,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 4),
                          FadeInUp(
                            delay: const Duration(milliseconds: 100),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: context.brandOnGradientColor.withValues(alpha: 0.9),
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user!.country,
                                  style: TextStyle(
                                    color: context.brandOnGradientColor.withValues(alpha: 0.9),
                                    fontSize: 16,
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

            SliverToBoxAdapter(
              child: OfflineIndicator(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              ),
            ),

            SliverToBoxAdapter(
              child: FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Builder(
                  builder: (context) {
                    return Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: context.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [context.cardShadow],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                              'القصائد', _statPoems ?? user!.poemsCount, context),
                          _buildDivider(context),
                          _buildStatItem(
                              'المتابعون',
                              _statFollowers ?? user!.followersCount,
                              context,
                              onTap: () => _openFollows(0)),
                          _buildDivider(context),
                          _buildStatItem(
                              'المتابَعون',
                              _statFollowing ?? user!.followingCount,
                              context,
                              onTap: () => _openFollows(1)),
                        ],
                      ),
                    );
                  }
                ),
              ),
            ),

            // زر المتابعة / تعديل الملف الشخصي
            if (!isCurrentUser)
              SliverToBoxAdapter(
                child: FadeInUp(
                  delay: const Duration(milliseconds: 300),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: FollowButton(
                        userId: user!.id,
                        initialFollowing: _followLoaded ? isFollowing : null,
                        onChanged: (following) async {
                          if (!mounted) return;
                          final authId = context
                              .read<AuthProvider>()
                              .currentUser
                              ?.id;
                          if (authId != null) {
                            ServiceLocator.instance.socialRepository
                                .currentUserId = authId;
                          }
                          setState(() => isFollowing = following);
                          await _loadRealStats(user!.id, force: true);
                        },
                      ),
                    ),
                  ),
                ),
              ),

            // وسائط بانتظار الاستكمال — تظهر للمالك فقط عند وجود ملفات معلّقة أو فاشلة
            if (isCurrentUser)
              const SliverToBoxAdapter(
                child: _PendingMediaRetryCard(),
              ),

            if (user!.bio.isNotEmpty)
              SliverToBoxAdapter(
                child: FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: Builder(
                    builder: (context) {
                      return Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [context.cardShadow],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: context.brandTextColor),
                                const SizedBox(width: 8),
                                Text(
                                  'نبذة تعريفية',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: context.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              user!.bio,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.8,
                                color: context.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  ),
                ),
              ),

            if (user!.poeticSchools.isNotEmpty)
              SliverToBoxAdapter(
                child: FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: Builder(
                    builder: (context) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [context.cardShadow],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.school_outlined,
                                    color: context.brandTextColor),
                                const SizedBox(width: 8),
                                Text(
                                  'المدارس الشعرية',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: context.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: user!.poeticSchools
                                  .map((school) => Chip(
                                        label: Text(school),
                                        backgroundColor: context.brandContainerColor,
                                        labelStyle: TextStyle(
                                          color: context.onBrandContainerColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      );
                    }
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            if (user!.awards != null && user!.awards!.isNotEmpty)
              SliverToBoxAdapter(
                child: FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  child: Builder(
                    builder: (context) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [context.cardShadow],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.emoji_events, color: context.brandTextColor),
                                const SizedBox(width: 8),
                                Text(
                                  'الجوائز والتكريمات',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: context.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...user!.awards!.map((award) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Icon(Icons.star,
                                          color: context.brandTextColor, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          award,
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: context.secondaryText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      );
                    }
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // المجاريات الشعرية — «مجارَياتي» + «قصائدي التي جُوريت» (للمالك)
            PoetryMatchProfileSection(
              profileUserId: user!.id,
              isCurrentUser: isCurrentUser,
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // التبويبات
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: context.brandTextColor,
                  unselectedLabelColor: context.secondaryText,
                  dividerColor: context.borderSubtleColor,
                  indicatorColor: context.brandTextColor,
                  indicatorWeight: 3,
                  tabs: isCurrentUser
                      ? const [
                          Tab(text: 'القصائد'),
                          Tab(text: 'المحفوظات'),
                          Tab(text: 'الإعجابات'),
                        ]
                      : const [Tab(text: 'القصائد')],
                ),
              ),
            ),

            // محتوى التبويبات
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // قصائد المستخدم — بث مباشر من SQLite (تحديث تلقائي بعد النشر)
                    StreamBuilder<List<PoemModel>>(
                      stream: _poetPoemsStream,
                      builder: (context, snap) {
                        final poems = snap.data ?? const <PoemModel>[];
                        return _buildPoemsList(poems);
                      },
                    ),

                    // المحفوظات — المالك فقط، من SQLite
                    if (isCurrentUser)
                      _loadingSavedLiked && !_savedLikedLoaded
                          ? const Center(child: CircularProgressIndicator())
                          : savedPoems.isEmpty
                              ? _buildEmptyState('لا توجد قصائد محفوظة',
                                  Icons.bookmark_border)
                              : _buildPoemsList(savedPoems),

                    // الإعجابات — المالك فقط، من SQLite
                    if (isCurrentUser)
                      _loadingSavedLiked && !_savedLikedLoaded
                          ? const Center(child: CircularProgressIndicator())
                          : likedPoems.isEmpty
                              ? _buildEmptyState('لا توجد قصائد مُعجب بها',
                                  Icons.favorite_border)
                              : _buildPoemsList(likedPoems),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int count, BuildContext context,
      {VoidCallback? onTap}) {
    final column = Column(
      children: [
        Text(
          _formatNumber(count),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: context.brandTextColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: context.secondaryText,
          ),
        ),
      ],
    );
    if (onTap == null) {
      return Semantics(label: label, child: column);
    }
    return Semantics(
      button: true,
      label: '$label — اضغط لعرض القائمة',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: column,
        ),
      ),
    );
  }

  /// يفتح قائمة المتابعين/المتابَعين للملف المعروض حاليًا.
  void _openFollows(int initialTab) {
    if (user == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            FollowsScreen(userId: user!.id, initialTab: initialTab),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: context.dividerColor,
    );
  }

  Widget _buildPoemsList(List<PoemModel> poems) {
    if (poems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.library_books_outlined, size: 80, color: context.semanticColors.textTertiary),
            const SizedBox(height: 16),
            Builder(
              builder: (context) => Text(
                'لا توجد قصائد',
                style: TextStyle(fontSize: 16, color: context.secondaryText),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: poems.length,
      itemBuilder: (context, index) {
        final poem = poems[index];
        return FadeInUp(
          delay: Duration(milliseconds: (index * 60).clamp(0, 300)),
          child: PostCard(
            key: ValueKey(poem.id),
            poem: poem,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PoemDetailsScreen(poem: PoemModelSource(poem)),
                ),
              );
            },
            onAuthorTap: () => openProfile(context, poem.poetId),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: context.semanticColors.textTertiary),
          const SizedBox(height: 16),
          Builder(
            builder: (context) => Text(
              message,
              style: TextStyle(
                fontSize: 16,
                color: context.secondaryText,
              ),
            ),
          ),
        ],
      ),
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

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: context.scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}


/// بطاقة «استكمال رفع الوسائط» للمالك: تعرض عدد الملفات المعلّقة
/// والفاشلة في طابور `poem_media` وتتيح إعادة المحاولة فورًا.
/// تظهر فقط عند وجود شيء تحتاج الانتباه؛ غير ذلك لا تشغل مساحة.
class _PendingMediaRetryCard extends StatefulWidget {
  const _PendingMediaRetryCard();

  @override
  State<_PendingMediaRetryCard> createState() =>
      _PendingMediaRetryCardState();
}

class _PendingMediaRetryCardState extends State<_PendingMediaRetryCard> {
  bool _loading = true;
  bool _retrying = false;
  int _pending = 0;
  int _uploading = 0;
  int _failed = 0;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    try {
      final summary = await ServiceLocator.instance.mediaUploadManager
          .queueSummary();
      if (!mounted) return;
      setState(() {
        _pending = summary['pending'] ?? 0;
        _uploading = summary['uploading'] ?? 0;
        _failed = summary['failed'] ?? 0;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _retryNow() async {
    setState(() => _retrying = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ServiceLocator.instance.mediaUploadManager.retryAll();
      await _reload();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
              'اكتملت محاولة الرفع — أي ملف تعذر سيُعاد في الدفعة القادمة'),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('تعذرت إعادة المحاولة: $e')),
      );
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 2,
        child: LinearProgressIndicator(minHeight: 2),
      );
    }
    final total = _pending + _uploading + _failed;
    if (total == 0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.semanticColors.borderSubtle),
        boxShadow: [context.cardShadow],
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_sync_outlined,
              color: context.brandTextColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'استكمال رفع الوسائط',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (_uploading > 0) 'قيد الرفع الآن: $_uploading',
                    if (_pending > 0) 'بانتظار: $_pending',
                    if (_failed > 0) 'تعذر رفعها: $_failed',
                  ].join('  •  '),
                  style: TextStyle(
                    fontSize: 12,
                    color: context.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: _retrying ? null : _retryNow,
            icon: _retrying
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh, size: 18),
            label: Text(_retrying ? 'جارٍ…' : 'إعادة المحاولة'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
