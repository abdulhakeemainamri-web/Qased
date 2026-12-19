import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/local_storage_service.dart';
import '../services/firebase_service.dart';
import '../services/offline_data_service.dart';
import '../services/connectivity_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// نموذج بيانات الإعدادات
class SettingsModel {
  final bool isDarkMode;
  final bool notificationsComments;
  final bool notificationsLikes;
  final bool notificationsFollows;
  final bool isProfilePublic;
  final bool showEmail;

  SettingsModel({
    this.isDarkMode = false,
    this.notificationsComments = true,
    this.notificationsLikes = true,
    this.notificationsFollows = true,
    this.isProfilePublic = true,
    this.showEmail = false,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      isDarkMode: json['isDarkMode'] as bool? ?? false,
      notificationsComments: json['notificationsComments'] as bool? ?? true,
      notificationsLikes: json['notificationsLikes'] as bool? ?? true,
      notificationsFollows: json['notificationsFollows'] as bool? ?? true,
      isProfilePublic: json['isProfilePublic'] as bool? ?? true,
      showEmail: json['showEmail'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'notificationsComments': notificationsComments,
      'notificationsLikes': notificationsLikes,
      'notificationsFollows': notificationsFollows,
      'isProfilePublic': isProfilePublic,
      'showEmail': showEmail,
    };
  }

  SettingsModel copyWith({
    bool? isDarkMode,
    bool? notificationsComments,
    bool? notificationsLikes,
    bool? notificationsFollows,
    bool? isProfilePublic,
    bool? showEmail,
  }) {
    return SettingsModel(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsComments: notificationsComments ?? this.notificationsComments,
      notificationsLikes: notificationsLikes ?? this.notificationsLikes,
      notificationsFollows: notificationsFollows ?? this.notificationsFollows,
      isProfilePublic: isProfilePublic ?? this.isProfilePublic,
      showEmail: showEmail ?? this.showEmail,
    );
  }
}

class SettingsProvider extends ChangeNotifier {
  late LocalStorageService _storageService;
  late FirebaseFirestore _firestore;
  late OfflineDataService _offlineData;
  late ConnectivityService _connectivity;

  SettingsModel _settings = SettingsModel();
  bool _isLoading = false;
  String? _userId;
  bool _isOnline = true;

  /// getters
  SettingsModel get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _settings.isDarkMode;
  bool get notificationsComments => _settings.notificationsComments;
  bool get notificationsLikes => _settings.notificationsLikes;
  bool get notificationsFollows => _settings.notificationsFollows;
  bool get isProfilePublic => _settings.isProfilePublic;
  bool get showEmail => _settings.showEmail;

  SettingsProvider() {
    _storageService = LocalStorageService();
    _firestore = FirebaseService().firestore;
    _offlineData = OfflineDataService();
    _connectivity = ConnectivityService();
    _initialize();
    _connectivity.startListening(_onConnectivityChanged);
  }
  
  void _onConnectivityChanged(bool isOnline) {
    _isOnline = isOnline;
    if (isOnline && _userId != null) {
      _syncPendingSettings();
    }
    notifyListeners();
  }

  /// تهيئة Provider وتحميل الإعدادات
  Future<void> _initialize() async {
    try {
      _isLoading = true;
      notifyListeners();

      // تحميل من التخزين المحلي أولاً (أسرع)
      await _loadLocalSettings();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error initializing settings: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحميل الإعدادات من التخزين المحلي
  Future<void> _loadLocalSettings() async {
    try {
      final isDark = _storageService.getBool('dark_mode', defaultValue: false) ?? false;
      final notifComments = _storageService.getBool('notif_comments', defaultValue: true) ?? true;
      final notifLikes = _storageService.getBool('notif_likes', defaultValue: true) ?? true;
      final notifFollows = _storageService.getBool('notif_follows', defaultValue: true) ?? true;
      final isPublic = _storageService.getBool('profile_public', defaultValue: true) ?? true;
      final showEmail = _storageService.getBool('show_email', defaultValue: false) ?? false;

      _settings = SettingsModel(
        isDarkMode: isDark,
        notificationsComments: notifComments,
        notificationsLikes: notifLikes,
        notificationsFollows: notifFollows,
        isProfilePublic: isPublic,
        showEmail: showEmail,
      );

      AppLogger.info('✅ Settings loaded from local storage');
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error loading local settings: $e');
    }
  }

  /// تحميل الإعدادات من Firebase
  Future<void> loadFirebaseSettings(String userId) async {
    try {
      _userId = userId;
      _isLoading = true;
      notifyListeners();

      final doc = await _firestore.collection('users').doc(userId).collection('settings').doc('preferences').get();

      if (doc.exists) {
        _settings = SettingsModel.fromJson(doc.data() as Map<String, dynamic>);
        AppLogger.info('✅ Settings loaded from Firebase');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('⚠️ Error loading Firebase settings: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setDarkMode(bool isDark) async {
    try {
      _settings = _settings.copyWith(isDarkMode: isDark);
      await _storageService.saveBool('dark_mode', isDark);
      
      if (_userId != null) {
        if (_isOnline) {
          await _saveToFirebase();
        } else {
          await _offlineData.recordPendingSettingsSync({'isDarkMode': isDark});
        }
      }

      notifyListeners();
      AppLogger.info('🌙 Dark mode updated: $isDark');
    } catch (e) {
      AppLogger.info('⚠️ Error setting dark mode: $e, recording offline');
      if (_userId != null) {
        await _offlineData.recordPendingSettingsSync({'isDarkMode': isDark});
      }
    }
  }

  /// تحديث إعدادات الإشعارات
  Future<void> setNotificationComments(bool value) async {
    try {
      _settings = _settings.copyWith(notificationsComments: value);
      await _storageService.saveBool('notif_comments', value);
      
      if (_userId != null) {
        await _saveToFirebase();
      }

      notifyListeners();
      AppLogger.info('💬 Comments notifications: $value');
    } catch (e) {
      AppLogger.info('❌ Error updating notifications: $e');
    }
  }

  Future<void> setNotificationLikes(bool value) async {
    try {
      _settings = _settings.copyWith(notificationsLikes: value);
      await _storageService.saveBool('notif_likes', value);
      
      if (_userId != null) {
        await _saveToFirebase();
      }

      notifyListeners();
      AppLogger.info('❤️ Likes notifications: $value');
    } catch (e) {
      AppLogger.info('❌ Error updating notifications: $e');
    }
  }

  Future<void> setNotificationFollows(bool value) async {
    try {
      _settings = _settings.copyWith(notificationsFollows: value);
      await _storageService.saveBool('notif_follows', value);
      
      if (_userId != null) {
        await _saveToFirebase();
      }

      notifyListeners();
      AppLogger.info('👥 Follows notifications: $value');
    } catch (e) {
      AppLogger.info('❌ Error updating notifications: $e');
    }
  }

  /// تحديث إعدادات الخصوصية
  Future<void> setProfilePublic(bool isPublic) async {
    try {
      _settings = _settings.copyWith(isProfilePublic: isPublic);
      await _storageService.saveBool('profile_public', isPublic);
      
      if (_userId != null) {
        await _saveToFirebase();
      }

      notifyListeners();
      AppLogger.info('👁️ Profile public: $isPublic');
    } catch (e) {
      AppLogger.info('❌ Error updating privacy: $e');
    }
  }

  Future<void> setShowEmail(bool show) async {
    try {
      _settings = _settings.copyWith(showEmail: show);
      await _storageService.saveBool('show_email', show);
      
      if (_userId != null) {
        await _saveToFirebase();
      }

      notifyListeners();
      AppLogger.info('📧 Show email: $show');
    } catch (e) {
      AppLogger.info('❌ Error updating email visibility: $e');
    }
  }

  Future<void> _saveToFirebase() async {
    try {
      if (_userId == null) return;

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('settings')
          .doc('preferences')
          .set(_settings.toJson(), SetOptions(merge: true));

      AppLogger.info('✅ Settings saved to Firebase');
    } catch (e) {
      AppLogger.info('❌ Error saving to Firebase: $e');
    }
  }
  
  Future<void> _syncPendingSettings() async {
    try {
      if (_userId == null) return;
      
      final pending = await _offlineData.getPendingSettings();
      if (pending.isEmpty) return;
      
      await _firestore
          .collection('users')
          .doc(_userId)
          .update(pending);
      
      await _offlineData.clearPendingSettings();
      AppLogger.info('✅ Synced pending settings');
    } catch (e) {
      AppLogger.info('⚠️ Error syncing pending settings: $e');
    }
  }

  /// إعادة تعيين الإعدادات إلى الافتراضية
  Future<void> resetSettings() async {
    try {
      _settings = SettingsModel();
      await _storageService.clearAll();
      
      if (_userId != null) {
        await _firestore
            .collection('users')
            .doc(_userId)
            .collection('settings')
            .doc('preferences')
            .delete();
      }

      notifyListeners();
      AppLogger.info('🔄 Settings reset to defaults');
    } catch (e) {
      AppLogger.info('❌ Error resetting settings: $e');
    }
  }
}
