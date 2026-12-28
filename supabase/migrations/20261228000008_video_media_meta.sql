-- 20261228000008_video_media_meta.sql
-- أعمدة وسائط الفيديو في جدول poems (كانت محلية فقط في poem_media_meta
-- الخام ⇒ النسبة/المصغر لا تسافر عبر الأجهزة، وكانت البطاقة تعود إلى
-- نسبة 16/9 افتراضيًا لكل فيديو مسحوب من الخادم).
--
-- يضيف للـpoems (idempotent):
--   video_aspect_ratio  :: double precision  — النسبة الفعالة (بعد الاتجاه)
--   video_width         :: integer           — عرض كما سيعرض المشغّل
--   video_height        :: integer           — ارتفاع كما سيعرض المشغّل
--   video_duration_ms   :: bigint            — مدة التشغيل بالميلي ثانية
--   video_thumbnail     :: text              — رابط المصغرة المرفوعة (إن وُجد)
--
-- لا يغيّر RLS — سياسات القصائد القائمة تكفي (الصاحب وحده يحدّث).
-- الأعمدة اختيارية (NULL = غير معروف) — لا كسر للمنشورات القديمة.
--
-- التراجع:
--   alter table public.poems
--     drop column if exists video_aspect_ratio,
--     drop column if exists video_width,
--     drop column if exists video_height,
--     drop column if exists video_duration_ms,
--     drop column if exists video_thumbnail;

begin;

alter table public.poems
  add column if not exists video_aspect_ratio double precision,
  add column if not exists video_width integer,
  add column if not exists video_height integer,
  add column if not exists video_duration_ms bigint,
  add column if not exists video_thumbnail text;

-- قيد عرضي خفيف: النسبة موجبة ومحدودة؛ الأبعاد موجبة إن وُجدت
alter table public.poems
  drop constraint if exists poems_video_aspect_ratio_positive;
alter table public.poems
  add constraint poems_video_aspect_ratio_positive
  check (video_aspect_ratio is null or video_aspect_ratio > 0);

alter table public.poems
  drop constraint if exists poems_video_dimensions_positive;
alter table public.poems
  add constraint poems_video_dimensions_positive
  check ((video_width is null or video_width > 0)
     and (video_height is null or video_height > 0)
     and (video_duration_ms is null or video_duration_ms >= 0));

commit;
