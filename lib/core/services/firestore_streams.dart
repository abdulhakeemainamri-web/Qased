import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/poem_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'offline_data_service.dart';
import 'logger_service.dart';

class FirestoreStreams {
  static final FirestoreStreams _instance = FirestoreStreams._internal();

  factory FirestoreStreams() {
    return _instance;
  }

  FirestoreStreams._internal();

  final FirebaseFirestore _firestore = FirebaseService().firestore;
  final OfflineDataService _offlineData = OfflineDataService();
  final LoggerService _logger = LoggerService();

  Stream<List<PoemModel>> getAllPoemsStream({int limit = 20}) {
    try {
      return _firestore
          .collection('poems')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        _logger.info('Poems stream updated: ${snapshot.docs.length} poems');
        final poems = snapshot.docs
            .map((doc) {
              try {
                return PoemModel.fromJson(doc.data());
              } catch (e) {
                _logger.warning('Error parsing poem ${doc.id}: $e');
                return null;
              }
            })
            .whereType<PoemModel>()
            .toList();
        
        if (poems.isNotEmpty) {
          _offlineData.cachePoems(poems);
        }
        
        return poems;
      }).handleError((error) async {
        _logger.warning('Poems stream error: $error, using cached data');
        final cached = await _offlineData.getCachedPoems();
        return cached.isNotEmpty ? cached : const <PoemModel>[];
      });
    } catch (e) {
      _logger.error('Error creating poems stream: $e');
      return _getCachedPoemsStream();
    }
  }
  
  Stream<List<PoemModel>> _getCachedPoemsStream() async* {
    final cached = await _offlineData.getCachedPoems();
    yield cached;
  }

  /// Stream قصائد شاعر معين (مع المزامنة الحية)
  Stream<List<PoemModel>> getPoetPoemsStream(String poetId, {int limit = 20}) {
    try {
      return _firestore
          .collection('poems')
          .where('poetId', isEqualTo: poetId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        _logger.info('Poet poems stream updated: ${snapshot.docs.length} poems');
        return snapshot.docs
            .map((doc) => PoemModel.fromJson(doc.data()))
            .toList();
      }).handleError((error) {
        _logger.error('Poet poems stream error: $error');
        return const <PoemModel>[];
      });
    } catch (e) {
      _logger.error('Error creating poet poems stream: $e');
      return Stream.value(const <PoemModel>[]);
    }
  }

  /// Stream قصيدة واحدة (مع المزامنة الحية)
  Stream<PoemModel?> getPoemStream(String poemId) {
    try {
      return _firestore.collection('poems').doc(poemId).snapshots().map((doc) {
        if (doc.exists) {
          _logger.info('Poem stream updated: $poemId');
          return PoemModel.fromJson(doc.data()!);
        }
        return null;
      }).handleError((error) {
        _logger.error('Poem stream error: $error');
        return null;
      });
    } catch (e) {
      _logger.error('Error creating poem stream: $e');
      return Stream.value(null);
    }
  }

  // ==================== المستخدمون (Users Streams) ====================

  /// Stream بيانات مستخدم واحد (مع المزامنة الحية)
  Stream<UserModel?> getUserStream(String userId) {
    try {
      return _firestore.collection('users').doc(userId).snapshots().map((doc) {
        if (doc.exists) {
          _logger.info('User stream updated: $userId');
          return UserModel.fromJson(doc.data()!);
        }
        return null;
      }).handleError((error) {
        _logger.error('User stream error: $error');
        return null;
      });
    } catch (e) {
      _logger.error('Error creating user stream: $e');
      return Stream.value(null);
    }
  }

  /// Stream عدد الإعجابات للقصيدة (مع المزامنة الحية)
  Stream<int> getPoemLikesStream(String poemId) {
    try {
      return _firestore.collection('poems').doc(poemId).snapshots().map((doc) {
        if (doc.exists) {
          final likesCount = (doc.data()?['likesCount'] as int?) ?? 0;
          _logger.info('Likes stream updated for $poemId: $likesCount');
          return likesCount;
        }
        return 0;
      }).handleError((error) {
        _logger.error('Likes stream error: $error');
        return 0;
      });
    } catch (e) {
      _logger.error('Error creating likes stream: $e');
      return Stream.value(0);
    }
  }

  /// Stream عدد التعليقات للقصيدة (مع المزامنة الحية)
  Stream<int> getPoemCommentsCountStream(String poemId) {
    try {
      return _firestore.collection('poems').doc(poemId).snapshots().map((doc) {
        if (doc.exists) {
          final comments = (doc.data()?['comments'] as List?) ?? [];
          _logger.info(
              'Comments count stream updated for $poemId: ${comments.length}');
          return comments.length;
        }
        return 0;
      }).handleError((error) {
        _logger.error('Comments count stream error: $error');
        return 0;
      });
    } catch (e) {
      _logger.error('Error creating comments count stream: $e');
      return Stream.value(0);
    }
  }

  /// Stream تعليقات القصيدة (مع المزامنة الحية)
  Stream<List<Map<String, dynamic>>> getPoemCommentsStream(String poemId) {
    try {
      return _firestore.collection('poems').doc(poemId).snapshots().map((doc) {
        if (doc.exists) {
          final comments = (doc.data()?['comments'] as List?) ?? [];
          _logger.info('Comments stream updated for $poemId: ${comments.length}');
          return comments.cast<Map<String, dynamic>>();
        }
        return const <Map<String, dynamic>>[];
      }).handleError((error) {
        _logger.error('Comments stream error: $error');
        return const <Map<String, dynamic>>[];
      });
    } catch (e) {
      _logger.error('Error creating comments stream: $e');
      return Stream.value(const <Map<String, dynamic>>[]);
    }
  }

  // ==================== المتابعات (Follows Streams) ====================

  /// Stream متابعي المستخدم (مع المزامنة الحية)
  Stream<List<String>> getUserFollowersStream(String userId) {
    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .snapshots()
          .map((doc) {
        if (doc.exists) {
          final followers = doc.data()?['followers'];

          if (followers == null) return const <String>[];

          if (followers is List<String>) {
            return followers;
          } else if (followers is List<dynamic>) {
            return followers.whereType<String>().toList();
          }

          _logger.warning('Unexpected followers type: ${followers.runtimeType}');
          return const <String>[];
        }
        return const <String>[];
      }).handleError((error) {
        _logger.error('Followers stream error: $error');
        return const <String>[];
      });
    } catch (e) {
      _logger.error('Error creating followers stream: $e');
      return Stream.value(const <String>[]);
    }
  }

  /// Stream المتابَعين للمستخدم (مع المزامنة الحية)
  Stream<List<String>> getUserFollowingStream(String userId) {
    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .snapshots()
          .map((doc) {
        if (doc.exists) {
          final following = doc.data()?['following'];

          if (following == null) return const <String>[];

          if (following is List<String>) {
            return following;
          } else if (following is List<dynamic>) {
            return following.whereType<String>().toList();
          }

          _logger.warning('Unexpected following type: ${following.runtimeType}');
          return const <String>[];
        }
        return const <String>[];
      }).handleError((error) {
        _logger.error('Following stream error: $error');
        return const <String>[];
      });
    } catch (e) {
      _logger.error('Error creating following stream: $e');
      return Stream.value(const <String>[]);
    }
  }

  /// Stream حالة المتابعة (هل يتابع المستخدم آخر)
  Stream<bool> isFollowingStream(String currentUserId, String targetUserId) {
    try {
      return _firestore
          .collection('users')
          .doc(currentUserId)
          .snapshots()
          .map((doc) {
        if (doc.exists) {
          final following = (doc.data()?['following'] as List?) ?? [];
          final isFollowing = following.contains(targetUserId);
          _logger.info('Following status stream updated: $isFollowing');
          return isFollowing;
        }
        return false;
      }).handleError((error) {
        _logger.error('Following status stream error: $error');
        return false;
      });
    } catch (e) {
      _logger.error('Error creating following status stream: $e');
      return Stream.value(false);
    }
  }

  /// Stream قصائد المتابَعين (الـ Feed)
  Stream<List<PoemModel>> getFollowingFeedStream(String currentUserId,
      {int limit = 20}) {
    try {
      return _firestore
          .collection('users')
          .doc(currentUserId)
          .snapshots()
          .asyncExpand((userDoc) {
        if (!userDoc.exists) return Stream.value(const <PoemModel>[]);

        final following = (userDoc.data()?['following'] as List?) ?? [];
        if (following.isEmpty) return Stream.value(const <PoemModel>[]);

        // Firestore limits whereIn to 10 items
        // TODO: Implement batching for more than 10 followed users
        final limitedFollowing = following.take(10).toList();
        if (following.length > 10) {
          _logger.warning('Following list too long (${following.length}), limiting to 10 for feed.');
        }

        return _firestore
            .collection('poems')
            .where('poetId', whereIn: limitedFollowing)
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .snapshots()
            .map((snapshot) {
          _logger.info(
              'Following feed stream updated: ${snapshot.docs.length} poems');
          final poems = snapshot.docs
              .map((doc) {
                try {
                  return PoemModel.fromJson(doc.data());
                } catch (e) {
                  _logger.warning('Error parsing following feed poem ${doc.id}: $e');
                  return null;
                }
              })
              .whereType<PoemModel>()
              .toList();
          return poems;
        });
      }).handleError((error) {
        _logger.error('Following feed stream error: $error');
        return const <PoemModel>[];
      });
    } catch (e) {
      _logger.error('Error creating following feed stream: $e');
      return Stream.value(const <PoemModel>[]);
    }
  }

  // ==================== البحث (Search Streams) ====================

  /// Stream البحث عن القصائد (بدون pagination)
  Stream<List<PoemModel>> searchPoemsStream(String query, {int limit = 20}) {
    if (query.trim().isEmpty) {
      return Stream.value(const <PoemModel>[]);
    }

    final trimmedQuery = query.trim().toLowerCase();

    try {
      return _firestore
          .collection('poems')
          .where('searchText', arrayContains: trimmedQuery)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        _logger.info('Search poems stream: ${snapshot.docs.length} results for "$query"');
        final poems = snapshot.docs
            .map((doc) {
              try {
                return PoemModel.fromJson(doc.data());
              } catch (e) {
                _logger.warning('Error parsing search poem ${doc.id}: $e');
                return null;
              }
            })
            .whereType<PoemModel>()
            .toList();
        
        if (poems.isNotEmpty) {
          _offlineData.cachePoems(poems);
        }
        
        return poems;
      }).handleError((error) async {
        _logger.warning('Search poems stream error: $error, using cached data');
        final cached = await _offlineData.getCachedPoems();
        final filtered = cached
            .where((p) => 
              p.title.toLowerCase().contains(trimmedQuery) ||
              p.content.toLowerCase().contains(trimmedQuery))
            .toList();
        return filtered;
      });
    } catch (e) {
      _logger.error('Error creating search poems stream: $e');
      return Stream.value(const <PoemModel>[]);
    }
  }

  /// Stream البحث عن المستخدمين
  Stream<List<UserModel>> searchUsersStream(String query, {int limit = 20}) {
    if (query.trim().isEmpty) {
      return Stream.value(const <UserModel>[]);
    }

    final trimmedQuery = query.trim().toLowerCase();

    try {
      return _firestore
          .collection('users')
          .where('searchText', arrayContains: trimmedQuery)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        _logger.info('Search users stream: ${snapshot.docs.length} results for "$query"');
        final users = snapshot.docs
            .map((doc) {
              try {
                return UserModel.fromJson(doc.data());
              } catch (e) {
                _logger.warning('Error parsing search user ${doc.id}: $e');
                return null;
              }
            })
            .whereType<UserModel>()
            .toList();
        
        if (users.isNotEmpty) {
          _offlineData.cacheUsers(users);
        }
        
        return users;
      }).handleError((error) async {
        _logger.warning('Search users stream error: $error, using cached data');
        final cached = await _offlineData.getCachedUsers();
        final filtered = cached
            .where((u) => u.name.toLowerCase().contains(trimmedQuery))
            .toList();
        return filtered;
      });
    } catch (e) {
      _logger.error('Error creating search users stream: $e');
      return Stream.value(const <UserModel>[]);
    }
  }

  /// Stream البحث عن القصائد مع pagination
  Stream<List<PoemModel>> searchPoemsPaginated(
    String query, {
    DocumentSnapshot? startAfter,
    int limit = 10,
  }) {
    if (query.trim().isEmpty) {
      return Stream.value(const <PoemModel>[]);
    }

    final trimmedQuery = query.trim().toLowerCase();

    try {
      Query baseQuery = _firestore
          .collection('poems')
          .where('searchText', arrayContains: trimmedQuery)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (startAfter != null) {
        baseQuery = baseQuery.startAfterDocument(startAfter);
      }

      return baseQuery.snapshots().map((snapshot) {
        _logger.info('Search poems paginated: ${snapshot.docs.length} results');
        final poems = snapshot.docs
            .map((doc) {
              try {
                final data = doc.data() as Map<String, dynamic>?;
                if (data == null) {
                  _logger.warning('Document ${doc.id} has no data');
                  return null;
                }
                return PoemModel.fromJson(data);
              } catch (e) {
                _logger.warning('Error parsing paginated poem ${doc.id}: $e');
                return null;
              }
            })
            .whereType<PoemModel>()
            .toList();
        
        return poems;
      });
    } catch (e) {
      _logger.error('Error creating search poems paginated stream: $e');
      return Stream.value(const <PoemModel>[]);
    }
  }

  /// جلب آخر DocumentSnapshot من نتائج البحث
  Future<DocumentSnapshot?> getLastSearchPoemSnapshot(
    String query, {
    int limit = 10,
  }) async {
    if (query.trim().isEmpty) return null;

    try {
      final trimmedQuery = query.trim().toLowerCase();
      final snapshot = await _firestore
          .collection('poems')
          .where('searchText', arrayContains: trimmedQuery)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
    } catch (e) {
      _logger.error('Get last search snapshot error: $e');
      return null;
    }
  }
}
