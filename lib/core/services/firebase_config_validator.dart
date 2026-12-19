import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import 'package:qased/core/services/app_logger.dart';

class FirebaseConfigValidator {
  static final FirebaseConfigValidator _instance =
      FirebaseConfigValidator._internal();

  factory FirebaseConfigValidator() => _instance;

  FirebaseConfigValidator._internal();

  final _firestore = FirebaseService().firestore;
  final _storage = FirebaseService().storage;

  Future<Map<String, dynamic>> validateConfiguration() async {
    final results = <String, dynamic>{};

    results['firestore_connection'] = await _checkFirestoreConnection();
    results['storage_bucket'] = await _checkStorageBucket();
    results['firestore_permissions'] = await _checkFirestorePermissions();
    results['storage_permissions'] = await _checkStoragePermissions();

    return results;
  }

  Future<bool> _checkFirestoreConnection() async {
    try {
      await _firestore
          .collection('_health_check')
          .doc('test')
          .get(
            GetOptions(source: Source.serverAndCache),
          )
          .timeout(const Duration(seconds: 5));
      AppLogger.info('✅ Firestore connection: OK');
      return true;
    } catch (e) {
      AppLogger.info('❌ Firestore connection: FAILED - $e');
      return false;
    }
  }

  Future<bool> _checkStorageBucket() async {
    try {
      final bucket = _storage.bucket;
      AppLogger.info('✅ Storage bucket: $bucket');
      return true;
    } catch (e) {
      AppLogger.info('❌ Storage bucket: FAILED - $e');
      return false;
    }
  }

  Future<bool> _checkFirestorePermissions() async {
    try {
      await _firestore
          .collection('poems')
          .limit(1)
          .get(
            GetOptions(source: Source.serverAndCache),
          )
          .timeout(const Duration(seconds: 5));
      AppLogger.info('✅ Firestore read permissions: OK');
      return true;
    } catch (e) {
      AppLogger.info('❌ Firestore read permissions: FAILED - $e');
      if (e.toString().contains('PERMISSION_DENIED')) {
        AppLogger.info(
            '⚠️ Update Firestore rules to allow read access to poems collection');
      }
      return false;
    }
  }

  Future<bool> _checkStoragePermissions() async {
    try {
      final ref = _storage.ref('test_write_permission.txt');
      await ref.putString('test').timeout(const Duration(seconds: 5));
      await ref.delete();
      AppLogger.info('✅ Storage write permissions: OK');
      return true;
    } catch (e) {
      AppLogger.info('❌ Storage write permissions: FAILED - $e');
      if (e.toString().contains('PERMISSION_DENIED')) {
        AppLogger.info('⚠️ Update Firebase Storage rules to allow write access');
      }
      return false;
    }
  }

  static String getFirestoreRulesTemplate() {
    return '''
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow read/write for signed-in users
    match /poems/{poemId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == resource.data.poetId;
      
      // Likes subcollection
      match /likes/{userId} {
        allow read: if request.auth != null;
        allow write: if request.auth.uid == userId;
        allow delete: if request.auth.uid == userId;
      }
      
      // Comments subcollection
      match /comments/{commentId} {
        allow read: if request.auth != null;
        allow write: if request.auth != null;
        allow delete: if request.auth.uid == resource.data.userId || request.auth.uid == root.get(/databases/\${database}/documents/poems/\${poemId}).data.poetId;
      }
      
      // Shares subcollection
      match /shares/{shareId} {
        allow read: if request.auth != null;
        allow write: if request.auth.uid == root.get(/databases/\${database}/documents/shares/\${shareId}).data.userId;
      }
      
      // Views subcollection
      match /views/{viewId} {
        allow read: if request.auth != null;
        allow write: if request.auth != null;
      }
    }
    
    // Users
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Interactions
    match /interactions/{poemId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
''';
  }

  static String getStorageRulesTemplate() {
    return '''
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile photos
    match /users/{userId}/profile/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId && request.resource.size < 5 * 1024 * 1024;
      allow delete: if request.auth.uid == userId;
    }
    
    // Poem images
    match /poems/{poemId}/images/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.resource.size < 10 * 1024 * 1024;
      allow delete: if request.auth != null;
    }
    
    // Profile photos (alternative path)
    match /profile_photos/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId && request.resource.size < 5 * 1024 * 1024;
      allow delete: if request.auth.uid == userId;
    }
    
    // Videos
    match /poems/{poemId}/videos/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.resource.size < 100 * 1024 * 1024;
      allow delete: if request.auth != null;
    }
  }
}
''';
  }
}
