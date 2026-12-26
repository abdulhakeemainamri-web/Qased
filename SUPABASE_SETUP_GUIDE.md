# دليل إعداد Supabase — قيد الاستعداد (Cloud-Ready)

> **حالة هذه الطبقة:** مخطط SQL + سياسات RLS + طبقة تكامل **بلا أي اتصال حقيقي**.
> التطبيق يعمل كاملًا من SQLite المحلية بدون إنترنت؛ التفعيل السحابي خطوة
> لاحقة تُنفَّذ وحدها بهذا الدليل دون تعديل الكود تقريبًا.
>
> ⚠️ **قاعدة ذهبية:** لا تُضع أي مفتاح (URL/anon/service) داخل مستودع الكود.
> القيم الحقيقية تمر عبر `--dart-define` أو متغيرات بيئة CI.

---

## 1) ما الذي جاهز بالفعل؟

| الملف | الوصف |
|---|---|
| `supabase/migrations/20261219000001_initial_schema.sql` | 21 جدولًا مطابقًا لمخطط SQLite (نفس الأسماء/القيود/الفهارس، UUID نصية مشتركة، توقيتات epoch ms) |
| `supabase/migrations/20261219000002_rls_policies.sql` | تفعيل RLS + سياسات الملكية لكل جدول |
| `supabase/migrations/20261219000003_bump_counter.sql` | RPC `bump_counter` لرفع العدّادات (SECURITY DEFINER + قائمة بيضاء) — يستدعيها التطبيق بعد الإدراج الفعلي فقط |
| `lib/core/config/supabase_config.dart` | قراءة الإعدادات من البيئة — فارغ افتراضيًا (لا اتصال قبل التفعيل) |
| `lib/core/data/datasources/remote/remote_data_sources.dart` | واجهات `RemoteDataSource` المجرّدة — تنفيذ Supabase يأتي خلفها لاحقًا |

**مستبعد عن السحابة عمدًا:**
- `local_sessions` — جلسات محلية على الجهاز فقط (وجود صفها ليس إثبات دخول).
- كلمات مرور — لا عمود لها في أي قاعدة (المصادقة عبر Supabase Auth).
- ملفات ثنائية — `poem_media` يخزّن مساراتًا وروابط فقط (الملفات في Storage).

---

## 2) إنشاء المشروع

1. أنشئ مشروعًا جديدًا على <https://supabase.com/dashboard> (خطة مجانية كافية للبدء).
2. احفظ بيانات الاتصال من **Project Settings → API** (لن تُنسخ إلى الكود الآن):
   - `Project URL` → سيُمرَّر لاحقًا كـ `SUPABASE_URL`
   - `anon public` key → سيُمرَّر كـ `SUPABASE_ANON_KEY`
   - `service_role` key → **يُحفظ في الخادم/CI فقط، لا يُستخدم في التطبيق أبدًا**

---

## 3) تشغيل المخطط (Migrations)

### الطريقة A — Supabase CLI (موصى بها)

```sh
# من جذر المشروع (بعد تهيئة supabase init مرة واحدة في مستودعك)
supabase db push
# أو تطبيق الملفات يدويًا:
supabase migration up
```

### الطريقة B — لصق يدوي في SQL Editor

1. من Dashboard: **SQL Editor** → `New query`.
2. الصق محتوى `20261219000001_initial_schema.sql` كاملاً → **Run**.
3. الصق محتوى `20261219000002_rls_policies.sql` → **Run**.
4. الصق محتوى `20261219000003_bump_counter.sql` → **Run** (دالة العدّادات).

**تحقق بعد التشغيل:**

```sql
-- يجب أن يعيد 21 جدولًا (بدون local_sessions)
select count(*) from pg_tables
where schemaname = 'public'
  and tablename not like 'pg_%'
  and tablename not like 'sql_%';

-- RLS مفعّل على كل جدول التطبيق؟
select relname, relrowsecurity from pg_class
where relnamespace = 'public'::regnamespace
  and relkind = 'r' and relname in ('users','poems','sync_queue');
-- المطلوب: relrowsecurity = t للجميع
```

---

## 4) إعداد المصادقة (Auth)

1. **Authentication → Providers** → فعّل `Email` (وGoogle إن رغبت).
2. **Authentication → URL Configuration**:
   - `Site URL` = رابط تطبيق الويب/إعادة التوجيه لديك.
   - أضف `Redirect URLs` اللازمة.
3. سياسة المستخدم في الجدول: التطبيق يُنشئ صف `users` بنفس `auth.uid()`
   (السياسة `users_insert_own` تسمح بذلك فقط).
4. **لا يوجد أي اعتماد محلي (local-only) يُعامل كدخول حقيقي:**
   الحالة الصريحة في التطبيق (`AuthStatus`) تفصل:
   `authenticated` (توكن صالح) / `localOnly` (بيانات محلية بلا جلسة سحابية) /
   `expired` / `guest` / `unauthenticated`.

---

## 5) التخزين (Storage) للوسائط

1. **Storage → New bucket**:
   - `poems-media` (خاص — للصور/الصوت/الفيديو).
2. سياسة ال_BUCKET (SQL):

```sql
create policy "poems-media owner rw" on storage.objects
  for all to authenticated
  using (bucket_id = 'poems-media'
         and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'poems-media'
              and (storage.foldername(name))[1] = auth.uid()::text);
```

3. التطبيق يرفع إلى `poems-media/{userId}/...` ثم يحفظ الرابط في
   `poem_media.remote_url` (إدارة الرفع محلية أصلًا في `MediaUploadManager`).

---

## 6) تفعيل التطبيق (لاحقًا — عند الالتزام)

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR-REAL-ANON-KEY
```

- `SupabaseConfig.isConfigured` تصبح `true` — وكل ما دونها يرفض الاتصال
  برسالة صريحة (`ensureConfigured`) — **لا اتصال صامت ولا محاولة وهمية**.
- في CI: ضع القيم في Secrets ولا تظهر في السجلات.

### خطة انتقال الخدمات ( Firebase → Supabase )

| الخدمة الحالية | البديل | الحالة |
|---|---|---|
| Firestore (`FirebasePoemsRemote` …) | `SupabasePoemsRemote` … فوق supabase_flutter (جداول القسم 1) + RPC `bump_counter` | ✅ **تم (S1)** — التوصيل في ServiceLocator خلف نفس الواجهات |
| Firebase Auth | Supabase Auth (نفس حالات `AuthStatus` + المسار المحلي `localOnly`) | ✅ **تم (S2)** |
| Firebase Storage | Supabase Storage (bucket القسم 5) — روابط موقّعة 10 سنوات | ✅ **تم (S3)** |
| **FCM** | إشعارات داخل التطبيق من جدول `notifications` (الشاشة موجودة) | ✅ **حُذف نهائيًا (S4)** — قرار صريح: لا بديل دفع خارجي |
| **حزم Firebase الستة + كل ملفاته** | — | ✅ **حُذفت بالكامل (S5)** — `pubspec.yaml` بلا أي firebase، وصفر استيرادات في `lib/` و`test/` |

> ملاحظة: `migration_log.source` يقبل `'firebase'` كتسمية **أنساب** للبيانات
> المُرحَّلة من النظام القديم — ذلك سجل تاريخي في المخطط وليس اعتمادًا.

**قواعد انتقال إلزامية:**
1. لا يُحذف أي تنفيذ Firebase قبل استبداله واجتياز الاختبارات (نفّذ الطرفين
   خلف نفس الواجهة واختر التنفيذ حسب `isConfigured`).
2. `RemoteDataSource` واجهات مشتركة — لا يتغيّر شيء في المستودعات أو الشاشات.
3. الترحيل قابل للاستئناف (`migration_log`) — أوقفه شئت وأعد تشغيله متى شئت.
4. بعد كل استبدال: شغّل كامل الاختبارات (`flutter test`) ثم فعّل في الإنتاج.

---

## 7) خريطة RLS (ملخص الملكية)

| الجدول | قراءة | كتابة |
|---|---|---|
| `users` | الجميع (ملفات عامة) | المالك (`id = auth.uid()`) |
| `poems` | العام غير المحذوف + الخاص لي | الشاعر (`poet_id`) |
| `poem_media` | مع القصيدة | مالك القصيدة |
| `comments` | على قصيدة منشورة / تعليقاتي | صاحب التعليق |
| `likes` `saved_poems` `shares` `views` `follows` | الجميع | صاحب الصف (المتابعة بصفتي أنا) |
| `notifications` | المستلم فقط | المستلم |
| `poetry_notes` `drafts` `collections` `search_history` `user_settings` | المالك | المالك |
| `collection_poems` | عبر المجموعة | عبر المجموعة |
| `sync_queue` | صاحب `user_id` | صاحب `user_id` |
| `sync_metadata` `sync_conflicts` `migration_log` | authenticated (حالة غير حساسة) | authenticated |

**الفجوات الموثقة عمداً (لمعالجتها عند التفعيل):**
- `sync_queue.user_id` قد يكون `NULL` لبعض عمليات القصائد في التطبيق الحالي —
  قبل التفعيل: ملؤه إلزاميًا في تنفيذ Supabase أو تشغيل الطابور بصلاحية
  service_role من خادمك (ليس من التطبيق).
- `sync_conflicts` بلا عمود مستخدم — إن احتجت ملكية أدق: أضف `user_id`
  وحدّث السياسة (الملف جاهز للتعديل).

---

## 8) قائمة تحقق قبل التفعيل

- [ ] المخططان شغّلا دون خطأ، وعدّ الجداول = 21.
- [ ] `relrowsecurity = t` على كل جدول.
- [ ] لا مفتاح واحد داخل المستودع (`git grep -iE "eyJ|supabase.co" ` → فارغ).
- [ ] Auth: تسجيل/خروج يعمل، و`AuthStatus` تعكس الحقيقة.
- [ ] Storage: رفع صورة ينجح ويظهر الرابط في `poem_media`.
- [ ] المزامنة: عملية `sync_queue` تصل للسحابة وتعود `done`.
- [ ] كامل الاختبارات خضراء: `flutter test`.
- [ ] نسخة احتياطية من قاعدة البيانات المحلية قبل أي ترحيل حقيقي.

---

## 9) استعادة/التراجع

- المخططات في Git — أي تغيير يمر عبر ملف migration جديد (لا تعديل ملفات
  منشورة بعد النشر).
- قبل أي نقل بيانات حقيقي: انسخ ملف `qased.db` (النسخ الاحتياطي أولًا —
  قاعدة مستمرة في المواصفة).
- RLS لا يُعطَّل أبدًا؛ أي استثناء مؤقت يمر عبر سياسة محددة لا بتعطيل الحماية.
