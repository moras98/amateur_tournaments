-- 0016_notifications.sql — push devices + aviso server-side de inscripciones.
--
-- Dos piezas independientes:
--
--   1. `device_tokens`: un token APNs (iOS) o FCM (Android) por dispositivo.
--      El cliente sólo ve y toca sus propias filas. El envío lo hace la Edge
--      Function `notify-inscription` con service role.
--
--   2. Un trigger sobre `inscriptions` que llama a esa función con pg_net.
--      La URL y el secreto salen de Supabase Vault, así que el repo no lleva
--      secretos y el trigger queda inerte hasta que se configuren (ver
--      docs/NOTIFICATIONS.md).
--
-- Además habilita Realtime para `inscriptions`: mientras la app está abierta,
-- el organizador ve la solicitud sin esperar al push y el jugador ve la
-- decisión. Realtime respeta RLS, así que cada uno recibe sólo sus filas.
--
-- Idempotente.

-- 1) Tokens de dispositivo --------------------------------------------------

create table if not exists public.device_tokens (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  token      text not null
             check (char_length(token) between 16 and 4096),
  platform   text not null check (platform in ('ios', 'android')),
  locale     text not null default 'es' check (locale in ('es', 'en')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (token)
);

alter table public.device_tokens enable row level security;

drop policy if exists "Users read their own devices" on public.device_tokens;
create policy "Users read their own devices"
  on public.device_tokens for select
  to authenticated
  using (user_id = auth.uid());

drop policy if exists "Users register their own devices" on public.device_tokens;
create policy "Users register their own devices"
  on public.device_tokens for insert
  to authenticated
  with check (user_id = auth.uid());

drop policy if exists "Users update their own devices" on public.device_tokens;
create policy "Users update their own devices"
  on public.device_tokens for update
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists "Users remove their own devices" on public.device_tokens;
create policy "Users remove their own devices"
  on public.device_tokens for delete
  to authenticated
  using (user_id = auth.uid());

revoke all on public.device_tokens from public, anon, authenticated;
grant select, insert, update, delete on public.device_tokens to authenticated;

create index if not exists device_tokens_user_id_idx
  on public.device_tokens (user_id);

create or replace function public.touch_device_token()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists device_tokens_touch on public.device_tokens;
create trigger device_tokens_touch
  before update on public.device_tokens
  for each row execute function public.touch_device_token();

comment on table public.device_tokens is
  'Token APNs/FCM por dispositivo. Cada usuario sólo ve los suyos; el envío '
  'lo hace la Edge Function notify-inscription con service role.';

-- Alta/reasignación atómica del token.
--
-- El caso real: en un mismo teléfono se desloguea una cuenta y entra otra.
-- El token APNs/FCM es del *dispositivo*, no de la cuenta, y la fila vieja
-- sigue ahí. Con un insert normal chocaría con `unique (token)` y la cuenta
-- nueva se quedaría sin push. La función mueve el token a `auth.uid()` en una
-- sola transacción. Es security definer porque necesita borrar la fila de otro
-- usuario; el token en sí (64+ caracteres que sólo entrega APNs/FCM) es la
-- prueba de posesión del dispositivo.
create or replace function public.claim_device_token(
  p_token text,
  p_platform text,
  p_locale text default 'es'
)
returns void
language plpgsql
security definer set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if char_length(p_token) < 16 or char_length(p_token) > 4096 then
    raise exception 'invalid token' using errcode = '22023';
  end if;
  if p_platform not in ('ios', 'android') then
    raise exception 'invalid platform' using errcode = '22023';
  end if;
  if p_locale not in ('es', 'en') then
    p_locale := 'es';
  end if;

  delete from public.device_tokens where token = p_token;

  insert into public.device_tokens (user_id, token, platform, locale)
  values (auth.uid(), p_token, p_platform, p_locale);
end;
$$;

revoke all on function public.claim_device_token(text, text, text)
  from public, anon;
grant execute on function public.claim_device_token(text, text, text)
  to authenticated;

comment on function public.claim_device_token(text, text, text) is
  'Registra el token del dispositivo para auth.uid(), reasignándolo si otra '
  'cuenta lo tenía (mismo teléfono, otra sesión).';

-- 2) Realtime para inscripciones -------------------------------------------

-- UPDATE payloads carry the previous row, so the client can tell a real
-- status change (pending → confirmed) from a no-op update. Inscriptions are
-- a small table; the extra WAL is negligible.
alter table public.inscriptions replica identity full;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (
      select 1
      from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = 'inscriptions'
    ) then
      execute 'alter publication supabase_realtime add table public.inscriptions';
    end if;
  end if;
end;
$$;

-- 3) Aviso a la Edge Function ----------------------------------------------
--
-- pg_net está disponible en Supabase pero puede no estar habilitado en un
-- Postgres local: se intenta crear y, si no se puede, el trigger queda inerte
-- (la app sigue funcionando con Realtime + badge).

do $$
begin
  create extension if not exists pg_net;
exception
  when others then null;
end;
$$;

create or replace function public.notify_inscription_push()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
declare
  v_url    text;
  v_secret text;
begin
  -- Sólo interesan las altas y los cambios de estado. El `if` va anidado a
  -- propósito: PL/pgSQL compila `old.status` al ejecutar la sentencia, y en un
  -- INSERT `old` no está asignado (mismo problema que documenta 0005).
  if tg_op = 'UPDATE' then
    if new.status = old.status then
      return new;
    end if;
  end if;
  if new.status not in ('pending', 'waitlisted', 'confirmed', 'rejected') then
    return new;
  end if;

  -- Sin pg_net o sin Vault configurado, no hay push: no es un error.
  if to_regnamespace('net') is null
     or to_regclass('vault.decrypted_secrets') is null then
    return new;
  end if;

  select decrypted_secret into v_url
  from vault.decrypted_secrets
  where name = 'push_function_url'
  limit 1;

  select decrypted_secret into v_secret
  from vault.decrypted_secrets
  where name = 'push_webhook_secret'
  limit 1;

  if v_url is null or v_secret is null then
    return new;
  end if;

  -- pg_net es asíncrono: la transacción de la inscripción no espera al push.
  perform net.http_post(
    url := v_url,
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-webhook-secret', v_secret
    ),
    body := jsonb_build_object(
      'type', lower(tg_op),
      'schema', 'public',
      'table', 'inscriptions',
      'record', to_jsonb(new),
      'old_record', case when tg_op = 'UPDATE' then to_jsonb(old) else null end
    ),
    timeout_milliseconds := 5000
  );

  return new;
end;
$$;

drop trigger if exists inscriptions_notify_push on public.inscriptions;
create trigger inscriptions_notify_push
  after insert or update of status on public.inscriptions
  for each row execute function public.notify_inscription_push();

comment on function public.notify_inscription_push() is
  'Avisa a la Edge Function notify-inscription de una solicitud o decisión. '
  'Lee URL y secreto de Vault (push_function_url / push_webhook_secret); sin '
  'esos secretos no hace nada.';

notify pgrst, 'reload schema';
