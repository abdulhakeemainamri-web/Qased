# واجهات البيانات وتدفقاتها — منظومة المتابعة v1

> التاريخ: 2026-12-28 · مرجع للمخططين/المراجعين: كل اسم هنا مطابق للكود الفعلي.

## 1) عقد المكونات (Repository-first)

### 1.1 SocialRepository (واجهة الشاشات)
```dart
Future<bool>   isFollowing(String followingId)
Future<int>    followersCount(String userId)      // => COUNT من SQLite (حقيقي محلي)
Future<int>    followingCount(String userId)     // => COUNT من SQLite
Future<void>   follow(String followingId)        // يرمي ArgumentError عند الذات
Future<void>   unfollow(String followingId)
Future<List<FollowListEntry>> fetchFollowersPage(String userId, {required int limit, required int offset, String query = ''})
Future<List<FollowListEntry>> fetchFollowingPage(String userId, {required int limit, required int offset, String query = ''})
Future<void>   refreshFollowState? — لا: isFollowing مباشرة
```
- لا تمر الشاشات بقاعدة البيانات ولا بقهوت السحابة مباشرة.

### 1.2 UsersRepository (ذو صلة)
```dart
Future<bool>   isUsernameTaken(String username, String selfId)   // محلي + سحابي best-effort
Future<List<UserModel>> discoverPoets({String sort = 'new' /* new|active */, String? school, int limit = 10, int offset = 0})
Future<List<UserModel>> searchUsers(String query, {int limit = 20})  // موجودة مسبقًا — اسم/بريد/username ilike
Future<void>   saveProfile(UserModel user)                            // الآن يحمل username
```

### 1.3 مصادر البيانات البعيدة (العقد الموسّع)
```dart
// RemoteFollowRow { followerId, followingId, createdAt, user: UserModel }
InteractionsRemoteDataSource.fetchFollowList({userId, direction('followers'|'following'), limit, offset, query})
UsersRemoteDataSource.findUserByUsername(String username)
UsersRemoteDataSource.listPoets({sort, limit, offset, school?})
```

## 2) تدفقات تفصيلية

### 2.1 المتابعة (offline-first)
```
FollowButton._toggle
  ├─ في الذاكرة: التبديل التفاؤلي + pending UI
  ├─ Repository.follow  (currentUserId مضبوط من AuthProvider)
  │    ├─ LOCAL: transaction → إن وُجد الصف: return (idempotent) → insert → enqueue('follow', create)
  │    └─ requestDrain → sync followHandler → REMOTE:
  │         upsert follows(ignoreDuplicates) → select('id')
  │         └─ إدراج فعلي فقط ⇒ bump_counter('user_following'/'user_followers', ±1)
  │              └─ TRIGGER follows_notify_insert ⇒ INSERT notifications (dedup بالفهرس الفريد)
  └─ فشل ⇒ ارتداد الحالة + رسالة خطأ موضعية على الزر نفسه
```

### 2.2 عرض القائمة (pull-merge)
```
FollowsScreen (Tab: المتابعون | المتابَعون)
  → Repository.fetch*Page
      ├─ online: remote.fetchFollowList  (1) users صغيرة عند query (or ilike ≤ 200 ids)
      │                            (2) follows صفحة eq + order(created_at desc) + range(offset, offset+limit-1)
      │                            (3) users inFilter(ids) → خريطة واحدة (لا N+1)
      │                            → upsertFollowsFromPull (users: لا يعلّل محلية معلّقة؛ follows: insert إن غابت)
      └─ local.fetch*Page: تجميع OFFSET + ترشيح LIKE محلي + ترطيب IN واحد + myFollowingAmong(مجھ me, ids)
```

### 2.3 إشعار المتابعة — مسار كامل
```
… (استمرارًا من 2.1 بعد المحفّز)
المستقبِل يفتح شاشة الإشعارات ⇒ notificationsRefresh():
  repo.refresh → remote.getNotifications → upsertFromPull (is_read من الخادم)
  └─ العرض: صورة المُرسِل تُرطَّب من SQLite إن وُجدت (وإلا أيقونة person_add) + التلوين brandText + النقر ⇒ openProfile(sender_id)
     ملاحظة أمانة: سحبهُ للمرسل من السحابة عند الفتح غير منفذ (لا N+1) — التحسين: دفعة users inFilter للمرسلين الناقصين (جولة قادمة).
  └─ mark-as-read محلي فقط (الموجود — علم read خادمي غير منفذ — انظر القيود)
```

### 2.4 النقر على الهوية (كل المواضع)
```
openProfile(context, userId)
  ├─ userId == المستخدم الحالي ⇒ ProfileScreen(userId: null)  // وضع المالك (تبويباته الثلاث)
  └─ غيره ⇒ ProfileScreen(userId: userId)                     // وضع الزائر (تبويب القصائد)
```

### 2.5 الاكتشاف والبحث
```
SearchScreen (الحالة الفارغة) ⇒ _loadDiscover ⇒ discoverPoets('new'|'active', school?)
  ├─ online: remote.listPoets (order created_at|poems_count desc, eq poet, eq is_deleted=false, range)
  │           + ترطيب users عبر upsertManyFromPull
  └─ offline: local getPoets (createdAt|poemsCount desc + LIKE poeticSchools)
البحث النشط: SearchProvider (debounce 300ms موجود قديمًا) — «الشعراء» من السحابة، «القصائد» من التدفق المحلي
```

## 3) العدادات — القواعد غير القابلة للكسر
1. المصدر الحقيقي محليًا: **COUNT** على `follows` — لا «قراءة عامود خادمي واقف» إلا كـ `max()` في البروفايل (الموجود سابقًا، موثق).
2. الخادم: أي ±1 يمر حصرًا عبر `bump_counter` بعد إدراج/حذف فعلي — لا من الواجهة، لا من مسار الهويّة.
3. عند فشل الـ Sync: لا يعاد حساب أو تعديل للعدادات محليًا (COUNT يعيد الحساب ذاتيًا).
4. `greatest(0, …)` + `CHECK >= 0` ⇒ لا انحراف سلبي.

## 4) الجلب والقراءات — الحد الأمثل
| العملية | القراءات |
|---|---|
| فتح القوائم | 3 استعلامات عبر الشبكة للصفحة الأولى (matches → page → users IN) + 2 محليًا |
| الصفحة التالية | 2 + محلي (users محفوظة) |
| حالة زر داخل صف | 1 محلي (myFollowingAmong batch) |
| البحث | نفس 3 مع or() — لا ANY/ALL شامل |

## 4.1) سجل التغذية الرئيسية (جديد — أُضيف ولم يُشغَّل)
| التبويب | المصدر (محلي SQLite) | القيد |
|---|---|---|
| الكل | `watchFeed(limit: 20)` | `isDeleted = 0`، الأحدث أولًا |
| عمودي / حر / نثري | `watchFeed(poemType: classical\|free\|prose)` | + `poemType = ?` |
| المفضلة | `watchSavedFeed(limit: 20)` | join `savedPoems.userId = auth`، ترتيب آخر حفظ |
| متابَعون | `watchFollowingFeed(limit: 20)` | join `follows.followerId = auth` + `isDeleted = 0` |

- كلها **Streams لحظية محلية** — لا شبكة، تعمل offline، تُبطل لحظيًا عند أي متابعة/إلغاء أو حفظ/إلغاء.
- «متابَعون»/«المفضلة»: `currentUserId == null` ⇒ `Stream.value(const [])` — الزوار يرون تبويبات فارغة ورسالة موجهة (زر «الكل» يبقى لعرض العام).
- «متابَعون» يعتمد محليًا على جدول `follows` — قبل استكمال المزامنة قد تبدو الخلاصة فارغة؛ سلوك local-first متوقع وليس خطأ.
- لا يُعيد بناء التيار في `build()` — يُستبدل عبر `setState` فقط (تفادي إغراق StreamBuilder).

## 5) قيود وتوثيق مسئول
- `reference_id` للإشعار = معرّف المرسِل (افتراضي follow) — النقر يفتح الملف. لأحداث like/comment: `reference_id = poem_id` (الموجود من السابق) — النقر يفتح `PoemDetailsScreen` (أُضيف في هذه الجولة).
- علم قراءة الإشعار سحابيًا غير موجود (`mark-as-read` محلي فقط) — موثّق كفجوة قديمة بلا إصلاح في هذه الجولة.
- pagination بـ Offset — النسخة الثانية: مؤشرات (cursor created_at + id).
