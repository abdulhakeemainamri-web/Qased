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
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/offline_indicator.dart';
import '../../core/utils/image_helper.dart';
import '../home/widgets/poem_card.dart';
import '../poem_details/poem_details_screen.dart';
import 'edit_profile_screen.dart';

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
  bool isCurrentUser = true;
  late OfflineDataService _offlineData;
  UserModel? user;
  List<PoemModel> userPoems = [];
  List<PoemModel> savedPoems = [];
  List<PoemModel> likedPoems = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // (لا توجد خدمات Firestore مباشرة — القراءة عبر المستودع)
    _offlineData = OfflineDataService();
    isCurrentUser = widget.userId == null;
  }



  /// تدفق بيانات المستخدم: سحب من السحابة عند التوفر ثم بث محلي مستمر
  Stream<UserModel> _userStream(String userId) async* {
    final repo = ServiceLocator.instance.usersRepository;
    await repo.refreshUser(userId); // best-effort pull
    yield* repo
        .watchUser(userId)
        .where((u) => u != null)
        .cast<UserModel>();
  }

  Future<void> _toggleFollow() async {
    if (user == null) return;
    
    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
        );
      }
      return;
    }

    try {
      final social = ServiceLocator.instance.socialRepository
        ..currentUserId = authProvider.currentUser!.id;
      if (isFollowing) {
        await social.unfollow(user!.id);
      } else {
        await social.follow(user!.id);
      }

      if (mounted) {
        setState(() {
          isFollowing = !isFollowing;
          user!.followersCount += isFollowing ? 1 : -1;
        });
      }

      HapticFeedback.lightImpact();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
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
      stream: _userStream(userId),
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
                              child: CircleAvatar(
                                radius: 60,
                                backgroundColor: context.avatarBackgroundColor,
                                backgroundImage: ImageHelper.getImageProvider(user!.getValidAvatarUrl()),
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
                          _buildStatItem('القصائد', user!.poemsCount, context),
                          _buildDivider(context),
                          _buildStatItem('المتابعون', user!.followersCount, context),
                          _buildDivider(context),
                          _buildStatItem('المتابَعون', user!.followingCount, context),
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
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _toggleFollow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFollowing
                              ? context.semanticColors.surfaceSubtle
                              : Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isFollowing
                            ? Text(
                                'إلغاء المتابعة',
                                style: TextStyle(
                                  color: context.primaryText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : Ink(
                                decoration: BoxDecoration(
                                  gradient: context.brandGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Container(
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.person_add,
                                          color: context.brandOnGradientColor),
                                      const SizedBox(width: 8),
                                      Text(
                                        'متابعة',
                                        style: TextStyle(
                                          color: context.brandOnGradientColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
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
                  tabs: const [
                    Tab(text: 'القصائد'),
                    Tab(text: 'المحفوظات'),
                    Tab(text: 'الإعجابات'),
                  ],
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
                    // قصائد المستخدم
                    _buildPoemsList(userPoems),

                    // المحفوظات
                    _buildEmptyState(
                        'لا توجد قصائد محفوظة', Icons.bookmark_border),

                    // الإعجابات
                    _buildEmptyState(
                        'لا توجد قصائد مُعجب بها', Icons.favorite_border),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int count, BuildContext context) {
    return Column(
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
          delay: Duration(milliseconds: 100 * index),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PoemDetailsScreen(poem: PoemModelSource(poem)),
                ),
              );
            },
            child: PoemCard(
              poem: poem,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PoemDetailsScreen(poem: PoemModelSource(poem)),
                  ),
                );
              },
              onLike: () {},
              onComment: () {},
              onShare: () {},
            ),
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
