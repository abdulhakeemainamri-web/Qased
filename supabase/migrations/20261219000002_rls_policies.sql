-- ============================================================================
-- Qased — Row Level Security (RLS)
-- ملكية البيانات: كل مستخدم يرى ويعدّل بياناته، والمحتوى العام يُقرأ فقط.
--
-- المبادئ:
--   1) لا تعطيل RLS أبدًا على أي جدول.
--   2) الكتابة تتطلب auth.uid() = المالك.
--   3) القصائد الخاصة تُقرأ فقط لمالكها (visibility = private/followers).
--   4) local_sessions غير موجود أصلًا (جلسات محلية — لا تُرفع).
--   5) جداول المزامنة بلا عمود مستخدم صريح تُقرأ بـauthenticated
--      (بيانات محتوى لا بيانات اعتماد) — موثق في SUPABASE_SETUP_GUIDE.md.
--
-- جميع السياسات للدور authenticated إلا ما هو مذكور.
-- ============================================================================

-- ============================ users ============================
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- الملفات العامة تُقرأ (عرض القصائد وشعراء الـFeed)، الكتابة للصاحب فقط
CREATE POLICY users_select_public ON users
  FOR SELECT USING (true);

CREATE POLICY users_insert_own ON users
  FOR INSERT WITH CHECK (id = auth.uid());

CREATE POLICY users_update_own ON users
  FOR UPDATE USING (id = auth.uid()) WITH CHECK (id = auth.uid());

-- الحذف الفعلي نادر (tombstone) — يبقى للصاحب
CREATE POLICY users_delete_own ON users
  FOR DELETE USING (id = auth.uid());

-- ============================ user_settings ============================
ALTER TABLE user_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY user_settings_all_own ON user_settings
  FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- ============================ poems ============================
ALTER TABLE poems ENABLE ROW LEVEL SECURITY;

-- القراءة: العام (غير المحذوف) أو ما أملكه (بما في ذلك الخاص)
CREATE POLICY poems_select ON poems
  FOR SELECT USING (
    (visibility = 'public' AND is_deleted = false)
    OR poet_id = auth.uid()
  );

CREATE POLICY poems_insert_own ON poems
  FOR INSERT WITH CHECK (poet_id = auth.uid());

CREATE POLICY poems_update_own ON poems
  FOR UPDATE USING (poet_id = auth.uid()) WITH CHECK (poet_id = auth.uid());

-- حذف فعلي للصاحب (التطبيق يفضّل tombstone محليًا ثم يستدعي الحذف)
CREATE POLICY poems_delete_own ON poems
  FOR DELETE USING (poet_id = auth.uid());

-- ============================ poem_media ============================
ALTER TABLE poem_media ENABLE ROW LEVEL SECURITY;

-- الوسائط تُقرأ مع القصيدة؛ الكتابة لمالك القصيدة فقط
CREATE POLICY poem_media_select ON poem_media
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM poems p
      WHERE p.id = poem_media.poem_id
        AND ((p.visibility = 'public' AND p.is_deleted = false)
             OR p.poet_id = auth.uid())
    )
  );

CREATE POLICY poem_media_write_own ON poem_media
  FOR ALL USING (
    EXISTS (SELECT 1 FROM poems p
            WHERE p.id = poem_media.poem_id AND p.poet_id = auth.uid())
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM poems p
            WHERE p.id = poem_media.poem_id AND p.poet_id = auth.uid())
  );

-- ============================ comments ============================
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;

-- قراءة التعليقات على القصائدها المنشورة (أو تعليقاتي على الخاص)
CREATE POLICY comments_select ON comments
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM poems p
      WHERE p.id = comments.poem_id
        AND ((p.visibility = 'public' AND p.is_deleted = false)
             OR p.poet_id = auth.uid())
    )
    OR comments.user_id = auth.uid()
  );

CREATE POLICY comments_insert ON comments
  FOR INSERT WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM poems p
      WHERE p.id = comments.poem_id
        AND p.is_deleted = false
        AND (p.visibility = 'public' OR p.poet_id = auth.uid())
    )
  );

CREATE POLICY comments_update_own ON comments
  FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

CREATE POLICY comments_delete_own ON comments
  FOR DELETE USING (user_id = auth.uid());

-- ============================ comment_likes ============================
ALTER TABLE comment_likes ENABLE ROW LEVEL SECURITY;

CREATE POLICY comment_likes_select ON comment_likes
  FOR SELECT USING (true);

CREATE POLICY comment_likes_insert_own ON comment_likes
  FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY comment_likes_delete_own ON comment_likes
  FOR DELETE USING (user_id = auth.uid());

-- ============================ likes / saved_poems / shares / views ============================
-- (نفس النمط: قراءة عامة، كتابة لصاحب الصف فقط)

ALTER TABLE likes ENABLE ROW LEVEL SECURITY;
CREATE POLICY likes_select ON likes FOR SELECT USING (true);
CREATE POLICY likes_insert_own ON likes
  FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY likes_delete_own ON likes
  FOR DELETE USING (user_id = auth.uid());

ALTER TABLE saved_poems ENABLE ROW LEVEL SECURITY;
CREATE POLICY saved_select ON saved_poems FOR SELECT USING (true);
CREATE POLICY saved_insert_own ON saved_poems
  FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY saved_delete_own ON saved_poems
  FOR DELETE USING (user_id = auth.uid());

ALTER TABLE shares ENABLE ROW LEVEL SECURITY;
CREATE POLICY shares_select ON shares FOR SELECT USING (true);
CREATE POLICY shares_insert_own ON shares
  FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY shares_delete_own ON shares
  FOR DELETE USING (user_id = auth.uid());

ALTER TABLE views ENABLE ROW LEVEL SECURITY;
CREATE POLICY views_select ON views FOR SELECT USING (true);
CREATE POLICY views_insert_own ON views
  FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY views_delete_own ON views
  FOR DELETE USING (user_id = auth.uid());

-- ============================ follows ============================
ALTER TABLE follows ENABLE ROW LEVEL SECURITY;

CREATE POLICY follows_select ON follows FOR SELECT USING (true);

-- المتابعة: أُنشئها دائماً بأني (follower) — الحذف إلغاء متابعتي أنا
CREATE POLICY follows_insert_own ON follows
  FOR INSERT WITH CHECK (follower_id = auth.uid());

CREATE POLICY follows_delete_own ON follows
  FOR DELETE USING (follower_id = auth.uid());

-- ============================ notifications ============================
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- الاستلام فقط: صاحب الإشعار وحده
CREATE POLICY notifications_all_own ON notifications
  FOR ALL USING (recipient_id = auth.uid())
  WITH CHECK (recipient_id = auth.uid());

-- ============================ poetry_notes (أرشيف خاص) ============================
ALTER TABLE poetry_notes ENABLE ROW LEVEL SECURITY;

CREATE POLICY notes_select ON poetry_notes
  FOR SELECT USING (user_id = auth.uid() OR (is_public = true AND is_deleted = false));

CREATE POLICY notes_all_own ON poetry_notes
  FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- ============================ collections ============================
ALTER TABLE collections ENABLE ROW LEVEL SECURITY;

CREATE POLICY collections_all_own ON collections
  FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- ============================ collection_poems ============================
ALTER TABLE collection_poems ENABLE ROW LEVEL SECURITY;

CREATE POLICY collection_poems_select ON collection_poems
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM collections c
            WHERE c.id = collection_poems.collection_id AND c.user_id = auth.uid())
  );

CREATE POLICY collection_poems_write_own ON collection_poems
  FOR ALL USING (
    EXISTS (SELECT 1 FROM collections c
            WHERE c.id = collection_poems.collection_id AND c.user_id = auth.uid())
  )
  WITH CHECK (
    EXISTS (SELECT 1 FROM collections c
            WHERE c.id = collection_poems.collection_id AND c.user_id = auth.uid())
  );

-- ============================ drafts ============================
ALTER TABLE drafts ENABLE ROW LEVEL SECURITY;

CREATE POLICY drafts_all_own ON drafts
  FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- ============================ search_history ============================
ALTER TABLE search_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY search_history_all_own ON search_history
  FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- ============================ sync_queue ============================
ALTER TABLE sync_queue ENABLE ROW LEVEL SECURITY;

-- عمليات المزامنة الخاصة بالمستخدم (user_id يُملأ من التطبيق)
CREATE POLICY sync_queue_all_own ON sync_queue
  FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- ============================ sync_metadata ============================
ALTER TABLE sync_metadata ENABLE ROW LEVEL SECURITY;

-- مؤشرات سحب على مستوى الكيان — غير حساسة (لا بيانات مستخدم)
CREATE POLICY sync_metadata_all ON sync_metadata
  FOR ALL USING (true) WITH CHECK (true);

-- ============================ sync_conflicts ============================
ALTER TABLE sync_conflicts ENABLE ROW LEVEL SECURITY;

-- نسخ المحتوى المتعارضة (لا بيانات اعتماد) — قراءة/كتابة للمصادَقين.
-- عند الحاجة لملكية أدق لاحقًا: أضف عمود user_id وحوّل السياسة.
CREATE POLICY sync_conflicts_all ON sync_conflicts
  FOR ALL USING (true) WITH CHECK (true);

-- ============================ migration_log ============================
ALTER TABLE migration_log ENABLE ROW LEVEL SECURITY;

-- سجل ترحيل (معلومات حالة فقط — بلا محتوى مستخدم)
CREATE POLICY migration_log_all ON migration_log
  FOR ALL USING (true) WITH CHECK (true);
