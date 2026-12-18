-- Street Fault Log, update 5: status history (Jira KAN-9).
-- Run once in Supabase > SQL Editor > New query, after 004_wards.sql. Safe to re-run.
--
-- Every change to an issue's status is kept as a dated event: logged, municipal reference added or
-- removed, closed by the municipality, confirmed fixed, reopened. Reopening no longer loses the
-- earlier dates. Events are written by the database itself, so they can't be faked from the browser.
-- Anyone can read the history; it shows whether the reporter, an admin or someone else acted,
-- never who. Only admins can correct or delete an event.

create table if not exists public.report_events (
  id bigint generated always as identity primary key,
  report_id bigint not null references public.reports on delete cascade,
  event text not null check (event in (
    'logged', 'muni_ref_added', 'muni_ref_removed',
    'muni_closed', 'muni_closed_undone', 'user_confirmed', 'user_confirmed_undone', 'reopened')),
  event_on date not null default current_date,
  detail text check (length(detail) <= 300),
  by_role text not null default 'system' check (by_role in ('reporter', 'admin', 'other', 'system')),
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default now()
);
create index if not exists report_events_report_idx on public.report_events (report_id, event_on, id);

alter table public.report_events enable row level security;

-- Visitors may read every column except created_by (who did it stays private).
revoke all on public.report_events from anon, authenticated;
grant select (id, report_id, event, event_on, detail, by_role, created_at) on public.report_events to anon, authenticated;
grant update (event_on, detail), delete on public.report_events to authenticated;

drop policy if exists "read report events" on public.report_events;
create policy "read report events" on public.report_events for select to anon, authenticated using (true);
drop policy if exists "admin update report events" on public.report_events;
create policy "admin update report events" on public.report_events for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin delete report events" on public.report_events;
create policy "admin delete report events" on public.report_events for delete to authenticated
  using (public.is_admin());
-- No insert policy: only the triggers below add events.

-- ---------- Who acted, as a role ----------
create or replace function public.event_role(owner uuid)
returns text language sql stable security definer set search_path = ''
as $$
  select case
    when (select auth.uid()) is null then 'system'
    when public.is_admin() then 'admin'
    when (select auth.uid()) = owner then 'reporter'
    else 'other' end;
$$;

create or replace function public.add_report_event(rid bigint, ev text, on_date date, info text, owner uuid)
returns void language sql security definer set search_path = ''
as $$
  insert into public.report_events (report_id, event, event_on, detail, by_role, created_by)
  values (rid, ev, coalesce(on_date, current_date), info, public.event_role(owner), (select auth.uid()));
$$;
revoke execute on function public.add_report_event(bigint, text, date, text, uuid) from public, anon, authenticated;

-- ---------- Reports: logged, closed, confirmed, reopened ----------
create or replace function public.reports_log_events()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform public.add_report_event(new.id, 'logged', (new.created_at at time zone 'Africa/Johannesburg')::date, null, new.user_id);
    return null;
  end if;

  -- Reopened: it was closed or confirmed, and now both are cleared. Keep the old dates in the detail.
  if (old.muni_closed_on is not null or old.user_confirmed_on is not null)
     and new.muni_closed_on is null and new.user_confirmed_on is null then
    perform public.add_report_event(new.id, 'reopened', current_date,
      concat_ws('; ',
        'was closed by municipality ' || to_char(old.muni_closed_on, 'YYYY-MM-DD'),
        'was confirmed fixed ' || to_char(old.user_confirmed_on, 'YYYY-MM-DD')),
      old.user_id);
    return null;
  end if;

  if new.muni_closed_on is distinct from old.muni_closed_on then
    if new.muni_closed_on is null then
      perform public.add_report_event(new.id, 'muni_closed_undone', current_date,
        'was ' || to_char(old.muni_closed_on, 'YYYY-MM-DD'), old.user_id);
    else
      perform public.add_report_event(new.id, 'muni_closed', new.muni_closed_on,
        case when old.muni_closed_on is not null then 'changed from ' || to_char(old.muni_closed_on, 'YYYY-MM-DD') end,
        old.user_id);
    end if;
  end if;

  if new.user_confirmed_on is distinct from old.user_confirmed_on then
    if new.user_confirmed_on is null then
      perform public.add_report_event(new.id, 'user_confirmed_undone', current_date,
        'was ' || to_char(old.user_confirmed_on, 'YYYY-MM-DD'), old.user_id);
    else
      perform public.add_report_event(new.id, 'user_confirmed', new.user_confirmed_on,
        case when old.user_confirmed_on is not null then 'changed from ' || to_char(old.user_confirmed_on, 'YYYY-MM-DD') end,
        old.user_id);
    end if;
  end if;
  return null;
end $$;

drop trigger if exists reports_log_events on public.reports;
create trigger reports_log_events after insert or update of muni_closed_on, user_confirmed_on on public.reports
  for each row execute function public.reports_log_events();

-- ---------- Municipal reference numbers: added, removed ----------
create or replace function public.muni_refs_log_events()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare owner uuid;
begin
  if tg_op = 'INSERT' then
    select user_id into owner from public.reports where id = new.report_id;
    perform public.add_report_event(new.report_id, 'muni_ref_added', new.logged_on, new.ref, owner);
  else
    -- Skip when the whole issue is being deleted (the reference goes with it).
    select user_id into owner from public.reports where id = old.report_id;
    if found then
      perform public.add_report_event(old.report_id, 'muni_ref_removed', current_date, old.ref, owner);
    end if;
  end if;
  return null;
end $$;

drop trigger if exists muni_refs_log_events on public.muni_refs;
create trigger muni_refs_log_events after insert or delete on public.muni_refs
  for each row execute function public.muni_refs_log_events();

-- ---------- Existing issues: build their history from the dates they hold now ----------
-- Only for issues that have no history yet, so running this again adds nothing.
with todo as (
  select r.* from public.reports r
  where not exists (select 1 from public.report_events e where e.report_id = r.id)
)
insert into public.report_events (report_id, event, event_on, detail, by_role)
select id, 'logged', (created_at at time zone 'Africa/Johannesburg')::date, null, 'system' from todo
union all
select m.report_id, 'muni_ref_added', m.logged_on, m.ref, 'system'
  from public.muni_refs m join todo on todo.id = m.report_id
union all
select id, 'muni_closed', muni_closed_on, 'recorded from existing data', 'system' from todo where muni_closed_on is not null
union all
select id, 'user_confirmed', user_confirmed_on, 'recorded from existing data', 'system' from todo where user_confirmed_on is not null;
