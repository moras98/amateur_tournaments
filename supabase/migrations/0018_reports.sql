-- 0018_reports.sql — reportes de contenido (UGC).
--
-- Play exige un mecanismo para denunciar contenido generado por usuarios y
-- App Store 1.2 pide lo mismo además de poder bloquear organizadores. La app
-- escribe un reporte por torneo (con el organizador denunciado) y nunca lee la
-- tabla: la cola de moderación se revisa con service role desde el dashboard.
--
-- El bloqueo de organizadores es local al dispositivo
-- (lib/data/moderation/blocked_organizers.dart) y no necesita tabla.

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users (id) on delete cascade,
  tournament_id uuid references public.tournaments (id) on delete set null,
  reported_user_id uuid references auth.users (id) on delete set null,
  reason text not null
    check (reason in ('spam', 'scam', 'offensive', 'wrong_info', 'other')),
  details text not null default ''
    check (char_length(details) <= 1000),
  status text not null default 'open'
    check (status in ('open', 'reviewed', 'actioned', 'dismissed')),
  created_at timestamptz not null default now()
);

alter table public.reports enable row level security;

drop policy if exists "Users insert their own reports" on public.reports;
create policy "Users insert their own reports"
  on public.reports for insert
  to authenticated
  with check (reporter_id = auth.uid());

-- Clientes sólo insertan: no hay política de select/update/delete y los
-- permisos se recortan a propósito (igual que analytics_events, 0015).
revoke all on public.reports from public, anon, authenticated;
grant insert on public.reports to authenticated;

-- La cola de moderación se ordena por estado y fecha.
create index if not exists reports_status_created_at_idx
  on public.reports (status, created_at desc);
create index if not exists reports_tournament_idx
  on public.reports (tournament_id);
create index if not exists reports_reported_user_idx
  on public.reports (reported_user_id);

comment on table public.reports is
  'Reportes de torneos/contenido UGC. Insert-only para authenticated; la '
  'cola se revisa con service role (status: open → reviewed/actioned).';

notify pgrst, 'reload schema';
