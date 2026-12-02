-- =====================================================================
--  Самостійна реєстрація (нік + пароль) і ліміт 3 календарі на акаунт.
--  Supabase → SQL Editor → вставити весь файл → Run. Можна запускати повторно.
--  Налаштування Auth міняти не треба: акаунт створює ця функція.
-- =====================================================================

-- Чи зайнятий нік (для підказки під час реєстрації)
create or replace function public.advent_login_exists(p_login text)
returns boolean
language sql
security definer
set search_path = public, auth
as $$
  select exists (select 1 from auth.users where email = lower(trim(p_login)) || '@advent.local');
$$;

-- Реєстрація: нік 3–30 символів (латиниця, цифри, . _ -), пароль ≥ 6 символів.
-- Якщо нік уже є — помилка LOGIN_TAKEN.
create or replace function public.advent_register(p_login text, p_password text)
returns text
language plpgsql
security definer
set search_path = public, extensions, auth
as $$
declare
  v_login text := lower(trim(p_login));
  v_email text := v_login || '@advent.local';
  v_id uuid;
begin
  if v_login !~ '^[a-z0-9._-]{3,30}$' then
    raise exception 'BAD_LOGIN';
  end if;
  if p_password is null or length(p_password) < 6 or length(p_password) > 72 then
    raise exception 'BAD_PASSWORD';
  end if;
  if exists (select 1 from auth.users where email = v_email) then
    raise exception 'LOGIN_TAKEN';
  end if;
  -- простий захист від масової реєстрації: не більше 30 нових акаунтів за годину
  if (select count(*) from auth.users where email like '%@advent.local' and created_at > now() - interval '1 hour') >= 30 then
    raise exception 'TOO_MANY';
  end if;

  v_id := gen_random_uuid();
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password,
                          email_confirmed_at, created_at, updated_at,
                          raw_app_meta_data, raw_user_meta_data,
                          confirmation_token, recovery_token, email_change_token_new, email_change)
  values ('00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated',
          v_email, crypt(p_password, gen_salt('bf')), now(), now(), now(),
          '{"provider":"email","providers":["email"]}', jsonb_build_object('login', v_login),
          '', '', '', '');
  insert into auth.identities (id, user_id, provider_id, identity_data, provider,
                               last_sign_in_at, created_at, updated_at)
  values (gen_random_uuid(), v_id, v_id::text,
          jsonb_build_object('sub', v_id::text, 'email', v_email, 'email_verified', true),
          'email', now(), now(), now());
  return v_login;
end $$;

revoke all on function public.advent_login_exists(text) from public;
revoke all on function public.advent_register(text, text) from public;
grant execute on function public.advent_login_exists(text) to anon, authenticated;
grant execute on function public.advent_register(text, text) to anon, authenticated;

-- Ліміт: не більше 3 календарів на один акаунт (будь-яких дизайнів)
create or replace function public.advent_limit_calendars()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if (select count(*) from public.calendars where owner_id = new.owner_id) >= 3 then
    raise exception 'LIMIT_3';
  end if;
  return new;
end $$;

drop trigger if exists advent_limit_calendars on public.calendars;
create trigger advent_limit_calendars
  before insert on public.calendars
  for each row execute function public.advent_limit_calendars();
