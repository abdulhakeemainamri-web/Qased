# معمارية منظومة المتابعة والملفات الشخصية — «قاصد»

> التاريخ: 2026-12-28 · الفرع: `arena/662d2c86-qased` · يعتمد على `FOLLOW_SYSTEM_AUDIT.md`.
> **القاعدة: نفس مكدس المشروع الحالي — لا Firebase ولا حزم جديدة.**

## 1) طبقات النظام ومسؤولياتها

```
┌────────────────────────────────────────────────────────────┐
│  UI (شاشات)                                                │
│  ProfileScreen · FollowsScreen · FollowButton · SearchScreen│
│  CommentsScreen · PoemDetailsScreen · NotificationsScreen  │
│  HomeScreen · AppDrawer · EditProfileScreen                │
└──────────────┬─────────────────────────────────────────────┘
               │ userId الثابت فقط — لا أسماء نصية
┌──────────────▼─────────────────────────────────────────────┐
│  مكوّن التنقل المركزي: openProfile(BuildContext, userId)    │
│  (lib/core/navigation/profile_navigation.dart)             │
└──────────────┬─────────────────────────────────────────────┘
┌──────────────▼─────────────────────────────────────────────┐
│  Repositories (واجهة الشركات)                              │
│  SocialRepository · UsersRepository                         │
└──────┬───────────────────────────────┬─────────────────────┘
       │ محلّي أولًا                    │ عبر الإنترنت
┌──────▼───────────────┐     ┌──────────▼─────────────────────┐
│ Local (Drift/SQLite) │     │ Supabase                        │
│ follows · users      │     │ follows · users · notifications │
│ notifications        │     │ RLS + RPC bump_counter + Trigger│
└──────┬───────────────┘     └──────────▲─────────────────────┘
       │ طابور SyncQueue                │
       └─────── sync_handlers ──────────┘
```

## 2) قرارات باستبدال البرومبت الأصلي

| مفهوم البرومبت | البديل الفعلي المعتمد | السبب |
|---|---|---|
| Firestore doc per follow | `follows` في SQLite + PostgreSQL بقيد زوج فريد | مكدس المشروع |
| Cloud Function «onFollow» | Trigger `follows_notify_insert` (`20261228000007`) | لا إدارة وظائف خارجية |
| Firestore rules | RLS + `bump_counter` SECURITY DEFINER + قيد CHECK جديد | مكدس المشروع |
| FCM push | إشعارات in-app server-authored + سحب عند الفتح؛ لا FCM متاح | لا FCM؛ قرار موثق |
| «Denormalized counters» | عدادات في `users` تُحدّث **فقط** عبر `bump_counter` بعد إدراج/حذف فعلي | كان موجودًا — أُبْقِيَ |
| Firestore queries | `range()` + `inFilter()` في PostgREST + `COUNT/LIMIT/OFFSET` محليًا | حد القراءات |

## 3) تدفقات البيانات

### 3.1 إنشاء متابعة (offline-capable)
```
FollowButton._toggle
 → socialRepository.follow(target)      // currentUserId يُضبط من AuthProvider
 → SocialLocalDataSource.follow         // معاملة: تحقق exists → insert → enqueue('follow', create)
 → requestDrain()                       // يفشل بصمت محليًا، ينجح لاحقًا
 → (عند توفر الشبكة) followHandler → interactions.follow()
 → upsert follows (ignoreDuplicates) → إن كان إدراجًا فعليًا: bump user_following/+1
 → Trigger follows_notify_insert       // خادمي: ينشئ إشعارًا للمستقبِل مع dedup بالفهرس الفريد
 → العميل يسحب الإشعار لاحقًا (notifications refresh)
```

### 3.2 إلغاء متابعة
```
FollowButton._toggle
 → Repository.unfollow → Local.unfollow: يحذف إن وُجد؛ صف محذوف فعلي ⇒ enqueue('delete')
 → sync: remote.unfollow → delete ... select('id') → bump -1 فقط عند حذف فعلي
```

### 3.3 قوائم المتابعين/المتابَعين (pull-merge)
```
FollowsScreen → Repository.fetchFollowersPage/fetchFollowingPage(userId, page)
 → (online) remote.fetchFollowList: و1) or(ilike) على users عند query، و2) follows eq order range،
   و3) users inFilter ترطيب دفعة واحدة — بلا N+1
 → local.upsertFollowsFromPull: ترطيب users (لا يعلّل محلية معلّقة) + follows insert إن غاب
 → local.fetchFollowersPage: COUNT/hydration محلي مع حالة followedByMe للمستخدم الحالي
```

### 3.4 البحث والاكتشاف
```
بحث: debounce 300ms (SearchProvider — موجود) + UsersRemote.searchUsers (name/email/username ilike)
     → نتائج الشاعر تنقر → openProfile (صُحّح)
اكتشف الشعراء: discoverPoets(sort: 'new'|'active', school: ?) → remote listPoets → upsertManyFromPull
     → محلي getPoets (تعمل دون اتصال) → UI: تبويبا «حديثو الانضمام/الأنشط» + حقل ترشيح المدرسة
```

## 4) مكوّن الهوية المركزي

- `openProfile(BuildContext, String userId)` — المعرّف الثابت فقط؛ الضغط على معرّف المستخدم الحالي يفتح `ProfileScreen(userId: null)` (مالك)؛ لغيره `ProfileScreen(userId: id)` (زائر).
- كل مواضع النقر على الهوية صارت تستدعيه: التغذية (بطاقتا)، تفاصل القصيدة (الكاتب+أسماء المعلقين)، التعليقات (أفاتار+اسم)، الإشعارات (follow→المرسِل؛ like/comment/mention/share→القصيدة)، البحث (نتيجة الشاعر + بطاقة القصيدة)، البروفايل (PostCard)، البروفايل كمالك (زر المشاركة)، القائمة الجانبية (أفاتار المالك).
- **دعم الحسابات المحذوفة/غير المتاحة**: `refreshUser` لا يسحب المحذوف؛ `ProfileScreen` يعرض حالة خطأ/فراغ احترافية بدل الانهيار؛ القائمة تعرض صف «مستخدم قاصد» بشارة «بيانات الحساب غير متاحة دون إنترنت» عند غياب الهوية محليًا — **لا أسماء وهمية**.

## 5) قرارات مؤجلة متعمدة (ليست سهوًا)

| البند | القرار | المتطلب المسبق |
|---|---|---|
| حساب خاص + طلبات متابعة | غير منفذ — عام فقط الآن | قرار منتج + UX للطلبات + RLS `follow_requests` |
| البلوك/إلغاء البلوك/إزالة متابع/إبلاغ | غير منفذ | مخطط `blocks`/`reports` + سياسات + شاشة إعدادات الخصوصية |
| إشعارات فورية (push) | غير ممكنة بدون خدمة خارجية | اعتماد FCM أو خدمة موصلات — خارج هذا النطاق المعماري |
| مزامنة خلفية دورية للعلاقات | غير منفذة | عامل خلفي/WorkManager — تغيير معماري أكبر |
| cursor pagination | غير منفذ (Offset مستخدم) | ترقية عقد API — الإصدار الثاني |

## 6) الملفات المنشأة/المعدلة (الملخص الفني)
- **جديد**: `lib/core/models/follow_list_entry.dart`، `lib/core/navigation/profile_navigation.dart`، `lib/features/social/screens/follows_screen.dart`، `lib/features/social/widgets/follow_button.dart`، `test/data/follow_system_test.dart`، `supabase/migrations/20261228000007_*.sql`.
- **معدّل**: social_local/social_repository (القوائم + الذات + unfollow hardening + pull)، remote_data_sources + supabase_remote (RemoteFollowRow/fetchFollowList/findUserByUsername/listPoets)، users_repository (isUsernameTaken/discoverPoets)، users_local (getPoets)، user_model + entity_mappers + supabase_row_mappers (username)، auth_provider/auth_service (username)، profile/home/search/poem_details/comments/notifications/edit_profile/app_drawer (الربط المركزي والأزرار)، test FakeCloud.
