# ⚡ دليل الإصلاحات السريعة - أمثلة كود فورية

**الهدف**: تطبيق الإصلاحات في أقل وقت  
**المدة المتوقعة**: 5-7 أيام  
**مستوى الصعوبة**: متوسط

---

## 🔥 **الإصلاح الأول: استبدال الألوان الثابتة (الأولوية الأعلى)**

### المشكلة:
```dart
// ❌ يظهر أبيض في الليل = غير مرئي
color: Colors.white,
backgroundColor: Colors.grey[100],
```

### الحل السريع:

**الخطوة 1**: نسخ و لصق في `lib/core/widgets/theme_extensions.dart`:

```dart
import 'package:flutter/material.dart';

extension ThemeColorsExt on BuildContext {
  /// خلفية الشاشة الرئيسية
  Color get primaryBackground => Theme.of(this).colorScheme.surface;
  
  /// نص أساسي
  Color get primaryText => Theme.of(this).colorScheme.onSurface;
  
  /// نص ثانوي
  Color get secondaryText => Theme.of(this).colorScheme.onSurfaceVariant;
  
  /// خلفية البطاقة
  Color get cardBackground => Theme.of(this).colorScheme.surfaceContainer;
  
  /// خطوط فاصلة
  Color get dividerColor => Theme.of(this).colorScheme.outlineVariant;
  
  /// أيقونات
  Color get iconColor => Theme.of(this).colorScheme.onSurfaceVariant;
  
  /// brightness check
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
```

**الخطوة 2**: تحديث `home/widgets/poem_card.dart`:

```dart
// ❌ قبل:
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
  ),
)

// ✅ بعد:
Container(
  decoration: BoxDecoration(
    color: context.cardBackground,  // ✅ استخدم Extension
    borderRadius: BorderRadius.circular(16),
  ),
)
```

**الخطوة 3**: تحديث النصوص:

```dart
// ❌ قبل:
Text(
  'Author: ${authorName}',
  style: const TextStyle(color: Colors.black),
)

// ✅ بعد:
Text(
  'Author: ${authorName}',
  style: TextStyle(color: context.primaryText),  // ✅
)
```

### ✅ قائمة التحقق للمشاكل:

```
في PoemCard (lib/features/home/widgets/poem_card.dart):
[ ] استبدل Colors.white بـ context.cardBackground (5 أماكن)
[ ] استبدل Colors.black بـ context.primaryText (3 أماكن)
[ ] استبدل Colors.grey بـ context.secondaryText (2 أماكن)

في ProfileScreen (lib/features/profile/profile_screen.dart):
[ ] استبدل Colors.white (4 أماكن)
[ ] تحديث AppBar colors (2 أماكن)

في HomeScreen (lib/features/home/home_screen.dart):
[ ] تحديث الفلاتر (3 أماكن)
[ ] تحديث Headers (2 أماكن)

المجموع: ~22 استبدال
الوقت: 1-2 ساعة
```

---

## 🖼️ **الإصلاح الثاني: معالجة الصور مع Fallback**

### المشكلة:
```dart
// ❌ سيرمي exception إذا كان URL empty أو invalid
CircleAvatar(
  backgroundImage: NetworkImage(authorAvatar),
)
```

### الحل السريع:

**الخطوة 1**: إنشاء `lib/core/utils/image_helper.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageHelper {
  /// تحويل URL إلى ImageProvider آمنة
  static ImageProvider getImageProvider(String? url) {
    if (url == null || url.isEmpty) {
      return const AssetImage('assets/images/default_avatar.png');
    }
    
    // تحقق من صحة الـ URL
    if (!url.startsWith('http')) {
      return const AssetImage('assets/images/default_avatar.png');
    }
    
    // محاولة parsing الـ URL
    try {
      Uri.parse(url);
      return CachedNetworkImageProvider(url);
    } catch (_) {
      return const AssetImage('assets/images/default_avatar.png');
    }
  }
  
  /// بناء صورة شبكة آمنة مع fallback
  static Widget buildNetworkImage({
    required String? imageUrl,
    required double width,
    required double height,
    BoxFit fit = BoxFit.cover,
  }) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: const DecorationImage(
            image: AssetImage('assets/images/default_poem_image.png'),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Container(
        width: width,
        height: height,
        color: Colors.grey[300],
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          image: const DecorationImage(
            image: AssetImage('assets/images/default_poem_image.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
```

**الخطوة 2**: استخدام في `poem_card.dart`:

```dart
// ❌ قبل:
CircleAvatar(
  backgroundImage: NetworkImage(authorAvatar),
  radius: 20,
)

// ✅ بعد:
CircleAvatar(
  backgroundImage: ImageHelper.getImageProvider(authorAvatar),
  radius: 20,
  backgroundColor: AppColors.primaryGold,
)

// أو للصور الكبيرة:
ImageHelper.buildNetworkImage(
  imageUrl: poemImage,
  width: double.infinity,
  height: 200,
  fit: BoxFit.cover,
)
```

### ✅ قائمة الملفات التي تحتاج تحديث:

```
[ ] lib/features/home/widgets/poem_card.dart       (avatar + fallback)
[ ] lib/features/profile/profile_screen.dart       (profile image)
[ ] lib/features/poem_details/poem_details_screen.dart
[ ] lib/features/auth/auth_screen.dart

المجموع: 4 ملفات
الوقت: 1-2 ساعة
```

---

## 📡 **الإصلاح الثالث: تحويل Home Screen من Future إلى Stream**

### المشكلة:
```dart
// ❌ يحمل البيانات مرة واحدة فقط
Future<List<PoemModel>> _loadPoems() async {
  _poems = await _firestoreService.getAllPoems();
}
```

### الحل السريع:

**الخطوة 1**: تحديث `home_screen.dart`:

```dart
// ❌ القديم (احذفه):
void _loadPoems() {
  // Future-based loading
}

// ✅ الجديد (أضفه):
@override
Widget build(BuildContext context) {
  return StreamBuilder<List<PoemModel>>(
    stream: _firestoreStreams.getAllPoemsStream(),
    builder: (context, snapshot) {
      // حالة التحميل
      if (snapshot.connectionState == ConnectionState.waiting && 
          !snapshot.hasData) {
        return _buildLoadingState();
      }

      // حالة الخطأ
      if (snapshot.hasError) {
        return _buildErrorState(snapshot.error.toString(), () {
          // retry button action
        });
      }

      // لا توجد بيانات
      final poems = snapshot.data ?? [];
      if (poems.isEmpty) {
        return _buildEmptyState();
      }

      // عرض البيانات
      return _buildPoemsList(poems);
    },
  );
}

// دالة مساعدة للـ Offline Fallback:
Stream<List<PoemModel>> _getPoemsWithFallback() {
  return _firestoreStreams
      .getAllPoemsStream()
      .asyncMap((poems) async {
        // احفظ في Local Cache
        await _offlineData.cachePoems(poems);
        return poems;
      })
      .onErrorResume((error, stackTrace) async* {
        // في حالة الخطأ، استخدم Cache
        print('⚠️ Stream error: $error, using cached data');
        final cached = await _offlineData.getCachedPoems();
        yield cached;
      });
}
```

### ✅ الفوائد:

```
قبل (Future):
❌ بيانات قديمة عند عودة الشاشة
❌ لا يكتشف التحديثات الحية
❌ تحميل بطيء

بعد (Stream):
✅ تحديثات حية
✅ بيانات طازجة دائماً
✅ أداء أفضل
```

---

## 🔄 **الإصلاح الرابع: نظام Local Sync (الأهم)**

### المشكلة:
```
عندما يفقد الإنترنت:
❌ الإعجابات لا تُحفظ
❌ التعليقات تُفقد
❌ التحديثات لا تُرسل بعد عودة الاتصال
```

### الحل السريع:

**الخطوة 1**: إنشاء `lib/core/models/pending_action.dart`:

```dart
import 'package:uuid/uuid.dart';

class PendingAction {
  final String id;
  final String type; // 'like', 'unlike', 'comment', 'follow', 'update_profile'
  final Map<String, dynamic> data;
  final DateTime createdAt;
  bool processed = false;

  PendingAction({
    String? id,
    required this.type,
    required this.data,
    DateTime? createdAt,
  }) : 
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now();

  /// تحويل إلى JSON للتخزين
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'data': data,
      'createdAt': createdAt.toIso8601String(),
      'processed': processed,
    };
  }

  /// إنشاء من JSON
  factory PendingAction.fromJson(Map<String, dynamic> json) {
    return PendingAction(
      id: json['id'] as String,
      type: json['type'] as String,
      data: json['data'] as Map<String, dynamic>,
      createdAt: DateTime.parse(json['createdAt'] as String),
    )..processed = json['processed'] as bool? ?? false;
  }
}
```

**الخطوة 2**: إنشاء `lib/core/services/local_sync_service.dart`:

```dart
import 'package:uuid/uuid.dart';
import '../models/pending_action.dart';
import 'local_storage_service.dart';
import 'firestore_service.dart';
import 'connectivity_service.dart';

class LocalSyncService {
  static final LocalSyncService _instance = LocalSyncService._internal();

  factory LocalSyncService() {
    return _instance;
  }

  LocalSyncService._internal();

  static const String _pendingKey = 'pending_actions_queue';
  final _storage = LocalStorageService();
  final _firestore = FirestoreService();
  final _connectivity = ConnectivityService();
  
  bool _isSyncing = false;

  /// حفظ إجراء معلق
  Future<void> savePendingAction(
    String type,
    Map<String, dynamic> data,
  ) async {
    final action = PendingAction(
      type: type,
      data: data,
    );

    final actions = _getPendingActions();
    actions.add(action);

    await _storage.saveJson(_pendingKey, 
      actions.map((a) => a.toJson()).toList()
    );

    print('💾 Pending action saved: ${action.type}');
    
    // حاول المزامنة فوراً إذا كان متصلاً
    if (await _connectivity.checkConnectivity()) {
      processPendingActions();
    }
  }

  /// الحصول على جميع الإجراءات المعلقة
  List<PendingAction> _getPendingActions() {
    try {
      final json = _storage.getJson(_pendingKey);
      if (json == null) return [];
      
      return (json as List?)
          ?.map((item) => PendingAction.fromJson(item as Map<String, dynamic>))
          .toList() ?? [];
    } catch (e) {
      print('⚠️ Error reading pending actions: $e');
      return [];
    }
  }

  /// معالجة جميع الإجراءات المعلقة
  Future<void> processPendingActions() async {
    if (_isSyncing) return;
    
    _isSyncing = true;
    final actions = _getPendingActions();
    
    if (actions.isEmpty) {
      _isSyncing = false;
      return;
    }

    print('🔄 Processing ${actions.length} pending actions...');

    for (final action in actions) {
      if (action.processed) continue;

      try {
        // معالجة حسب نوع الإجراء
        switch (action.type) {
          case 'like':
            await _firestore.likePoem(
              action.data['poemId'] as String,
              action.data['userId'] as String,
            );
            break;
            
          case 'unlike':
            await _firestore.unlikePoem(
              action.data['poemId'] as String,
              action.data['userId'] as String,
            );
            break;
            
          case 'comment':
            await _firestore.addCommentToPoem(
              action.data['poemId'] as String,
              action.data['comment'] as Map<String, dynamic>,
            );
            break;
            
          case 'follow':
            await _firestore.followUser(
              action.data['currentUserId'] as String,
              action.data['targetUserId'] as String,
            );
            break;
        }

        // وضّع علامة على الإجراء كمعالج
        action.processed = true;
        await _updatePendingAction(action);

        print('✅ Processed: ${action.type}');
      } catch (e) {
        print('❌ Failed to process ${action.type}: $e');
        // استمر في محاولة الإجراءات الأخرى
      }
    }

    // احذف الإجراءات المعالجة
    await _removePendingActions(
      actions.where((a) => a.processed).toList()
    );

    _isSyncing = false;
    print('✅ Sync completed');
  }

  /// تحديث إجراء معلق
  Future<void> _updatePendingAction(PendingAction action) async {
    final actions = _getPendingActions();
    final index = actions.indexWhere((a) => a.id == action.id);
    if (index != -1) {
      actions[index] = action;
      await _storage.saveJson(_pendingKey, 
        actions.map((a) => a.toJson()).toList()
      );
    }
  }

  /// حذف إجراءات معينة
  Future<void> _removePendingActions(List<PendingAction> actionsToRemove) async {
    final actions = _getPendingActions();
    actions.removeWhere(
      (a) => actionsToRemove.any((r) => r.id == a.id)
    );
    await _storage.saveJson(_pendingKey, 
      actions.map((a) => a.toJson()).toList()
    );
  }

  /// عدد الإجراءات المعلقة
  int getPendingCount() {
    return _getPendingActions().length;
  }

  /// حذف جميع الإجراءات المعلقة (للاختبار فقط)
  Future<void> clearPendingActions() async {
    await _storage.remove(_pendingKey);
  }
}
```

**الخطوة 3**: استخدام في `interactions_service.dart`:

```dart
// ✅ إضافة في likePoem:
Future<void> likePoem(String poemId, String userId) async {
  try {
    final isOnline = await _connectivity.checkConnectivity();
    
    if (!isOnline) {
      // احفظ كإجراء معلق
      await _syncService.savePendingAction('like', {
        'poemId': poemId,
        'userId': userId,
      });
      return;
    }

    // حاول الإرسال
    await _firestore.likePoem(poemId, userId);
  } catch (e) {
    // حفظ كإجراء معلق عند الفشل
    await _syncService.savePendingAction('like', {
      'poemId': poemId,
      'userId': userId,
    });
    rethrow;
  }
}
```

**الخطوة 4**: تشغيل Sync عند عودة الاتصال في `main.dart`:

```dart
// أضف في main() function:
ConnectivityService().onConnectivityChanged.listen((result) {
  if (result != ConnectivityResult.none) {
    print('✅ Connection restored, syncing pending actions...');
    LocalSyncService().processPendingActions();
  }
});
```

---

## 🔌 **الإصلاح الخامس: Offline Indicator Banner**

### المشكلة:
```
المستخدم لا يعرف أنه بدون إنترنت!
```

### الحل السريع:

**إنشاء `lib/core/widgets/offline_banner.dart`**:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connectivity_provider.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityProvider>(
      builder: (context, connectivity, _) {
        if (connectivity.isOnline) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.amber[700],
          child: Row(
            children: [
              const Icon(
                Icons.wifi_off,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'بدون اتصال إنترنت',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'سيتم حفظ البيانات محلياً والمزامنة عند عودة الاتصال',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
```

**الاستخدام في كل شاشة**:

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Column(
      children: [
        const OfflineBanner(),  // ✅ أضف هنا
        Expanded(
          child: // باقي المحتوى
        ),
      ],
    ),
  );
}
```

---

## 📋 **خطة التطبيق الأسبوعية**

### **اليوم 1 (الإثنين):**
```
[ ] إنشاء theme_extensions.dart
[ ] استبدال الألوان في PoemCard
[ ] اختبار Light و Dark modes
الوقت: 3 ساعات
```

### **اليوم 2 (الثلاثاء):**
```
[ ] إنشاء image_helper.dart
[ ] تحديث الصور في جميع الشاشات
[ ] إنشاء default images (if missing)
الوقت: 3 ساعات
```

### **اليوم 3 (الأربعاء):**
```
[ ] تحويل Home Screen إلى Stream
[ ] اختبار التحديثات الحية
[ ] اختبار الـ Offline fallback
الوقت: 3 ساعات
```

### **اليوم 4-5 (الخميس والجمعة):**
```
[ ] إنشاء pending_action.dart
[ ] إنشاء local_sync_service.dart
[ ] تحديث interactions_service.dart
[ ] إضافة OfflineBanner
الوقت: 6 ساعات
```

### **المجموع**: 15 ساعة عمل = يومين كاملين

---

## ✨ **قبل وبعد**

### قبل الإصلاحات:
```
❌ الوضع الليلي مكسور (نصوص غير مرئية)
❌ الصور تسقط عند الفشل
❌ بدون تحديثات حية
❌ الإجراءات تُفقد عند فقدان الاتصال
❌ المستخدم لا يعرف إنه بدون إنترنت
```

### بعد الإصلاحات:
```
✅ الوضع الليلي يعمل تماماً
✅ الصور لها fallback آمن
✅ تحديثات حية عبر Streams
✅ الإجراءات تُحفظ وتُرسل لاحقاً
✅ banner واضح للإنترنت
```

---

**تم إعداد هذا الدليل بعناية فائقة**  
**كل الأمثلة جاهزة للنسخ واللصق!** ✅
