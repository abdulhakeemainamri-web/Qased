-- ============================================================================
-- Qased — Supabase: دالة رفع العدّادات (RPC) — المرحلة S1 من استبدال Firebase
--
-- لماذا SECURITY DEFINER؟
--   العدّادات (likes_count ...) تملكها قيود RLS (صاحب القصيدة وحده يعدّلها)،
--   بينما الإعجاب/المشاركة/المتابعة يجريها أي مستخدم موثّق على محتوى غيره.
--   الدالة تُنفَّذ بصلاحيات مالكها (تتجاوز RLS) بمدخلات مقيّدة بقائمة بيضاء
--   (لا دعم للأعمدة الجدولية الديناميكية → لا حقن SQL ممكن).
--
-- الاستدعاء من التطبيق:
--   supabase.rpc('bump_counter', params: {
--     'p_kind': 'poem_likes', 'p_id': '<poem/comment/user id>', 'p_delta': 1
--   })
--
-- الشروط:
--   * تُستدعى **فقط عند الإدراج/الحذف الفعلي** (التطبيق يفحص عائد upsert
--     ignore-duplicates) → إعادة المحاولة لا تضاعف العدّاد أبدًا.
--   * لا تنقص تحت الصفر (greatest) — مطابق لقيود CHECK >= 0.
-- ============================================================================

create or replace function public.bump_counter(
  p_kind text,
  p_id   text,
  p_delta integer
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_kind = 'poem_comments' then
    update poems
       set comments_count = greatest(0, comments_count + p_delta)
     where id = p_id;
  elsif p_kind = 'poem_likes' then
    update poems
       set likes_count = greatest(0, likes_count + p_delta)
     where id = p_id;
  elsif p_kind = 'poem_shares' then
    update poems
       set shares_count = greatest(0, shares_count + p_delta)
     where id = p_id;
  elsif p_kind = 'poem_views' then
    update poems
       set views_count = greatest(0, views_count + p_delta)
     where id = p_id;
  elsif p_kind = 'comment_likes' then
    update comments
       set likes_count = greatest(0, likes_count + p_delta)
     where id = p_id;
  elsif p_kind = 'user_followers' then
    update users
       set followers_count = greatest(0, followers_count + p_delta)
     where id = p_id;
  elsif p_kind = 'user_following' then
    update users
       set following_count = greatest(0, following_count + p_delta)
     where id = p_id;
  elsif p_kind = 'user_poems' then
    update users
       set poems_count = greatest(0, poems_count + p_delta)
     where id = p_id;
  else
    raise exception 'bump_counter: unknown kind %', p_kind;
  end if;
end;
$$;

-- منح صلاحيات التنفيذ للمستخدمين الموثّقين (التطبيق يستدعيها عبر anon/jwt)
grant execute on function public.bump_counter(text, text, integer) to authenticated;
grant execute on function public.bump_counter(text, text, integer) to anon;
