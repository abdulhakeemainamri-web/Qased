// هذا الملف سيتم توليده تلقائياً عند تشغيل: flutterfire configure
// للآن، هذه نسخة مؤقتة - ستحتاج تحديثها بقيمك الخاصة من Firebase Console

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return ios;
    }
    if (defaultTargetPlatform == TargetPlatform.windows) {
      return windows;
    }
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      return macos;
    }
    if (defaultTargetPlatform == TargetPlatform.linux) {
      return linux;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDOCAbC1234567890ABCDEFG', // سيتم استبدالها
    appId: '1:123456789:android:abcdefghijklmnop',
    messagingSenderId: '123456789',
    projectId: 'qased-project',
    storageBucket: 'qased-project.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDOCAbC1234567890ABCDEFG',
    appId: '1:123456789:ios:abcdefghijklmnop',
    messagingSenderId: '123456789',
    projectId: 'qased-project',
    storageBucket: 'qased-project.appspot.com',
    iosBundleId: 'com.qased.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDOCAbC1234567890ABCDEFG',
    appId: '1:123456789:windows:abcdefghijklmnop',
    messagingSenderId: '123456789',
    projectId: 'qased-project',
    storageBucket: 'qased-project.appspot.com',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDOCAbC1234567890ABCDEFG',
    appId: '1:123456789:macos:abcdefghijklmnop',
    messagingSenderId: '123456789',
    projectId: 'qased-project',
    storageBucket: 'qased-project.appspot.com',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyDOCAbC1234567890ABCDEFG',
    appId: '1:123456789:linux:abcdefghijklmnop',
    messagingSenderId: '123456789',
    projectId: 'qased-project',
    storageBucket: 'qased-project.appspot.com',
  );
}
