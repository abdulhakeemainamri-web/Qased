-- ============================================================================
-- Qased — Supabase (S2 من استبدال Firebase / مرحلة المتابعة الحقيقية)
-- سلامة العلاقات + إشعار المتابعة server-side
--
-- لماذا هذا الملف؟
--   1. منع متابعة الذات على مستوى قاعدة البيانات (لم تكن السياسات تمنعها:
--      follows_insert_own يشترط follower_id = auth.uid() فقط).
--   2. منع تكرار صفوفي لأي (follower, following) — موجود مسبقًا UNIQUE؛
--      نحذف أي صفوف ذاتية موجودة ثم نضيف قيد الفحص.
--   3. إشعار «متابعة» للمستهدف — يُنشأ بمحفّز (Trigger) بصلاحيات definer
--      لأنه يجب أن يكتب صفًا recipient_id != auth.uid() وهو محظور على
--      سياسة notifications_all_own. يعمل لكل العملاء (حتى دون اتصال لحظة
--      المتابعة: الطابور يرفع لاحقًا ⇒ المحفّز يعمل عند الرفع).
--   4. منع تكرار الإشعارات لنفس الثنائية (partial unique index).
--
-- التراجع (إن لزم):
--   drop trigger if exists follows_notify_insert on follows;
--   drop function if exists public.handle_follow_notification();
--   drop index if exists notifications_follow_pair_unique;
--   alter table follows drop constraint if exists follows_no_self_follow;
-- ============================================================================

begin;

-- 1) تنظيف الصفوف الذاتية الشاذة (بيانات غير صالحة بحكم التعريف)
delete from public.follows where follower_id = following_id;

-- 2) قيد فحص منع متابعة الذات — يعمل لكل الأدوار (بما فيها service)
alter table public.follows
  drop constraint if exists follows_no_self_follow;
alter table public.follows
  add constraint follows_no_self_follow check (follower_id <> following_id);

-- 3) فهرس جزئي فريد: إشعار متابعة واحد لكل ثنائية (sender → recipient)
create unique index if not exists notifications_follow_pair_unique
  on public.notifications (sender_id, recipient_id)
  where notification_type = 'follow';

-- 4) محفّز الإنشاء — SECURITY DEFINER (المالك فقط يكتب للآخرين)
create or replace function public.handle_follow_notification()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  actor_name text;
begin
  -- حماية مزدوجة — القيد المفروض أعلاه يمنع الذات أيضًا
  if new.follower_id = new.following_id then
    return new;
  end if;

  select coalesce(nullif(trim(name), ''), 'مستخدم قاصد')
    into actor_name
    from public.users
   where id = new.follower_id;

  insert into public.notifications (
    id,
    recipient_id,
    sender_id,
    notification_type,
    reference_id,
    title,
    body,
    content,
    is_read,
    created_at,
    sync_status
  ) values (
    'n-' || replace(gen_random_uuid()::text, '-', ''),
    new.following_id,
    new.follower_id,
    'follow',
    new.follower_id,
    'متابع جديد',
    coalesce(actor_name, 'مستخدم قاصد') || ' تابعك الآن',
    null,
    false,
    floor(extract(epoch from now()) * 1000)::bigint,
    'synced'
  )
  on conflict (sender_id, recipient_id) where notification_type = 'follow'
  do nothing;

  return new;
end;
$$;

drop trigger if exists follows_notify_insert on public.follows;
create trigger follows_notify_insert
  after insert on public.follows
  for each row
  execute function public.handle_follow_notification();

commit;
