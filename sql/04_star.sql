-- =====================================================================
--  Третій дизайн календаря — «Зірка». Supabase → SQL Editor → Run (один раз).
-- =====================================================================
alter table public.calendars drop constraint if exists calendars_design_check;
alter table public.calendars add constraint calendars_design_check check (design in ('windows','tree','star'));
