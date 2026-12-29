# PROFILE_IMAGE_MANAGEMENT_REPORT.md — دورة حياة الصورة الشخصية

## 1. المشكلة الجذرية (قبل الإصلاح) — بالأولوية

| # | الخلل | الدليل قبل الإصلاح | الأثر |
|---|---|---|---|
| P0-1 | **ملف مشترك `profile/avatar.jpg` ثابت لكل المستخدمين مع `x-upsert`** | `uploadProfilePhoto` تجاهل `userId` تمامًا | كل رفع يستولي على صورة الجميع — لا يوجد لكل مستخدم صورته |
| P0-2 | `getValidAvatarUrl()` يعيد pravatar.cc/150?img=12 إجباريًا عند الغياب/الفساد | `user_model.dart` + `poem_model.dart` + `comment_model.dart` + `poem_source.dart` | صورة موحّدة ثابتة لكل المستخدمين — انتهاك صريح للمتطلب الأساسي |
| P0-3 | `ImageHelper` ترفض كل مرجع لا يبدأ بـ http | `image_helper.dart` قبل الإصلاح | المسارات المحلية بعد الحفظ دون اتصال لا تُعرض أبدًا |
| P1-4 | حفظ دون اتصال = تلويح بـ"الاحتفاظ بالصورة القديمة" دون أي مسار للمزامنة | `edit_profile_screen.dart` + `_onConnectivityChanged` القديم (يضبط علمًا فقط) | الصورة الجديدة تضيع إذا كان الجهاز دون إنترنت لحظة الحفظ |
| P1-5 | `updateProfile` كان يرسل avatar الخام (مسار محلي) إلى `users.avatar` على الخادم | `auth_service.updateUserProfile` قبل الإصلاح + `auth_provider` | مسارات أجهزة محلية على الخادم — تلف لجميع الأجهزة |
| P1-6 | كاش/إعادة تدوير: `CircleAvatar(backgroundImage:)` بلا مفتاح صريح؛ مع reparent بين حسابين على نفس الجهاز قد تظهر صورة الحساب السابق للحظات | مواضع متعددة | تسرب صور بين حساب A/B على نفس الجهاز |

## 2. الحل المنفذ (انطلاقًا من السبب لا العرض)

### أ. مسار التخزين الخاص بالمستخدم
```dart
// storage_upload_service.dart (v2 → v2.1)
Future<String> uploadProfilePhoto(File imageFile, String userId) {
  final ext = MediaLimits.extensionOf(imageFile.path);
  const allowed = {'jpg','jpeg','png','webp'};
  final safeExt = allowed.contains(ext) ? ext : 'jpg';
  return upload(file: imageFile, folder: 'profile/$userId', stableName: 'avatar.$safeExt');
}
```
- كل مستخدم له مجلده الخاص في الدلو — لا تداخل بين الحسابات.
- ثابت الاسم ⇒ الاستبدال لا تراكم.
- الامتداد والـ Content-Type (عبر `MediaLimits.mimeForPath`) من الملف الفعلي لا فرض jpeg.

### ب. مصدر عرض واحد موحد — `UserAvatar`
`lib/core/widgets/user_avatar.dart` (جديد):
- `imageRef` فارغ/غير صالح ⇒ **أحرف افتتاحية** (من الاسم) بخلفية هوية — **لا pravatar ولا أي صورة عامة**.
- `FileImage` للمسارات المحلية الدائمة (مع `onBackgroundImageError` → أحرف).
- `CachedNetworkImageProvider` للروابط (مع fallback أحرف عند الفشل).
- `ValueKey('avatar_$userId_$imageRef')` — تغيير أي منهما يعيد بناء الصورة؛ لا توريث لكاش بين الحسابين ولا بين المراجع.
- مفتاح دافع: ثيم فاتح/داكن عبر `semantic.surfaceSubtle`/`brandText`.

### ج. الحفظ دون اتصال ثم المزامنة (كامل الحلقة)
```
pickImage(imageQuality:85, maxWidth/Height:500)
   → importFile(kind:'avatar', userId, fileName:'avatar.jpg')   ← نسخة دائمة
   → _selectedImage (File دائم) → معاينة فورية من المسار المحلي
   → _saveProfile:
        avatarUrl = المحلي الدائم  (يُحفظ بالمستخدم عبر updateProfile)
        إن (سحابي && متصل): حاول الرفع؛ نجاح ← الرابط؛ فشل ← تبقى المحلية
   → updateProfile:
        محلي: المستخدم + طابور update (payload يحذف avatar غير http — لا تلف)
        عند التوفر: نسخة سحابية best-effort (fullName/bio/country/schools/avatar http فقط)
   ... offline ...
   → عند انتقال offline→online (ConnectivityService):
        AuthProvider._syncPendingAvatar(): المسار المحلي موجود؟ → ارفع → updateProfile(avatar:remote)
        (محمي بـ _avatarSyncInFlight ضد التسابق؛ LocalOnly لا يُرفع أبدًا)
```

### د. حداثة الأفاتار في القراءات (دون انتظار المزامنة)
`_applyPoetFreshness` في كل قراءة لقائمة القصائد: الاسم/الصورة للشاعر تُقرأ من جدول `users` **المحلي** لحظة القراءة — فتغيير بروفايلك يظهر في بطاقاتك/تعليقاتك/تفاصيلك فورًا على جهازك حتى قبل المزامنة.

### هـ. مواضع العرض (كلها UserAvatar بعد الإصلاح)
البطاقة الموحدة (post_card)، البروفايل (الرأس)، التعديل (المعاينة)، تفاصيل القصيدة (الشاعر + شريط التعليق)، قائمة التعليقات (التعليقات + الردود ضمن `_buildCommentItem`)، الإشعارات، نتائج البحث، `user_card`.

## 3. ضمان عدم ظهور صورة مستخدم آخر
1. مسار سحابي لكل مستخدم (`profile/{userId}/…`).
2. `ValueKey('avatar_{userId}_{ref}')` — إعادة بناء صارمة عند تغيّر المفتاح؛ Flutter يلغي الاشتراك بالطلب القديم.
3. `CachedNetworkImageProvider` مفتاحه URL — روابط موقعة خاصة بكل تعديل (استبدال الكائن ⇒ URL جديد) ⇒ لا تصادم كاش بين صورتي (قديم/جديد).
4. المحلي: `FileImage` مسارًا دائمًا خاصًا بالمستخدم (`qased_media/{userId}/…`).
5. الاختبار المطلوب (جهاز): A تغيّر صورته ثم B يسجّل على نفس الجهاز — صورتا A/B صحيحتان في كل المواضع؛ ثم A يعود — لا صورة B.

## 4. تدفق الاسترجاع للأجهزة الأخرى
جهاز ثانٍ (نفس الحساب): `_userStream` → `refreshUser(userId)` (best-effort، السحابة مصدر روابط http) → `watchUser` بث محلي — الصورة السحابية تظهر بعد أول سحب ناجح (أو عند تحديث البروفايل هناك). لا بث فوري عبر الأجهزة — قيد موثق (Supabase Realtime خارج النطاق).

## 5. ما لم يُنفذ (صراحة)
- **قص الصورة داخل التطبيق**: غير مدعوم؛ يتطلب حزمة `image_cropper` + واجهة جانبية — قرار مؤجل، لا حل وسط بكسلات ممدودة (المعاينة + `BoxFit` محافظ على الأبعاد).
- **إزالة الصورة** (زر "إزالة الحالية") — غير موجودة؛ الحفظ بـavatar فارغ ممكن من المنطق لكن لا زر له — مرحلة لاحقة.
- **صور غلاف/بنر للمستخدم** — خارج نطاق النموذج.
- **الموافقة على رفع من شبكة خلوية** — لا سياسة؛ الرفع يتم على أي شبكة (افتراضي).

## 6. اختبارات القبول المرتبطة (انظر OFFLINE_TEST_REPORT §البروفايل)
A/B على نفس الجهاز، قطع/إعادة الاتصال، إغلاق/إعادة تشغيل مع صورة محلية، تزامن بعد العودة دون تعديل جديد، عدم ظهور pravatar أي مكان (grep في شجرة lib = لا نتائج).

**نتيجة grep المطلوبة:** `grep -rn "pravatar" lib/` ⇒ **لا نتائج** (تحقق في هذا الفرع بعد الإصلاح).
