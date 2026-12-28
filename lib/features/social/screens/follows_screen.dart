import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/data/di/service_locator.dart';
import '../../../core/models/follow_list_entry.dart';
import '../../../core/navigation/profile_navigation.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_semantic_colors.dart';
import '../../../core/widgets/user_avatar.dart';
import '../widgets/follow_button.dart';

/// شاشة المتابعين والمتابَعين لحساب معيّن — تبويبان منفصلان.
/// Pagination + بحث محلي (LIKE على name/username) + حالات Loading/Empty/Error.
class FollowsScreen extends StatefulWidget {
  /// الحساب المُعروضة قائمتاه (null = غير متوقع — الشاشة تتطلب معرّفًا).
  final String userId;

  /// التبويب الابتدائي: 0 = المتابِعون، 1 = المتابَعون.
  final int initialTab;

  const FollowsScreen({super.key, required this.userId, this.initialTab = 0});

  @override
  State<FollowsScreen> createState() => _FollowsScreenState();
}

class _FollowsScreenState extends State<FollowsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final repo = ServiceLocator.instance.socialRepository;
    repo.currentUserId ??=
        context.read<AuthProvider>().currentUser?.id;
    _tabController = TabController(
        length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.primaryBackground,
      appBar: AppBar(
        backgroundColor: context.cardBackground,
        elevation: 0,
        title: const Text(
          'المتابعون والمتابَعون',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.brandTextColor,
          unselectedLabelColor: context.secondaryText,
          indicatorColor: context.brandTextColor,
          labelStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'المتابعون'),
            Tab(text: 'المتابَعون'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _FollowListView(
            userId: widget.userId,
            kind: _FollowListKind.followers,
          ),
          _FollowListView(
            userId: widget.userId,
            kind: _FollowListKind.following,
          ),
        ],
      ),
    );
  }
}

enum _FollowListKind { followers, following }

class _FollowListView extends StatefulWidget {
  final String userId;
  final _FollowListKind kind;

  const _FollowListView({required this.userId, required this.kind});

  @override
  State<_FollowListView> createState() => _FollowListViewState();
}

class _FollowListViewState extends State<_FollowListView>
    with AutomaticKeepAliveClientMixin {
  static const int _pageSize = 20;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<FollowListEntry> _entries = [];
  bool _initialLoading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  String _query = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.maxScrollExtent - pos.pixels <= 200) {
      _load();
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      setState(() => _query = value.trim());
      _load(reset: true);
    });
    setState(() {}); // لعكس زر المسح فورًا
  }

  Future<void> _load({bool reset = false}) async {
    if (_loadingMore) return;
    if (!reset) {
      if (!_hasMore || _initialLoading) return;
    }
    final offset = reset ? 0 : _entries.length;
    if (!reset) setState(() => _loadingMore = true);
    try {
      final repo = ServiceLocator.instance.socialRepository;
      repo.currentUserId ??=
          context.read<AuthProvider>().currentUser?.id;
      final page = widget.kind == _FollowListKind.followers
          ? await repo.fetchFollowersPage(
              widget.userId,
              limit: _pageSize,
              offset: offset,
              query: _query,
            )
          : await repo.fetchFollowingPage(
              widget.userId,
              limit: _pageSize,
              offset: offset,
              query: _query,
            );
      if (!mounted) return;
      setState(() {
        if (reset) {
          _entries = page;
          _error = null;
        } else {
          _entries = [..._entries, ...page];
        }
        _hasMore = page.length == _pageSize;
        _initialLoading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'تعذر تحميل القائمة — اسحب للمحاولة مجددًا';
        _initialLoading = false;
        _loadingMore = false;
        if (reset) _entries = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو اسم المستخدم…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'مسح',
                        onPressed: () {
                          _searchController.clear();
                          _onQueryChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: context.cardBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.borderSubtleColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: context.borderSubtleColor),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
              onChanged: _onQueryChanged,
            ),
          ),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_initialLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (_error != null) {
      return ListView(
        // قابل للسحب حتى مع الخطأ (RefreshIndicator)
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          Icon(Icons.cloud_off, size: 56, color: context.tertiaryText),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.secondaryText, fontFamily: 'Cairo'),
          ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton.icon(
              onPressed: () {
                setState(() => _initialLoading = true);
                _load(reset: true);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ),
        ],
      );
    }
    if (_entries.isEmpty) {
      final followingTab = widget.kind == _FollowListKind.following;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          Icon(
            followingTab ? Icons.person_search_outlined : Icons.group_outlined,
            size: 56,
            color: context.tertiaryText,
          ),
          const SizedBox(height: 16),
          Text(
            _query.isNotEmpty
                ? 'لا توجد نتائج مطابقة لـ «$_query»'
                : (followingTab
                    ? 'لا يتابع أحدًا بعد'
                    : 'لا يوجد متابعون بعد'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.secondaryText,
              fontFamily: 'Cairo',
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _query.isNotEmpty
                ? 'جرّب كلمة أخرى'
                : 'كن أول من يتابع — ستظهر العلاقات هنا فور إنشائها',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.tertiaryText,
              fontFamily: 'Cairo',
              fontSize: 13,
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: _entries.length + (_loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _entries.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator.adaptive()),
          );
        }
        return _FollowEntryTile(entry: _entries[index]);
      },
    );
  }
}

class _FollowEntryTile extends StatelessWidget {
  final FollowListEntry entry;

  const _FollowEntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: context.cardBackground,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.borderSubtleColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: GestureDetector(
          onTap: () => openProfile(context, entry.userId),
          child: UserAvatar(
            radius: 24,
            imageRef: entry.avatar,
            name: entry.displayName,
            userId: entry.userId,
          ),
        ),
        title: GestureDetector(
          onTap: () => openProfile(context, entry.userId),
          child: Text(
            entry.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (entry.username != null && entry.username!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                '@${entry.username}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.brandTextColor,
                  fontSize: 12,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
            if (entry.isUnknown) ...[
              const SizedBox(height: 2),
              Text(
                'بيانات الحساب غير متاحة دون إنترنت',
                style: TextStyle(
                  color: context.tertiaryText,
                  fontSize: 11,
                  fontFamily: 'Cairo',
                ),
              ),
            ] else if (entry.bio != null && entry.bio!.trim().isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                entry.bio!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.secondaryText,
                  fontSize: 12,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ],
        ),
        trailing: FollowButton(
          userId: entry.userId,
          initialFollowing: entry.followedByMe,
          compact: true,
          dense: true,
        ),
      ),
    );
  }
}
