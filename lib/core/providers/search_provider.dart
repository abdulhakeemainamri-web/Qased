import 'package:flutter/material.dart';
import 'dart:async';
import '../models/user_model.dart';
import '../models/poem_model.dart';
import '../data/di/service_locator.dart';
import '../data/repositories/misc_repository.dart';
import '../data/repositories/poems_repository.dart';
import '../data/repositories/users_repository.dart';
import 'package:qased/core/services/app_logger.dart';

/// مزود البحث — Local-First:
/// - القصائد: بحث SQLite كتدفق (مباشر دون إنترنت) + سحب أفضل-جهد للسحابة
/// - الشعراء: مستودع المستخدمين (سحابة عند التوفر، محلي بديلًا)
/// - السجل: جدول search_history في SQLite (كان SharedPreferences)
class SearchProvider extends ChangeNotifier {
  SearchProvider({
    PoemsRepository? poems,
    UsersRepository? users,
    MiscRepository? misc,
  })  : _poemsRepo = poems ?? ServiceLocator.instance.poemsRepository,
        _usersRepo = users ?? ServiceLocator.instance.usersRepository,
        _miscRepo = misc ?? ServiceLocator.instance.miscRepository {
    _loadRecentSearches();
  }

  final PoemsRepository _poemsRepo;
  final UsersRepository _usersRepo;
  final MiscRepository _miscRepo;

  String _query = '';
  List<UserModel> _poets = [];
  List<PoemModel> _poems = [];
  List<String> _recentSearches = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<PoemModel>>? _poemStreamSubscription;

  bool _hasMorePoems = false;
  final bool _isLoadingMorePoems = false;

  Timer? _debounceTimer;
  static const int _maxRecentSearches = 10;
  static const int _debounceDelayMs = 300;

  String get query => _query;
  List<UserModel> get poets => _poets;
  List<PoemModel> get poems => _poems;
  List<String> get recentSearches => _recentSearches;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasResults => _poets.isNotEmpty || _poems.isNotEmpty;
  bool get isEmpty => _query.isEmpty;
  bool get hasMorePoems => _hasMorePoems;
  bool get isLoadingMorePoems => _isLoadingMorePoems;

  Future<void> _loadRecentSearches() async {
    try {
      _recentSearches =
          await _miscRepo.getSearchHistory(limit: _maxRecentSearches);
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error loading recent searches: $e');
    }
  }

  void updateQuery(String newQuery) {
    _query = newQuery;
    _error = null;

    if (newQuery.isEmpty) {
      _poets = [];
      _poems = [];
      _poemStreamSubscription?.cancel();
      _debounceTimer?.cancel();
      notifyListeners();
      return;
    }

    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      const Duration(milliseconds: _debounceDelayMs),
      () => _performSearch(newQuery),
    );
  }

  void _performSearch(String query) {
    final trimmed = query.trim();

    if (trimmed.isEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    _poemStreamSubscription?.cancel();

    // القصائد: تدفق بحث محلي (SQLite) — يعمل دون إنترنت، ويُحدَّث تلقائيًا
    _poemStreamSubscription = _poemsRepo.watchSearch(trimmed).listen(
      (poems) {
        _poems = poems;
        _hasMorePoems = false; // الفهرس المحلي يعيد النتائج كاملة (حد 50)
        _isLoading = false;
        notifyListeners();
        _saveRecentSearch(trimmed);
      },
      onError: (error) {
        AppLogger.info('⚠️ Search stream error: $error');
        _error = 'خطأ في البحث: $error';
        _isLoading = false;
        notifyListeners();
      },
    );

    // الشعراء: سحابة عند التوفر + بديل محلي (لا يعطل نتيجة القصائد)
    _usersRepo.searchUsers(trimmed).then((users) {
      if (_query.trim() != trimmed) return; // استعلام قديم
      _poets = users;
      _isLoading = false;
      notifyListeners();
    }).catchError((Object error) {
      AppLogger.info('⚠️ User search error: $error');
      _poets = [];
      _isLoading = false;
      notifyListeners();
    });
  }

  /// النتائج المحلية تُحمَّل كاملة دفعة واحدة — لا صفحات إضافية
  Future<void> loadMorePoems() async {
    if (_hasMorePoems) {
      _hasMorePoems = false;
      notifyListeners();
    }
  }

  Future<void> _saveRecentSearch(String term) async {
    if (term.isEmpty) return;

    try {
      // سجل البحث في SQLite (جدول search_history)
      await _miscRepo.addSearchQuery(term);
      _recentSearches =
          await _miscRepo.getSearchHistory(limit: _maxRecentSearches);
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error saving recent searches: $e');
    }
  }

  void searchFromRecent(String term) {
    _query = term;
    _performSearch(term);
  }

  Future<void> clearRecentSearches() async {
    try {
      _recentSearches.clear();
      await _miscRepo.clearSearchHistory();
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error clearing recent searches: $e');
    }
  }

  void clearSearch() {
    _query = '';
    _poets = [];
    _poems = [];
    _error = null;
    _debounceTimer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _poemStreamSubscription?.cancel();
    super.dispose();
  }
}
