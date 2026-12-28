
import 'package:qased/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/providers/search_provider.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/models/poem_source.dart';
import '../../core/widgets/post_card.dart';
import '../../core/services/poetry_match_service.dart';
import '../../core/navigation/profile_navigation.dart';
import '../poetry_matching/widgets/match_badge.dart';
import '../poem_details/poem_details_screen.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/models/user_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _poemsScrollController;
  final TextEditingController _searchController = TextEditingController();
  late FocusNode _searchFocusNode;

  /// شارة «مجاراة شعرية» — دفعة IN واحدة من SQLite للنتائج المحمّلة.
  Set<String> _replyIds = {};
  String? _replyIdsSignature;
  bool _repliesOnly = false;

  /// قسم «اكتشف الشعراء» في الحالة الفارغة — بيانات حقيقية من users/الخادم.
  List<UserModel>? _discoverPoets;
  bool _discoverLoading = false;
  String? _discoverError;
  int _discoverSort = 0; // 0 = حديثو الانضمام | 1 = الأنشط (الأكثر قصائد)
  String? _discoverSchool;
  final TextEditingController _discoverSchoolController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _poemsScrollController = ScrollController();
    _searchFocusNode = FocusNode();

    _poemsScrollController.addListener(_onPoemsScroll);
    _loadDiscover();
  }

  void _onPoemsScroll() {
    final searchProvider = context.read<SearchProvider>();
    
    if (_poemsScrollController.position.pixels >= 
        _poemsScrollController.position.maxScrollExtent - 500) {
      if (searchProvider.hasMorePoems && 
          !searchProvider.isLoadingMorePoems) {
        searchProvider.loadMorePoems();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _discoverSchoolController.dispose();
    _searchFocusNode.dispose();
    _tabController.dispose();
    _poemsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Consumer<ConnectivityProvider>(
                  builder: (context, connectivity, _) {
                    if (connectivity.isOffline) {
                      return _buildOfflineBanner();
                    }
                    return const SizedBox.shrink();
                  },
                ),
                _buildSearchHeader(context),
                Expanded(
                  child: Consumer<SearchProvider>(
                    builder: (context, searchProvider, _) {
                      if (searchProvider.isEmpty) {
                        return _buildInitialState(context, searchProvider);
                      }
                      return _buildSearchResults(context, searchProvider);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildOfflineBanner() {
    return SlideInDown(
      duration: const Duration(milliseconds: 300),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: context.warningContainerColor,
        child: Row(
          children: [
            Icon(Icons.wifi_off, color: context.onWarningContainerColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'بدون اتصال - عرض النتائج المحفوظة',
                style: TextStyle(
                  color: context.onWarningContainerColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader(BuildContext context) {
    return FadeInDown(
      duration: const Duration(milliseconds: 400),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: context.brandGradient,
          boxShadow: [context.cardShadow],
        ),
        child: Column(
          children: [
            _buildSearchField(),
            Consumer<SearchProvider>(
              builder: (context, searchProvider, _) {
                if (searchProvider.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: [
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'نتائج البحث عن: "${searchProvider.query}"',
                            style: TextStyle(
                              color: context.brandOnGradientColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (searchProvider.isLoading)
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                context.brandOnGradientColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Consumer<SearchProvider>(
      builder: (context, searchProvider, _) {
        final hasQuery = searchProvider.query.isNotEmpty;

        return Container(
          decoration: BoxDecoration(
            color: context.cardSurfaceColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [context.cardShadow],
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: (value) {
              searchProvider.updateQuery(value);
              HapticFeedback.lightImpact();
            },
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                searchProvider.searchFromRecent(value.trim());
              }
            },
            style: TextStyle(
              fontSize: 16,
              color: context.primaryText,
              fontFamily: 'Cairo',
            ),
            decoration: InputDecoration(
              hintText: 'ابحث عن شعراء أو قصائد...',
              hintStyle: TextStyle(
                color: context.secondaryText,
                fontFamily: 'Cairo',
              ),
              prefixIcon: Icon(
                Icons.search,
                color: context.brandTextColor,
                size: 20,
              ),
              suffixIcon: hasQuery
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      color: context.secondaryText,
                      onPressed: () {
                        _searchController.clear();
                        searchProvider.clearSearch();
                        HapticFeedback.lightImpact();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: context.semanticColors.inputFill,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInitialState(
      BuildContext context, SearchProvider searchProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: context.semanticColors.poetryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.search,
                      size: 80,
                      color: context.brandTextColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'ابحث عن شعراء وقصائد',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: context.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اكتشف عالم الشعر العربي',
                    style: TextStyle(
                      fontSize: 16,
                      color: context.secondaryText,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
          if (searchProvider.recentSearches.isNotEmpty) ...[
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              duration: const Duration(milliseconds: 500),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'آخر عمليات البحث',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.primaryText,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      searchProvider.clearRecentSearches();
                      HapticFeedback.lightImpact();
                    },
                    child: Text(
                      'مسح الكل',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.brandTextColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FadeInUp(
              delay: const Duration(milliseconds: 250),
              duration: const Duration(milliseconds: 500),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: searchProvider.recentSearches
                    .map(
                      (term) => _buildRecentSearchChip(
                        context,
                        term,
                        searchProvider,
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 32),
          ],
          _buildDiscoverPoets(context),
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            duration: const Duration(milliseconds: 500),
            child: Text(
              'الاقتراحات الشهيرة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.primaryText,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            duration: const Duration(milliseconds: 500),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildSuggestionChip('أحمد شوقي', Icons.person),
                _buildSuggestionChip('نزار قباني', Icons.person),
                _buildSuggestionChip('محمود درويش', Icons.person),
                _buildSuggestionChip('شعر عمودي', Icons.category),
                _buildSuggestionChip('شعر حر', Icons.category),
                _buildSuggestionChip('غزل', Icons.favorite),
                _buildSuggestionChip('وطن', Icons.flag),
                _buildSuggestionChip('حب', Icons.favorite_border),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadDiscover() async {
    if (_discoverLoading) return;
    setState(() {
      _discoverLoading = true;
      _discoverError = null;
    });
    try {
      final repo = ServiceLocator.instance.usersRepository;
      final poets = await repo.discoverPoets(
        sort: _discoverSort == 0 ? 'new' : 'active',
        school: _discoverSchool,
        limit: 10,
      );
      if (!mounted) return;
      setState(() {
        _discoverPoets = poets;
        _discoverLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _discoverError = 'تعذر تحميل الشعراء — تحقق من الاتصال';
        _discoverLoading = false;
      });
    }
  }

  /// قسم «اكتشف الشعراء» — حقيقي بالكامل (لا قوائم وهمية، لا «الأكثر شهرة»).
  Widget _buildDiscoverPoets(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          duration: const Duration(milliseconds: 500),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'اكتشف الشعراء',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.primaryText,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              ChoiceChip(
                label: const Text('حديثو الانضمام'),
                selected: _discoverSort == 0,
                onSelected: (v) {
                  if (_discoverSort == 0) return;
                  setState(() => _discoverSort = 0);
                  _loadDiscover();
                },
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('الأنشط'),
                selected: _discoverSort == 1,
                onSelected: (v) {
                  if (_discoverSort == 1) return;
                  setState(() => _discoverSort = 1);
                  _loadDiscover();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _discoverSchoolController,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'الترشيح حسب المدرسة الشعرية (اختياري)',
            prefixIcon: const Icon(Icons.school_outlined, size: 20),
            suffixIcon: _discoverSchoolController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    tooltip: 'مسح',
                    onPressed: () {
                      _discoverSchoolController.clear();
                      setState(() => _discoverSchool = null);
                      _loadDiscover();
                    },
                  )
                : null,
            filled: true,
            fillColor: context.cardBackground,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.borderSubtleColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.borderSubtleColor),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
          ),
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
          onSubmitted: (v) {
            setState(() =>
                _discoverSchool = v.trim().isEmpty ? null : v.trim());
            _loadDiscover();
          },
          onChanged: (v) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_discoverLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator.adaptive()),
          )
        else if (_discoverError != null)
          Column(
            children: [
              Text(
                _discoverError!,
                style: TextStyle(
                  color: context.secondaryText,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _loadDiscover,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          )
        else if (_discoverPoets != null && _discoverPoets!.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'لا يوجد شعراء مسجّلون بعد — كن أول شاعر على قاصد',
              style: TextStyle(
                color: context.secondaryText,
                fontFamily: 'Cairo',
              ),
            ),
          )
        else if (_discoverPoets != null)
          ..._discoverPoets!.map((poet) => _buildDiscoverPoetTile(poet)),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildDiscoverPoetTile(UserModel poet) {
    return FadeInUp(
      duration: const Duration(milliseconds: 400),
      child: Card(
        color: context.cardBackground,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: context.borderSubtleColor),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          leading: UserAvatar(
            radius: 26,
            imageRef: poet.getValidAvatarUrl(),
            name: poet.name,
            userId: poet.id,
          ),
          title: Text(
            poet.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          subtitle: Text(
            [
              if (poet.username != null && poet.username!.isNotEmpty)
                '@${poet.username}',
              '${poet.followersCount} متابع • ${poet.poemsCount} قصيدة',
            ].join(' • '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: context.secondaryText,
              fontFamily: 'Cairo',
            ),
          ),
          trailing: const Icon(Icons.chevron_left),
          onTap: () {
            HapticFeedback.lightImpact();
            if (canOpenProfile(poet.id)) {
              openProfile(context, poet.id);
            }
          },
        ),
      ),
    );
  }

  Widget _buildRecentSearchChip(
      BuildContext context, String term, SearchProvider searchProvider) {
    return GestureDetector(
      onTap: () {
        _searchController.text = term;
        searchProvider.searchFromRecent(term);
        HapticFeedback.lightImpact();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: context.semanticColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: context.borderSubtleColor,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: 14,
              color: context.secondaryText,
            ),
            const SizedBox(width: 6),
            Text(
              term,
              style: TextStyle(
                fontSize: 12,
                color: context.primaryText,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String label, IconData icon) {
    return Consumer<SearchProvider>(
      builder: (context, searchProvider, _) {
        return GestureDetector(
          onTap: () {
            _searchController.text = label;
            searchProvider.updateQuery(label);
            HapticFeedback.lightImpact();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.brandContainerColor.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.brandTextColor.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: context.brandTextColor,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.brandTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(
      BuildContext context, SearchProvider searchProvider) {
    if (searchProvider.error != null) {
      return _buildErrorState(context, searchProvider.error!);
    }

    if (searchProvider.isLoading) {
      return _buildLoadingState();
    }

    if (!searchProvider.hasResults) {
      return _buildNoResultsState(searchProvider.query);
    }

    return Column(
      children: [
        FadeInDown(
          duration: const Duration(milliseconds: 300),
          child: Container(
            color: context.cardSurfaceColor,
            child: TabBar(
              controller: _tabController,
              labelColor: context.brandTextColor,
              unselectedLabelColor: context.secondaryText,
              indicatorColor: context.brandTextColor,
              indicatorWeight: 3,
              dividerColor: context.borderSubtleColor,
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('الشعراء', style: TextStyle(fontFamily: 'Cairo')),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.brandContainerColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${searchProvider.poets.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.onBrandContainerColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('القصائد', style: TextStyle(fontFamily: 'Cairo')),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.brandContainerColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${searchProvider.poems.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.onBrandContainerColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPoetsList(context, searchProvider),
              _buildPoemsList(context, searchProvider),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPoetsList(
      BuildContext context, SearchProvider searchProvider) {
    if (searchProvider.poets.isEmpty) {
      return _buildEmptyState('لم يتم العثور على شعراء', Icons.person_off);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: searchProvider.poets.length,
      itemBuilder: (context, index) {
        final poet = searchProvider.poets[index];
        return FadeInUp(
          delay: Duration(milliseconds: 50 * index),
          duration: const Duration(milliseconds: 400),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: context.cardSurfaceColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [context.cardShadow],
              border: Border.all(
                color: context.borderSubtleColor,
                width: 1,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: UserAvatar(
                radius: 30,
                imageRef: poet.getValidAvatarUrl(),
                name: poet.name,
                userId: poet.id,
              ),
              title: Text(
                poet.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: context.primaryText,
                  fontFamily: 'Cairo',
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          size: 14,
                          color: context.secondaryText),
                      const SizedBox(width: 4),
                      Text(
                        poet.country,
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              context.secondaryText,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatNumber(poet.followersCount)} متابع • ${poet.poemsCount} قصيدة',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.secondaryText,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
              onTap: () {
                HapticFeedback.lightImpact();
                if (canOpenProfile(poet.id)) {
                  openProfile(context, poet.id);
                }
              },
            ),
          ),
        );
      },
    );
  }

  int loadedRepliesEmpty(SearchProvider searchProvider) => searchProvider.poems
      .where((p) => _replyIds.contains(p.id))
      .length;

  /// يحمّل معرّفات القصائد الجوابية ضمن النتائج المحمّلة — استعلام واحد.
  void _scheduleReplyIdsLoad(List<dynamic> poems) {
    if (poems.isEmpty) {
      if (_replyIds.isNotEmpty || _replyIdsSignature != '') {
        // لا عمليات تحميل — فقط نظّف الإشارة
        _replyIds = {};
        _replyIdsSignature = '';
      }
      return;
    }
    final ids = poems.map((p) => p.id as String).toList()..sort();
    final signature = ids.join(',');
    if (_replyIdsSignature == signature) return;
    _replyIdsSignature = signature;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final found = await PoetryMatchService.instance.replyIdsAmong(ids);
      if (!mounted) return;
      setState(() => _replyIds = found);
    });
  }

  Widget _buildRepliesOnlyChip(BuildContext context, int loadedReplies) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          FilterChip(
            label: Text('مجاريات فقط ($loadedReplies)'),
            avatar: const Icon(Icons.auto_awesome, size: 15),
            selected: _repliesOnly,
            onSelected: (v) => setState(() => _repliesOnly = v),
            selectedColor: context.brandContainerColor,
            labelStyle: TextStyle(
              fontSize: 12,
              color: _repliesOnly
                  ? context.onBrandContainerColor
                  : context.secondaryText,
            ),
          ),
          if (_repliesOnly) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'من النتائج المحمّلة فقط',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: context.secondaryText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPoemsList(
      BuildContext context, SearchProvider searchProvider) {
    _scheduleReplyIdsLoad(searchProvider.poems);
    final visible = _repliesOnly
        ? searchProvider.poems
            .where((p) => _replyIds.contains(p.id))
            .toList()
        : searchProvider.poems;
    if (searchProvider.poems.isEmpty) {
      return _buildEmptyState(
          'لم يتم العثور على قصائد', Icons.article_outlined);
    }
    if (_repliesOnly && visible.isEmpty) {
      return Column(
        children: [
          _buildRepliesOnlyChip(context, loadedRepliesEmpty(searchProvider)),
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لا توجد مجاريات ضمن النتائج المحمّلة — حمّل المزيد أو غيّر البحث',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final loadedReplies = searchProvider.poems
        .where((p) => _replyIds.contains(p.id))
        .length;
    final paginationCount =
        (!_repliesOnly && searchProvider.hasMorePoems) ? 1 : 0;

    return Column(
      children: [
        _buildRepliesOnlyChip(context, loadedReplies),
        Expanded(
          child: ListView.builder(
      controller: _poemsScrollController,
      padding: const EdgeInsets.all(16),
      itemCount: visible.length + paginationCount,
      itemBuilder: (context, index) {
        if (index == visible.length) {
          return Consumer<SearchProvider>(
            builder: (context, provider, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  if (provider.isLoadingMorePoems)
                    const CircularProgressIndicator.adaptive()
                  else
                    ElevatedButton.icon(
                      onPressed: () {
                        provider.loadMorePoems();
                      },
                      icon: const Icon(Icons.expand_more),
                      label: const Text('تحميل المزيد من القصائد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.brandTextColor,
                        foregroundColor: context.brandOnFilledColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }

        final poem = visible[index];
        final isReply = _replyIds.contains(poem.id);
        return FadeInUp(
          delay: Duration(milliseconds: (index * 60).clamp(0, 300)),
          duration: const Duration(milliseconds: 400),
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
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PoemDetailsScreen(poem: PoemModelSource(poem)),
                    ),
                  );
                },
                onAuthorTap: () => openProfile(context, poem.poetId),
              ),
            ],
          ),
        );
      },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: context.semanticColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: context.secondaryText,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              context.brandTextColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'جاري البحث...',
            style: TextStyle(
              fontSize: 16,
              color: context.secondaryText,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: context.errorColor),
          const SizedBox(height: 16),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: context.secondaryText,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<SearchProvider>().clearSearch();
              _searchController.clear();
            },
            child: const Text('حاول مرة أخرى', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: context.semanticColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            'لم يتم العثور على نتائج',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: context.primaryText,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'لم نعثر على نتائج لـ "$query"',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: context.secondaryText,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              context.read<SearchProvider>().clearSearch();
              _searchController.clear();
              _searchFocusNode.requestFocus();
            },
            icon: const Icon(Icons.edit_rounded),
            label: const Text('حاول بحث آخر',
                style: TextStyle(fontFamily: 'Cairo')),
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
