-- 20261227000006_poetic_replies.sql
-- منظومة المجاراة الشعرية — ربط الجوابية بقصيدتها الأساس (خادميًا).
--
-- المبادئ (مطابقة لقرار المسار المحلي):
--   * الجوابية قصيدة كاملة في poems — هذا الجدول رباط فقط.
--   * لا أعمدة عدّاد مكررة؛ العدد = COUNT عند الحاجة.
--   * حذف القصيدة الأساس لا يحذف الجوابية ولا العكس:
--       - poem_id (الجوابية)   → ON DELETE CASCADE  (حذف الجوابية يحذف رباطها)
--       - original_poem_id (الأساس) → ON DELETE CASCADE (حذف الأساس يحذف الرباط فقط — والجوابية تبقى)
--   * إشعار «مجاراة جديدة» يُنشأ خادميًا عبر trigger — بلا توسيع CHECK
--     حتى لا تُغيَّر دلالات الإشعارات القائمة (يُستخدم النوع 'system').
--
-- لا تُطبّق من بيئة CI — المالك يطبّقها بالترتيب بعد 0005.

CREATE TABLE IF NOT EXISTS poetic_replies (
  poem_id            text PRIMARY KEY REFERENCES poems (id) ON DELETE CASCADE,
  original_poem_id   text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  original_author_id text NOT NULL,                    -- بلا FK (قد لا يكون محليًا بعد المزامنة)
  poet_id            text NOT NULL,                    -- كاتب الجوابية (عادة auth.uid())
  match_kind         text NOT NULL DEFAULT 'free'
                     CHECK (match_kind IN
                       ('weight_rhyme','weight','rhyme','topic','free')),
  meter              text,                             -- البحر المعلن (اختياري، بلا حكم آلي)
  rhyme              text,                             -- القافية المعلنة (اختياري)
  rhyme_letter       text,                             -- الروي المعلن (اختياري)
  analysis_status    text NOT NULL DEFAULT 'not_run'
                     CHECK (analysis_status IN ('not_run','compared','inconclusive')),
  analysis_result    text,                             -- نتيجة مقارنة معلنات JSON اختياريًا
  created_at         bigint NOT NULL,                  -- millis منذ epoch
  updated_at         bigint
);

CREATE INDEX IF NOT EXISTS idx_poetic_replies_original
  ON poetic_replies (original_poem_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_poetic_replies_poet
  ON poetic_replies (poet_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_poetic_replies_original_author
  ON poetic_replies (original_author_id, created_at DESC);

-- ============================ RLS ============================
ALTER TABLE poetic_replies ENABLE ROW LEVEL SECURITY;

-- الرباطات عامة بالقراءة (القصائد نفسها عامة)
CREATE POLICY poetic_replies_select ON poetic_replies
  FOR SELECT USING (true);

-- الإنشاء: صاحب الجوابية وحده
CREATE POLICY poetic_replies_insert_own ON poetic_replies
  FOR INSERT WITH CHECK (poet_id = auth.uid()::text);

CREATE POLICY poetic_replies_update_own ON poetic_replies
  FOR UPDATE USING (poet_id = auth.uid()::text)
  WITH CHECK (poet_id = auth.uid()::text);

-- الحذف: صاحب الجوابية (حذف الجوابية نفسها يمرّ على poems — CASCADE يكفي)
CREATE POLICY poetic_replies_delete_own ON poetic_replies
  FOR DELETE USING (poet_id = auth.uid()::text);

-- ============================ إشعار خادمي «مجاراة جديدة» ============================
-- SECURITY DEFINER: يُنشئ إشعارًا لصاحب الأصل دون الاكتفاء بـRLS العميل
-- (مسار الإشعارات الحالي server-authored بلا إنشاء عميل-لعميل).
-- النوع 'system' — متاح في CHECK الحالي فلا ترحيل إضافي مطلوب.
-- يُتخطى إن كان صاحب الأصل هو كاتب المجاراة نفسها (لا إشعار لذاته).

CREATE OR REPLACE FUNCTION notify_poetic_reply()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_original_title text;
  v_sender_name    text;
BEGIN
  IF NEW.original_author_id IS NULL OR NEW.original_author_id = NEW.poet_id THEN
    RETURN NEW;
  END IF;

  SELECT title INTO v_original_title FROM poems WHERE id = NEW.original_poem_id;
  SELECT name  INTO v_sender_name    FROM users WHERE id = NEW.poet_id;

  INSERT INTO notifications
    (id, recipient_id, sender_id, notification_type,
     reference_id, title, body, content, is_read, created_at, updated_at, sync_status)
  VALUES
    (gen_random_uuid()::text,
     NEW.original_author_id,
     NEW.poet_id,
     'system',
     NEW.poem_id,
     'مجاراة جديدة',
     'أنشأ ' || coalesce(v_sender_name, 'شاعر') || ' مجاراة لقصيدتك' ||
       CASE WHEN v_original_title IS NULL OR v_original_title = ''
            THEN '' ELSE ' «' || v_original_title || '»' END,
     NULL,
     false,
     (extract(epoch from now()) * 1000)::bigint,
     (extract(epoch from now()) * 1000)::bigint,
     'pending');

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS poetic_replies_notify ON poetic_replies;
CREATE TRIGGER poetic_replies_notify
  AFTER INSERT ON poetic_replies
  FOR EACH ROW EXECUTE FUNCTION notify_poetic_reply();
