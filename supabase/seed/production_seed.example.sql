-- Seed de contenido para closed testing (NO es una migración).
--
-- Objetivo: que los testers vean torneos reales en Explorar y que el
-- organizador tenga solicitudes para probar el flujo completo.
--
-- Requisitos:
--   1. Crear el organizador desde la app (signup) y completar su perfil.
--   2. Opcional: crear una segunda cuenta de jugador desde la app.
--   3. Editar las dos variables de abajo y ejecutar este archivo en el
--      SQL Editor de Supabase (service role).
--
-- Es idempotente por organizador: si ya tiene torneos, no inserta nada.
-- Borrar los datos de prueba desde la app o con:
--   delete from public.tournaments where owner_id = (
--     select id from auth.users where lower(email) = lower('organizador@example.com')
--   );

do $$
declare
  -- EDITAR: email del organizador (la cuenta ya debe existir en Auth).
  organizer_email text := 'organizador@example.com';

  -- OPCIONAL: email de un jugador para dejar una solicitud pendiente.
  -- Dejar en null si no hay segunda cuenta.
  player_email text := null;

  org_id uuid;
  player_user_id uuid;
  t1 uuid;
  t2 uuid;
  t3 uuid;
begin
  select u.id
    into org_id
    from auth.users u
    join public.profiles p on p.id = u.id
   where lower(u.email) = lower(organizer_email)
   limit 1;

  if org_id is null then
    raise exception
      'No existe una cuenta con email %. Creála desde la app primero.',
      organizer_email;
  end if;

  -- El organizador puede haberse registrado como jugador: habilitarlo.
  update public.profiles
     set is_organizer = true
   where id = org_id
     and not is_organizer;

  if exists (select 1 from public.tournaments where owner_id = org_id) then
    raise notice
      'El organizador % ya tiene torneos; seed omitido.',
      organizer_email;
    return;
  end if;

  insert into public.tournaments (
    owner_id, sport, kind, title, description, prizes,
    start_time, end_time, inscription_cost, currency,
    total_teams, manual_confirmed, venue_name, address, city,
    latitude, longitude, status
  ) values (
    org_id,
    'football',
    'elimination',
    'Copa Apertura 7v7',
    'Torneo a eliminación directa, 7 contra 7. Llegá 30 minutos antes de tu primer partido.',
    'Trofeo + premio para el equipo campeón',
    date_trunc('day', now()) + interval '7 days 18 hours',
    date_trunc('day', now()) + interval '7 days 23 hours',
    25000,
    'UYU',
    16,
    5,
    'Complejo Deportivo Centro',
    'Bulevar España 1470',
    'Montevideo',
    -34.9040,
    -56.1660,
    'open'
  )
  returning id into t1;

  insert into public.tournaments (
    owner_id, sport, kind, title, description, prizes,
    start_time, end_time, inscription_cost, currency,
    total_teams, manual_confirmed, venue_name, address, city,
    latitude, longitude, status
  ) values (
    org_id,
    'padel',
    'league',
    'Liga Abierta de Pádel',
    'Fase de grupos todos contra todos y luego semifinales. Pelotas incluidas.',
    'Trofeo + inscripción gratis al próximo mes',
    date_trunc('day', now()) + interval '9 days 9 hours',
    date_trunc('day', now()) + interval '9 days 14 hours',
    18000,
    'UYU',
    8,
    0,
    'Club Parque Rodó Pádel',
    'Av. Sarmiento 1780',
    'Montevideo',
    -34.9180,
    -56.1700,
    'open'
  )
  returning id into t2;

  insert into public.tournaments (
    owner_id, sport, kind, title, description, prizes,
    start_time, end_time, inscription_cost, currency,
    total_teams, manual_confirmed, venue_name, address, city,
    latitude, longitude, status
  ) values (
    org_id,
    'basketball',
    'elimination',
    'Copa Prado 3v3',
    'Básquet urbano, partidos de 10 minutos. Música y food trucks.',
    'Medallas + premio para el equipo campeón',
    date_trunc('day', now()) + interval '14 days 17 hours',
    date_trunc('day', now()) + interval '14 days 22 hours',
    15000,
    'UYU',
    12,
    12,
    'Canchas del Prado',
    'Av. Gral. Flores 3300',
    'Montevideo',
    -34.8850,
    -56.1730,
    'full'
  )
  returning id into t3;

  if player_email is not null then
    select u.id
      into player_user_id
      from auth.users u
     where lower(u.email) = lower(player_email)
     limit 1;

    if player_user_id is null then
      raise notice
        'No existe la cuenta de jugador %; se omite la solicitud pendiente.',
        player_email;
    elsif player_user_id = org_id then
      raise notice
        'player_email es la misma cuenta del organizador; se omite la solicitud.';
    else
      insert into public.inscriptions (
        tournament_id, player_id, status, team_name, note
      ) values (
        t1, player_user_id, 'pending', 'Equipo de prueba',
        'Solicitud sembrada para el smoke test'
      )
      on conflict (tournament_id, player_id) do nothing;
    end if;
  end if;

  raise notice
    'Seed listo: 3 torneos para % (ids %, %, %).',
    organizer_email, t1, t2, t3;
end $$;

-- Verificación rápida:
-- select id, title, status, total_teams, manual_confirmed, start_time
-- from public.tournaments
-- order by start_time;
--
-- select t.title, i.status, p.full_name, i.team_name
-- from public.inscriptions i
-- join public.tournaments t on t.id = i.tournament_id
-- join public.profiles p on p.id = i.player_id
-- order by i.created_at desc;
