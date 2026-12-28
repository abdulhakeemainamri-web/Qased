# MEDIA_SYNC_STRATEGY.md — آلية المزامنة وإعادة المحاولة والتعارضات

## 1. المكوّنات (الموجودة — مع ذكر ما تغيّر)

| المكوّن | الدور | ملاحظات |
|---|---|---|
| `SyncManager` | يرصد الاتصال، يصرّف طابور `sync_queue` بفئات أولوية (users < poems < interactions < drafts) | يشترك في `connectivity.startListening`؛ يمنع drain متداخلة (`_draining`) |
| `sync_queue` + دمج (entity, operation, pending) | يحدّث payload بدل تكرار الصفوف؛ فهرس فريد جزئي يفرض ذلك | idempotency على مستوى العملية |
| `MediaUploadManager` | يرفع pending وسائط بـ `uploading/pending/failed→pending`، سقف `maxRetries=3` لكل drain، استرداد stuck >5د، إلغاء بمفتاح `(poemId, mediaType, localPath)` | mutation `_draining`؛ يشترك في الاتصال؛ يبدأ تلقائيًا (`startAutoSync` 90s) |
| `poem_media` | دورة حياة كل ملف: pending→uploading→uploaded/failed + `local_path` | مصدر العرض دون اتصال |
| `upsertFromPull` | عند سحب صف من السحابة: محلي `synced` ← يدعسه؛ محلي **معلّق** ← لا يدعسه ويسجل تعارضًا في `sync_conflicts` | سياسة "المحلي المعلّق أولًا" |
| `usersService.saveUser` + `userHandler` | حفظ ملف شخصي = enqueue `update user`؛ drain عند توفر الاتصال/عودة الاتصال | payload مُرشّح http-only في التحديث السحابي (`userUpdateFields`) |

## 2. دورة مزامنة منشور ووسائطه

```
Local-First save (transaction: poem row pending + poem_media pending rows + sync_queue insert)
        │
        ├─ (لا إنترنت) ← يبقى محليًا؛ القراءة تعمل دون إنترنت كاملة
        │
        ▼ (drain عند طلب/عند العودة)
رفع الوسائط (media drain) — uploading → uploaded/failed
        │
        ├─ نجح فيديو/صوت → عمود poems.video_url/audio_url ← الرابط (+ طابور update)
        ├─ نجح أي مرفق → صف poem_media(uploaded) + طابور update لحالة القصيدة
        │     مع دمج **كل** صور poem_media المرفوعة في payload (الحل القديم محفوظ)
        ▼
تصريف طابور poems (sync drain) — create/update حسب operation
        │
        ▼
poem → synced ؛ poem_media → uploaded (remote_url موقّعة)
```

## 3. معالجة حالات الفشل (1–10 من المهمة) — مختصر تنفيذي
- فشل رفع مرفق واحد: يبقى `pending/failed`؛ الباقي ينجح؛ **الرفع يستأنف من المرفق الفاشل فقط** (المفتاح الثلاثي).
- إغلاق أثناء uploading: الصف يصبح uploading عالقًا ← يُسترد بعد >5 دقائق (يرجع pending).
- تكرار المحاولة: idempotency بثلاثة مستويات — دمج الطابور + مفتاح الإلغاء/الاستبدال + `insertOnConflictUpdate` في `_attachUrlToPoem` (يدمر نسخة جديدة متكررة).
- تعارض: `upsertFromPull` لا يدعس المحلي المعلّق — يسجل في `sync_conflicts` (ملاحظة: لا واجهة حل بعد — مرحلة لاحقة، السلوك الحالي = إبقاء المحلي المعلّق وسحب السحابة للصفوف synced فقط).
- الخادم يخطئ بكتابة http-only لكائن: المسارات المحلية لا تُرسل أبدًا (المرشحات) ⇒ لا تلف لصفوف الخادم بمسارات جهاز.

## 4. مزامنة الصورة الشخصية
```
تعديل (picker) → importFile (دائم) → _saveProfile:
   1. احفظ المحلي فورًا (avatar = المسار الدائم) ← UI فوري دون إنترنت
   2. إن (سحابة + متصل): حاول uploadProfilePhoto(profile/{userId}/avatar.{ext})
        نجاح → avatar = الرابط؛ فشل → تبقى المحلية + رسالة صادقة
   3. updateProfile → usersRepository.saveProfile (enqueue update) ← payload يحذف avatar غير http
        ⇒ عند العودة: drain يرسل باقي الحقول دون مسار الجهاز
   4. عند انتقال offline→online (AuthProvider._onConnectivityChanged):
        _syncPendingAvatar(): إن avatar المحلي ملف موجود → ارفع → updateProfile(avatar:remote)
        ⇒ drain يلتقط update بالرابط الكامل (caption http-only OK)
```

## 5. ما لا يفعله هذا التطوير (شفافية)
- **لا رفع فوري عبر خلفية النظام** (WorkManager/background fetch) — drain يحدث مع فتح التطبيق/عودة الاتصال أثناء التشغيل. العمل في الخلفية الصامتة = مرحلة لاحقة.
- **لا حساب تعارض مرجّح (ساعة الخادم)** — السياسة المعتمدة محافظة (المحلي المعلّق يفوز، synced يندعس من السحابة). واجهة حل التعارض = مرحلة لاحقة.
- **لا backoff أسي** — المحاولات الحالية عددية (3/drain + دورية 90s)؛ التصعيد الزمني مرحلة لاحقة.
- **لا DLQ** — العمليات الفاشلة تبقى pending/failed في الطابور وتظهر في السجلات (`AppLogger`)؛ لا صفوف "ميتة" تُسقط صامتة.

## 6. التحقق المطلوب على الجهاز (لم يتحقق بعد — انظر OFFLINE_TEST_REPORT)
1. نشر دون إنترنت لأربع فئات (نص/صور/فيديو/صوت/متعدد).
2. إغلاق كامل ثم فتح: بقاء الوسائط وتشغيلها دون إنترنت.
3. عودة الاتصال: التحول تلقائي إلى روابط سحابية في العرض (القراءة تفضل uploaded) — دون فقدان النسخة المحلية.
4. A/B: صورة A ثم صورة B على نفس الجهاز: لا تسرب كاش بين الحسابين (مفتاح ValueKey (userId, ref)).
5. فشل رفع مفتعل (وضع الطيران بعد الاختيار) → عودة الاتصال → تُرفع الأفاتار والوسائط دون إعادة نشر القصيدة.
