-- ============================================================================
-- Qased — Supabase Storage: دلو poems-media + سياسات الوصول
--
-- لماذا هذا الترحيل: الكود (StorageUploadService) يرفع إلى دلو خاص
-- `poems-media` بمسارات `{uid}/media/{type}/{poemId}/{name}` و
-- `{uid}/profile/avatar.jpg`، لكن لا توجد أي سياسة Storage في الترحيلات
-- السابقة — أي أن الرفع الحقيقي كان سيُرفض كلياً عند تفعيل Supabase.
--
-- السياسات:
--   1) الكتابة (INSERT/UPDATE/DELETE): مجلد المستخدم نفسه فقط
--      (`(storage.foldername(name))[1] = auth.uid()`) — لا رفع/حذف
--      لملفات مستخدم آخر مهما كانت الطلبات المعدّلة من العميل.
--   2) القراءة/إنشاء الروابط الموقّعة (SELECT):
--      - صاحب المجلد دائماً.
--      - صور الملفات الشخصية (`{uid}/profile/...`) لأي authenticated
--        (تُعرض في المغذية/البحث).
--      - وسائط قصيدة **عامة** (`visibility='public'` وغير محذوفة):
--        معرّف القصيدة هو المقطع الرابع من المسار
--        (`media/{type}/{poemId}/{name}`) وتتحقق السياسة من جدول poems.
--      - وسائط القصائد الخاصة تبقى لمالكها فقط بهذه السياسة.
--   3) الدلو خاص (لا public) — الوصول بروابط موقّعة فقط كما يفعل الكود.
--
-- ملاحظة تشغيلية: طبّق هذا الترحيل قبل تفعيل Supabase في التطبيق
-- (SUPABASE_URL/ANON_KEY) — بدونه كل رفع وسائط سيفشل بصلاحيات.
-- ============================================================================

-- الدلو الخاص (إنشاء آمن عند التكرار)
INSERT INTO storage.buckets (id, name, public)
VALUES ('poems-media', 'poems-media', false)
ON CONFLICT (id) DO NOTHING;

-- القراءة: المالك، أو ملفات profile، أو وسائط قصيدة عامة
DROP POLICY IF EXISTS poems_media_select ON storage.objects;
CREATE POLICY poems_media_select ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'poems-media'
    AND (
      (storage.foldername(name))[1] = auth.uid()::text
      OR split_part(name, '/', 2) = 'profile'
      OR EXISTS (
        SELECT 1 FROM public.poems p
        WHERE p.id = split_part(name, '/', 4)
          AND p.visibility = 'public'
          AND p.is_deleted = false
      )
    )
  );

-- الإدخال: مجلدي فقط (يمنع رفع ملفات باسم مستخدم آخر)
DROP POLICY IF EXISTS poems_media_insert_own ON storage.objects;
CREATE POLICY poems_media_insert_own ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'poems-media'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- التحديث (upsert عند إعادة المحاولة): مجلدي فقط
DROP POLICY IF EXISTS poems_media_update_own ON storage.objects;
CREATE POLICY poems_media_update_own ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id = 'poems-media'
    AND (storage.foldername(name))[1] = auth.uid()::text
  )
  WITH CHECK (
    bucket_id = 'poems-media'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- الحذف: مجلدي فقط (لا حذف ملفات غيري حتى بمعرفة المسار)
DROP POLICY IF EXISTS poems_media_delete_own ON storage.objects;
CREATE POLICY poems_media_delete_own ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'poems-media'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );
