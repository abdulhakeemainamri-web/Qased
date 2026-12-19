import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import 'package:qased/core/services/app_logger.dart';

class FirestoreInitializationService {
  static final FirestoreInitializationService _instance =
      FirestoreInitializationService._internal();

  factory FirestoreInitializationService() {
    return _instance;
  }

  FirestoreInitializationService._internal();

  final FirebaseFirestore _firestore = FirebaseService().firestore;

  /// إضافة قصائد نموذجية للاختبار
  Future<void> initializeSamplePoems() async {
    try {
      final poemsCollection = _firestore.collection('poems');
      final snapshot = await poemsCollection.limit(1).get();

      if (snapshot.docs.isNotEmpty) {
        AppLogger.info('✅ Poems collection already has data');
        return;
      }

      AppLogger.info('📝 Adding sample poems to Firestore...');

      final samplePoems = [
        <String, dynamic>{
          'id': 'poem_1',
          'poetId': 'poet_1',
          'poetName': 'أحمد شوقي',
          'poetImage': 'https://i.pravatar.cc/150?img=1',
          'title': 'يا ليل الصبر',
          'content': 'يا ليل الصبر أيفاق الكرى\nلك الحمد، كم منيت بطول',
          'poemType': 'classical',
          'tags': ['عتاب', 'حنين', 'وفاء'],
          'createdAt': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
          'likesCount': 125,
          'commentsCount': 18,
          'sharesCount': 42,
          'viewsCount': 450,
        },
        <String, dynamic>{
          'id': 'poem_2',
          'poetId': 'poet_2',
          'poetName': 'نازك الملائكة',
          'poetImage': 'https://i.pravatar.cc/150?img=2',
          'title': 'الصرخة',
          'content': 'أنا لا أملك الخيال\nأنا أملك الحقيقة المرّة',
          'poemType': 'free',
          'tags': ['حداثة', 'ثورة', 'صراخ'],
          'createdAt': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          'likesCount': 89,
          'commentsCount': 12,
          'sharesCount': 28,
          'viewsCount': 320,
        },
        <String, dynamic>{
          'id': 'poem_3',
          'poetId': 'poet_3',
          'poetName': 'الجواهري',
          'poetImage': 'https://i.pravatar.cc/150?img=3',
          'title': 'أمتي',
          'content': 'أمتي، ألم تري أن الليل\nأطال على جبينك ظلماته',
          'poemType': 'classical',
          'tags': ['وطنية', 'حزن', 'أمل'],
          'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          'likesCount': 234,
          'commentsCount': 25,
          'sharesCount': 67,
          'viewsCount': 580,
        },
        <String, dynamic>{
          'id': 'poem_4',
          'poetId': 'poet_4',
          'poetName': 'سميح القاسم',
          'poetImage': 'https://i.pravatar.cc/150?img=4',
          'title': 'الأرض تتذكر أحبابها',
          'content': 'الأرض تتذكر أحبابها\nفي كل فصل من الفصول',
          'poemType': 'free',
          'tags': ['طبيعة', 'حب', 'ذاكرة'],
          'createdAt': DateTime.now().toIso8601String(),
          'likesCount': 156,
          'commentsCount': 21,
          'sharesCount': 35,
          'viewsCount': 410,
        },
      ];

      for (final poem in samplePoems) {
        await poemsCollection.doc(poem['id']).set(poem);
      }

      AppLogger.info('✅ Sample poems added successfully');
    } catch (e) {
      AppLogger.info('❌ Error initializing sample poems: $e');
    }
  }

  /// التحقق من وجود المستخدم وإنشاء حساب نموذجي إذا لم يكن موجوداً
  Future<void> initializeSampleUsers() async {
    try {
      final usersCollection = _firestore.collection('users');
      final snapshot = await usersCollection.limit(1).get();

      if (snapshot.docs.isNotEmpty) {
        AppLogger.info('✅ Users collection already has data');
        return;
      }

      AppLogger.info('📝 Adding sample users to Firestore...');

      final sampleUsers = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'poet_1',
          'name': 'أحمد شوقي',
          'email': 'ahmed@example.com',
          'bio': 'شاعر وكاتب مصري',
          'profileImage': 'https://i.pravatar.cc/150?img=1',
          'followers': ['poet_2', 'poet_3'],
          'following': ['poet_2'],
          'poemsCount': 15,
          'followersCount': 2,
        },
        <String, dynamic>{
          'id': 'poet_2',
          'name': 'نازك الملائكة',
          'email': 'nazik@example.com',
          'bio': 'شاعرة عراقية حديثة',
          'profileImage': 'https://i.pravatar.cc/150?img=2',
          'followers': ['poet_1'],
          'following': ['poet_1', 'poet_3'],
          'poemsCount': 12,
          'followersCount': 1,
        },
        <String, dynamic>{
          'id': 'poet_3',
          'name': 'الجواهري',
          'email': 'jawahiri@example.com',
          'bio': 'شاعر عراقي ملتزم',
          'profileImage': 'https://i.pravatar.cc/150?img=3',
          'followers': ['poet_1'],
          'following': [],
          'poemsCount': 20,
          'followersCount': 1,
        },
        <String, dynamic>{
          'id': 'poet_4',
          'name': 'سميح القاسم',
          'email': 'samih@example.com',
          'bio': 'شاعر فلسطيني حديث',
          'profileImage': 'https://i.pravatar.cc/150?img=4',
          'followers': [],
          'following': [],
          'poemsCount': 18,
          'followersCount': 0,
        },
      ];

      for (final user in sampleUsers) {
        await usersCollection.doc(user['id'] as String).set(user);
      }

      AppLogger.info('✅ Sample users added successfully');
    } catch (e) {
      AppLogger.info('❌ Error initializing sample users: $e');
    }
  }

  /// تهيئة كاملة لـ Firestore بالبيانات النموذجية
  Future<void> initializeFirestore() async {
    try {
      AppLogger.info('🚀 Starting Firestore initialization...');
      await initializeSampleUsers();
      await initializeSamplePoems();
      AppLogger.info('✅ Firestore initialization completed');
    } catch (e) {
      AppLogger.info('❌ Error during Firestore initialization: $e');
    }
  }
}
