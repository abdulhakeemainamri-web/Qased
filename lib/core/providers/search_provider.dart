import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../models/user_model.dart';
import '../models/poem_model.dart';
import '../services/firestore_streams.dart';
import '../services/local_storage_service.dart';
import '../services/offline_data_service.dart';
import 'package:qased/core/services/app_logger.dart';

class SearchProvider extends ChangeNotifier {
  late FirestoreStreams _firestoreStreams;
  late LocalStorageService _localStorage;
  late OfflineDataService _offlineDataService;
  
  String _query = '';
  List<UserModel> _poets = [];
  List<PoemModel> _poems = [];
  List<String> _recentSearches = [];
  bool _isLoading = false;
  String? _error;
  
  StreamSubscription<List<PoemModel>>? _poemStreamSubscription;
  StreamSubscription<List<UserModel>>? _userStreamSubscription;
  
  DocumentSnapshot? _lastPoemSnapshot;
  bool _hasMorePoems = true;
  bool _isLoadingMorePoems = false;
  
  Timer? _debounceTimer;
  final Map<String, dynamic> _cache = {};
  static const String _recentSearchesKey = 'recent_searches';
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

  SearchProvider() {
    _firestoreStreams = FirestoreStreams();
    _localStorage = LocalStorageService();
    _offlineDataService = OfflineDataService();
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    try {
      final searches = _localStorage.getStringList(_recentSearchesKey) ?? [];
      _recentSearches = searches;
      notifyListeners();
    } catch (e) {
      // ignore: avoid_print
      AppLogger.info('❌ Error loading recent searches: $e');
    }
  }

  void updateQuery(String newQuery) {
    _query = newQuery;
    _error = null;
    _lastPoemSnapshot = null;
    _hasMorePoems = true;
    
    if (newQuery.isEmpty) {
      _poets = [];
      _poems = [];
      _poemStreamSubscription?.cancel();
      _userStreamSubscription?.cancel();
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
    _userStreamSubscription?.cancel();

    _poemStreamSubscription = _firestoreStreams
        .searchPoemsStream(trimmed)
        .listen(
          (poems) {
            _poems = poems;
            _lastPoemSnapshot = null;
            _hasMorePoems = poems.length >= 20;
            _isLoading = false;
            notifyListeners();
            _saveRecentSearch(trimmed);
          },
          onError: (error) async {
            AppLogger.info('⚠️ Search stream error: $error');
            try {
              final cachedPoems = await _offlineDataService.getCachedPoems();
              _poems = cachedPoems
                  .where((p) => p.title.toLowerCase().contains(trimmed.toLowerCase()) ||
                               p.content.toLowerCase().contains(trimmed.toLowerCase()))
                  .toList();
              
              if (_poems.isNotEmpty) {
                _error = 'خطأ في البحث - عرض البيانات المحفوظة';
              } else {
                _error = 'خطأ في البحث: $error';
              }
            } catch (cacheError) {
              _error = 'خطأ في البحث: $error';
            }
            
            _isLoading = false;
            notifyListeners();
          },
        );

    _userStreamSubscription = _firestoreStreams
        .searchUsersStream(trimmed)
        .listen(
          (users) {
            _poets = users;
            _isLoading = false;
            notifyListeners();
          },
          onError: (error) async {
            AppLogger.info('⚠️ User search stream error: $error');
            try {
              final cachedUsers = await _offlineDataService.getCachedUsers();
              _poets = cachedUsers
                  .where((u) => u.name.toLowerCase().contains(trimmed.toLowerCase()))
                  .toList();
            } catch (cacheError) {
              _poets = [];
            }
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> loadMorePoems() async {
    if (!_hasMorePoems || _isLoadingMorePoems || _query.isEmpty) return;

    _isLoadingMorePoems = true;
    notifyListeners();

    try {
      final lastSnapshot = _lastPoemSnapshot ?? 
          await _firestoreStreams.getLastSearchPoemSnapshot(_query);
      
      if (lastSnapshot == null) {
        _hasMorePoems = false;
        _isLoadingMorePoems = false;
        notifyListeners();
        return;
      }

      final stream = _firestoreStreams.searchPoemsPaginated(
        _query,
        startAfter: lastSnapshot,
      );

      stream.listen(
        (newPoems) {
          if (newPoems.isEmpty) {
            _hasMorePoems = false;
          } else {
            _poems.addAll(newPoems);
            _lastPoemSnapshot = lastSnapshot;
            _hasMorePoems = newPoems.length >= 10;
          }
          _isLoadingMorePoems = false;
          notifyListeners();
        },
        onError: (error) {
          AppLogger.info('❌ Load more poems error: $error');
          _isLoadingMorePoems = false;
          notifyListeners();
        },
      );
    } catch (e) {
      AppLogger.info('❌ Load more poems error: $e');
      _isLoadingMorePoems = false;
      notifyListeners();
    }
  }

  Future<void> _saveRecentSearch(String term) async {
    if (term.isEmpty) return;
    
    _recentSearches.removeWhere((s) => s.toLowerCase() == term.toLowerCase());
    _recentSearches.insert(0, term);
    
    if (_recentSearches.length > _maxRecentSearches) {
      _recentSearches = _recentSearches.sublist(0, _maxRecentSearches);
    }

    try {
      await _localStorage.saveStringList(_recentSearchesKey, _recentSearches);
      notifyListeners();
    } catch (e) {
      // ignore: avoid_print
      AppLogger.info('❌ Error saving recent search: $e');
    }
  }

  void searchFromRecent(String term) {
    _query = term;
    _performSearch(term);
  }

  Future<void> clearRecentSearches() async {
    try {
      _recentSearches.clear();
      await _localStorage.remove(_recentSearchesKey);
      notifyListeners();
    } catch (e) {
      // ignore: avoid_print
      AppLogger.info('❌ Error clearing recent searches: $e');
    }
  }

  void clearCache() {
    _cache.clear();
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
    _userStreamSubscription?.cancel();
    super.dispose();
  }
}
