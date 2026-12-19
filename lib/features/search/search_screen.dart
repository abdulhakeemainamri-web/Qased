import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/search_provider.dart';
import '../../core/providers/connectivity_provider.dart';
import '../home/widgets/poem_card.dart';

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _poemsScrollController = ScrollController();
    _searchFocusNode = FocusNode();
    
    _poemsScrollController.addListener(_onPoemsScroll);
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
    _searchFocusNode.dispose();
    _tabController.dispose();
    _poemsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                _buildSearchHeader(context, isDark),
                Expanded(
                  child: Consumer<SearchProvider>(
                    builder: (context, searchProvider, _) {
                      if (searchProvider.isEmpty) {
                        return _buildInitialState(context, searchProvider, isDark);
                      }
                      return _buildSearchResults(context, searchProvider, isDark);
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
        color: Colors.amber[700],
        child: Row(
          children: [
            const Icon(Icons.wifi_off, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'بدون اتصال - عرض النتائج المحفوظة',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontFamily: 'Cairo',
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

  Widget _buildSearchHeader(BuildContext context, bool isDark) {
    return FadeInDown(
      duration: const Duration(milliseconds: 400),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.goldGradient,
          boxShadow: [AppColors.cardShadow],
        ),
        child: Column(
          children: [
            _buildSearchField(isDark),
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
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (searchProvider.isLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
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

  Widget _buildSearchField(bool isDark) {
    return Consumer<SearchProvider>(
      builder: (context, searchProvider, _) {
        final hasQuery = searchProvider.query.isNotEmpty;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [AppColors.cardShadow],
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
              color: isDark ? Colors.white : Colors.black,
              fontFamily: 'Cairo',
            ),
            decoration: InputDecoration(
              hintText: 'ابحث عن شعراء أو قصائد...',
              hintStyle: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                fontFamily: 'Cairo',
              ),
              prefixIcon: Icon(
                Icons.search,
                color: AppColors.primaryGold,
                size: 20,
              ),
              suffixIcon: hasQuery
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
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
              fillColor: isDark ? const Color(0xFF2A2A3E) : Colors.white,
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
      BuildContext context, SearchProvider searchProvider, bool isDark) {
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
                      gradient: AppColors.poeticGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.search,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'ابحث عن شعراء وقصائد',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اكتشف عالم الشعر العربي',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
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
                      color: isDark ? Colors.white : AppColors.textDark,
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
                        color: AppColors.primaryGold,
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
                        isDark,
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 32),
          ],
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            duration: const Duration(milliseconds: 500),
            child: Text(
              'الاقتراحات الشهيرة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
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
                _buildSuggestionChip('أحمد شوقي', Icons.person, isDark),
                _buildSuggestionChip('نزار قباني', Icons.person, isDark),
                _buildSuggestionChip('محمود درويش', Icons.person, isDark),
                _buildSuggestionChip('شعر عمودي', Icons.category, isDark),
                _buildSuggestionChip('شعر حر', Icons.category, isDark),
                _buildSuggestionChip('غزل', Icons.favorite, isDark),
                _buildSuggestionChip('وطن', Icons.flag, isDark),
                _buildSuggestionChip('حب', Icons.favorite_border, isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearchChip(BuildContext context, String term,
      SearchProvider searchProvider, bool isDark) {
    return GestureDetector(
      onTap: () {
        _searchController.text = term;
        searchProvider.searchFromRecent(term);
        HapticFeedback.lightImpact();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF3A3A4E) : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF4A4A5E) : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              term,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[200] : Colors.grey[700],
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(
      String label, IconData icon, bool isDark) {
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
              color: isDark
                  ? const Color(0xFF3A3A4E).withValues(alpha: 0.5)
                  : AppColors.primaryGold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF4A4A5E)
                    : AppColors.primaryGold.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: AppColors.primaryGold,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primaryGold,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(BuildContext context, SearchProvider searchProvider,
      bool isDark) {
    if (searchProvider.error != null) {
      return _buildErrorState(context, searchProvider.error!, isDark);
    }

    if (searchProvider.isLoading) {
      return _buildLoadingState(isDark);
    }

    if (!searchProvider.hasResults) {
      return _buildNoResultsState(isDark, searchProvider.query);
    }

    return Column(
      children: [
        FadeInDown(
          duration: const Duration(milliseconds: 300),
          child: Container(
            color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primaryGold,
              unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey,
              indicatorColor: AppColors.primaryGold,
              indicatorWeight: 3,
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
                          color: AppColors.primaryGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${searchProvider.poets.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryGold,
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
                          color: AppColors.primaryGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${searchProvider.poems.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryGold,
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
              _buildPoetsList(context, searchProvider, isDark),
              _buildPoemsList(context, searchProvider, isDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPoetsList(BuildContext context, SearchProvider searchProvider,
      bool isDark) {
    if (searchProvider.poets.isEmpty) {
      return _buildEmptyState('لم يتم العثور على شعراء', Icons.person_off, isDark);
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
              color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [AppColors.cardShadow],
              border: Border.all(
                color: isDark
                    ? const Color(0xFF3A3A4E)
                    : Colors.transparent,
                width: 1,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                radius: 30,
                backgroundColor: isDark
                    ? const Color(0xFF3A3A4E)
                    : Colors.grey[200],
                backgroundImage: NetworkImage(poet.getValidAvatarUrl()),
              ),
              title: Text(
                poet.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDark ? Colors.white : Colors.black,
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
                          color: isDark ? Colors.grey[500] : Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        poet.country,
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              isDark ? Colors.grey[300] : Colors.grey[600],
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
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
              onTap: () {
                HapticFeedback.lightImpact();
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPoemsList(BuildContext context, SearchProvider searchProvider,
      bool isDark) {
    if (searchProvider.poems.isEmpty) {
      return _buildEmptyState(
          'لم يتم العثور على قصائد', Icons.article_outlined, isDark);
    }

    return ListView.builder(
      controller: _poemsScrollController,
      padding: const EdgeInsets.all(16),
      itemCount: searchProvider.poems.length + 
                 (searchProvider.hasMorePoems ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == searchProvider.poems.length) {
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
                        backgroundColor: AppColors.primaryGold,
                        foregroundColor: Colors.white,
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

        return FadeInUp(
          delay: Duration(milliseconds: 50 * index),
          duration: const Duration(milliseconds: 400),
          child: PoemCard(
            poem: searchProvider.poems[index],
            onTap: () {
              HapticFeedback.lightImpact();
            },
            onLike: () {},
            onComment: () {},
            onShare: () {},
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: isDark ? Colors.grey[500] : Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[300] : Colors.grey[600],
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.primaryGold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'جاري البحث...',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[300] : Colors.grey[600],
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[300] : Colors.grey[600],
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

  Widget _buildNoResultsState(bool isDark, String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'لم يتم العثور على نتائج',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
              fontFamily: 'Cairo',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'لم نعثر على نتائج لـ "$query"',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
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
