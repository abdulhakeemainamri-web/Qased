# Qased — خريطة البيانات وتدقيق النظام (Phase 1: Audit)
**التاريخ:** 2026-12-19 | **الحالة:** ✅ مكتمل — قبل أي تعديل على الكود
**المشروع:** 83 ملف Dart ≈ 27,459 سطر | Flutter stable (sdk: ^3.6.1) | Firebase + Hive + SharedPreferences

---

## 1. نظرة عامة على دورة البيانات الحالية

```
الشاشات (features/*)
   │  ├── عبر Providers (auth, interactions, archive, search, settings…)
   │  └── ├── استدعاء مباشر لـ Services (5 ملفات —见 §5)
   ▼
Services (core/services/*)  ← FirestoreService / FirestoreStreams / InteractionsService /
   │                          PoetryArchiveService / NotificationService / AuthService…
   ├──────────────► Firebase Firestore (المصدر الوحيد للبيانات الحية)
   ├──────────────► Firebase Auth (الجلسة الحية)
   ├──────────────► Firebase Storage (الوسائط)
   ├──────────────► FCM (الإشعارات)
   │
   ├──► OfflineDataService ──► Hive box `qased_storage` (كاش 24 ساعة + طوابير pending)
   ├──► LocalStorageService ──► Hive box `qased_storage` + SharedPreferences
   └──► SessionService ───────► SharedPreferences (جلسة محلية)
```

**الخلاصة:** النظام اليوم **Cloud-First مع طبقة كاش**: القراءة تأتي من Firestore (Streams) مع كاش احتياطي، والكتابة تذهب إلى Firestore مباشرة، وطوابير `pending_*` صغيرة (likes/saves/comments/settings) تُزامَن عند عودة الإنترنت عبر `SyncService`. لا توجد قاعدة بيانات محلية حقيقية.

---

## 2. خريطة مصادر البيانات لكل ميزة

| الميزة | الشاشة/المكوّن | Provider | الخدمة الفعلية | المصدر الحالي |
|---|---|---|---|---|
| تسجيل الدخول/الإنشاء | auth_screen | AuthProvider | AuthService + SessionService + MockAuthService⚠️ | Firebase Auth + SharedPreferences |
| الصفحة الرئيسية (Feed) | home_screen + widgets | — (است مباشر) | FirestoreService + FirestoreStreams | Firestore Stream + Hive كاش |
| إنشاء قصيدة (نص/صوت/فيديو) | create_poem_screen | — (است مباشر) | FirestoreService + StorageService + audio/video services | Firestore + Firebase Storage |
| تفاصيل القصيدة | poem_details_screen | InteractionsProvider | InteractionsService | Firestore |
| التعليقات | comments_screen | InteractionsProvider | InteractionsService | Firestore |
| الإعجابات/الحفظ/المشاركة/المشاهدات | advanced_interactions_widget | InteractionsProvider | InteractionsService + OfflineDataService | Firestore + طابور pending محلي |
| المتابعة | profile/... | — | FirestoreService.followUser | Firestore (مصفوفات داخل users) |
| الملف الشخصي | profile_screen | — (است مباشر) | FirestoreService + OfflineDataService | Firestore Stream + كاش |
| تعديل الملف الشخصي | edit_profile_screen | — (است مباشر) | FirestoreService + StorageService | Firestore + Storage |
| البحث | search_screen | SearchProvider | FirestoreStreams + LocalStorageService | Firestore Stream + سجل بحث في SharedPreferences |
| الإشعارات | notifications_screen | — | NotificationService (FCM + Firestore) | Firestore + FCM |
| الأرشيف الشعري (ملاحظات) | poetry_archive/* | PoetryArchiveProvider | PoetryArchiveService | Firestore `poetry_notes` |
| الإحصائيات | statistics_screen | PoetryArchiveProvider | PoetryArchiveService | Firestore |
| الإعدادات/الثيم | settings_screen + theme/settings providers | SettingsProvider/ThemeProvider | LocalStorageService + Firestore `users/{id}/settings` | Hive/SharedPreferences + Firestore |
| المزامنة | (خلفية) | SyncService | OfflineDataService → Firestore | طابور KV في Hive |

---

## 3. ملفات Firebase المباشرة (22 ملفًا)

**النواة (Services):**
`firebase_service.dart` · `firestore_service.dart` · `firestore_streams.dart` · `interactions_service.dart` · `auth_service.dart` · `mock_auth_service.dart` ⚠️ · `poetry_archive_service.dart` · `notification_service.dart` · `storage_service.dart` · `image_upload_service.dart` · `audio_upload_service.dart` · `video_service.dart` · `firestore_initialization_service.dart` ⚠️ (زرع بيانات نموذجية) · `firebase_config_validator.dart` · `firebase_options.dart` (نسخة مؤقتة) · `auth_error_handler.dart` · `error_handler.dart` · `logger_service.dart`

**استدعاء مباشر من الواجهات/الباقي:**
`main.dart` · `settings_screen.dart` · `settings_provider.dart` · `poetry_archive_provider.dart`

## 4. ملفات Hive / التخزين المحلي

| الملف | الاستخدام |
|---|---|
| `local_storage_service.dart` | **الملف الوحيد الذي يلمس Hive فعليًا** — صندوق واحد `qased_storage` (KV + كائنات) + SharedPreferences |
| `offline_data_service.dart` | كاش poems/users/comments (صلاحية 24 ساعة) + طوابير `pending_likes/saves/comments/settings` — فوق LocalStorageService |
| `session_service.dart` | جلسة المستخدم في SharedPreferences (بدون مزامنة) |
| `search_provider.dart` | سجل البحث `recent_searches` (StringList) |
| `theme_provider.dart` / `settings_provider.dart` | ثيم وإعدادات محلية |
| `main.dart` | استدعاء `LocalStorageService.initialize()` |

> ملاحظة: تطابق "hive" في ملفات الأرشيف كان **كاذبًا** (كلمة **archive** تحتوي hive) — لا يوجد استخدام Hive خارج `LocalStorageService`.

## 5. الشاشات التي تتصل بالخدمات مباشرة (تحتاج فصلًا وراء Repository)

1. `create_poem_screen.dart` ← FirestoreService, StorageService, audio/video services
2. `home_screen.dart` ← FirestoreService, FirestoreStreams
3. `poetry_archive/select_poem_screen.dart` ← FirestoreService
4. `profile/edit_profile_screen.dart` ← FirestoreService (+ رفع صور)
5. `profile/profile_screen.dart` ← FirestoreService, OfflineDataService

(بقيتها تمر عبر Providers — وهي النمط الصحيح.)

## 6. Collections الفعلية في Firestore

| Collection | عدد الاستخدامات | ملاحظات |
|---|---|---|
| `poems` | 51 | المصدر الأساسي للقصائد |
| `users` | 29 | + مصفوفات `following[]`/`followers[]` داخل المستند ⚠️ (بدون جدول follows) |
| `poetry_notes` | 24 | الأرشيف الشعري (ملاحظات) |
| `comments` | 9 | **Top-level** — بينما `firestore.rules` يتوقع `poems/{id}/comments` ⚠️ تعارض |
| `notifications` | 5 | فلترة `where userId ==` + limit 50 |
| `likes` | 4 | Top-level — والقواعد تتوقع `poems/{id}/likes` ⚠️ تعارض |
| `shares` / `views` / `saved_poems` | 3/2/3 | لكل مستخدم مستند فردي |
| `settings` | 3 | `users/{id}/settings/preferences` |
| `_health_check` | 1 | فحص صحة |

**Firebase Storage:** `profile_photos/{userId}/…`، صور/صوت/موسيقى/فيديو القصائد — رفع وحذف وتنزيل مع progress.

**Firebase Auth:** إنشاء/دخول/خروج/إعادة تعيين + `authStateChanges` — **مع fallback تلقائي إلى MockAuth عند خطأ شبكة** (`_useMockAuthInDevelopment = true`) ⚠️ خطر رئيسي.

## 7. الوظائف المبنية على Streams (Reactive)

`FirestoreStreams`: feed القصائد · قصائد شاعر · قصيدة · مستخدم · عدد إعجابات · عدد تعليقات · قائمة تعليقات · followers/following · isFollowing · feed المتابعين · بحث قصائد/مستخدمين · pagination (startAfterDocument)
此外: `authStateChanges` · `poetry_archive_service.streamUserNotes/streamNotesByCategory` · `getUserDataStream`
→ **المتطلبات للـ Local-First:** استبدال هذه Streams بـ Streams تفاعلية من Drift (`watch()`) مع الحفاظ على الواجهات نفسها.

## 8. حالة Offline / Sync الحالية

- **OfflineDataService:** كاش للقراءة (منتهي الصلاحية بعد 24 ساعة) + تسجيل pending likes/saves/comments/settings.
- **SyncService:** يستمع للت.connectivity → `syncAll()` يزامن الطوابير الأربع مع backoff أسّي (5 محاولات) — **لا يزامن إنشاء/تعديل/حذف القصائد ولا الأرشيف ولا المتابعة، لا يوجد conflict resolution، لا يوجد dedup حقيقي، لا يوجد جدول طوابير (كله KV).**
- **البيانات تُكتب محليًا فقط ككاش قراءة** — أي كتابة جديدة بدون إنترنت تفشل أو تُحفظ ضمن pending محدود.

## 9. المخاطر والثغرات (Risk Report)

| # | الخطر | الخطورة | ملاحظة |
|---|---|---|---|
| R1 | MockAuth fallback عند خطأ الشبكة — جلسة وهمية | 🔴 حرجة | يُمنع صراحةً في متطلبات المشروع |
| R2 | قواعد Firestore تسمح لأي مستخدم بتعديل/حذف أي قصيدة | 🔴 حرجة | `allow update/delete: if request.auth != null` |
| R3 | عدم تطابق مسارات البيانات مع القواعد (comments/likes top-level مقابل subcollections في القواعد) | 🟠 عالية | يوحي أن القواعد المنشورة ليست القواعد الفعلية المستخدمة |
| R4 | متابعة كمصفوفات داخل مستند المستخدم | 🟠 عالية | arrays غير محدودة + تعارضات كتابة متزامنة |
| R5 | عدّادات denormalized (likesCount…) تُحدَّث يدويًا | 🟠 عالية | انحراف مؤكد مع Offline |
| R6 | `FirestoreInitializationService` يزرع بيانات نموذجية عند فراغ القاعدة | 🟡 متوسطة | قد تصل للإنتاج |
| R7 | `firebase_options.dart` نسخة مؤقتة | 🟡 متوسطة | يتطلب flutterfire configure |
| R8 | لا يوجد Git (نسخ احتياطية) | 🟡 متوسطة | سيُعالَج فورًا كخطوة صفر |
| R9 | SyncService لا يغطي عمليات القصائد/الأرشيف | 🟡 متوسطة | سيعيد بناؤه كـ Sync Engine |
| R10 | لا يوجد drafts ولا search_history في DB (search في SharedPreferences فقط) | 🟢 منخفضة | جدولان جديدان حسب المتطلبات |
| R11 | أخطاء analyze سابقة (share_plus) + withOpacity deprecated | 🟢 منخفضة | موثّقة — لا تُصلَح إلا إن عرقلت التحويل |
| R12 | الذاكرة المتاحة في بيئة التنفيذ 1.9GB + لا يوجد Flutter SDK | 🟡 تشغيلية | تثبيت Flutter 3.27.x مطابق لـ sdk ^3.6.1 |

## 10. الملفات المُصنَّفة للتحويل إلى SQLite

**تحويل كامل (البيانات تصبح محلية أولًا):**
- `firestore_service.dart` / `firestore_streams.dart` → PoemsRepository + UsersRepository (local stream من Drift)
- `interactions_service.dart` → InteractionsRepository (likes/saves/shares/views/comments/follows)
- `poetry_archive_service.dart` → ArchiveRepository (poetry_notes + collections)
- `notification_service.dart` (طبقة التخزين المحلي فقط) → NotificationsRepository — **يبقى FCM للإرسال**
- `search_provider` (سجل البحث) → SearchRepository + جدول search_history
- `offline_data_service.dart` + `sync_service.dart` → **يستبدلان** بـ Sync Queue/Manager حقيقيين فوق SQLite
- `session_service.dart` → جدول `local_sessions` (فصل الجلسة المحلية عن السحابية)

**يبقى Firebase (مؤقتًا، خلف واجهة RemoteDataSource):**
- `auth_service.dart` (حتى Supabase Auth) — **مع إلغاء Mock fallback**
- `storage_service` + upload services (حتى Supabase Storage)
- `notification_service` (FCM — لا بديل محلي للإشعارات الدفعية)
- `firebase_service.dart` كـ connectivity/config مؤقت

**ملفات خارج البيانات (تبقى كما هي):** الثيم، الودجات المشتركة، مشغلو الوسائط، الشاشات (تُعدَّل فقط مصدر البيانات خلفها).
