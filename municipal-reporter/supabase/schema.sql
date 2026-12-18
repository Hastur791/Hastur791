-- Street Fault Log: database setup for Supabase
-- Paste this whole file into Supabase > SQL Editor > New query, then click Run.
-- Safe to run once on a fresh project.

-- ---------- Admins ----------
-- People in this table can manage issue types and service areas,
-- and can update any report. Add yourself after you sign up (see the end of this file).
create table public.admins (
  user_id uuid primary key references auth.users on delete cascade
);
alter table public.admins enable row level security;
-- No policies: nobody can read or change this table through the API.

create or replace function public.is_admin()
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.admins where user_id = (select auth.uid()));
$$;
grant execute on function public.is_admin() to anon, authenticated;

-- ---------- Issue types ----------
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(name) between 1 and 60),
  color text not null check (color ~ '^#[0-9a-fA-F]{6}$'),
  sort int not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------- Service areas ----------
-- points: [[lat, lng], [lat, lng], ...] corners of the area, in order
create table public.areas (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(name) between 1 and 80),
  points jsonb not null check (jsonb_typeof(points) = 'array' and jsonb_array_length(points) >= 3),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------- Reports ----------
create table public.reports (
  id bigint generated always as identity primary key,
  ref text unique,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  category_id uuid not null references public.categories,
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  address text check (length(address) <= 300),
  description text check (length(description) <= 1000),
  created_at timestamptz not null default now(),
  muni_closed_on date,
  user_confirmed_on date
);
create index reports_created_at_idx on public.reports (created_at);
create index reports_user_idx on public.reports (user_id);

-- Our reference number, e.g. SFL-2026-00012, set by the database so it can't be faked.
create or replace function public.reports_before_insert()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.created_at := now();
  new.user_id := auth.uid();
  new.muni_closed_on := null;
  new.user_confirmed_on := null;
  new.ref := 'SFL-' || to_char(new.created_at at time zone 'Africa/Johannesburg', 'YYYY')
             || '-' || lpad(new.id::text, 5, '0');
  return new;
end $$;
create trigger reports_before_insert before insert on public.reports
  for each row execute function public.reports_before_insert();

-- Guard updates: fixed fields stay fixed; only the reporter can confirm a fix.
create or replace function public.reports_before_update()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.id := old.id;
  new.ref := old.ref;
  new.user_id := old.user_id;
  new.created_at := old.created_at;
  if new.user_confirmed_on is distinct from old.user_confirmed_on
     and new.user_confirmed_on is not null
     and (select auth.uid()) is distinct from old.user_id then
    raise exception 'Only the person who reported this issue can confirm it is fixed';
  end if;
  return new;
end $$;
create trigger reports_before_update before update on public.reports
  for each row execute function public.reports_before_update();

-- ---------- Municipal reference numbers (several per report) ----------
create table public.muni_refs (
  id bigint generated always as identity primary key,
  report_id bigint not null references public.reports on delete cascade,
  ref text not null check (length(ref) between 1 and 60),
  logged_on date not null default current_date,
  note text check (length(note) <= 300),
  created_by uuid not null default auth.uid() references auth.users on delete cascade,
  created_at timestamptz not null default now()
);
create index muni_refs_report_idx on public.muni_refs (report_id);

-- ---------- Access rules (Row Level Security) ----------
alter table public.categories enable row level security;
alter table public.areas      enable row level security;
alter table public.reports    enable row level security;
alter table public.muni_refs  enable row level security;

grant select on public.categories, public.areas, public.reports, public.muni_refs to anon, authenticated;
grant insert, update, delete on public.categories, public.areas, public.reports, public.muni_refs to authenticated;

-- Everyone (even signed out) can see the map, issues and statistics.
create policy "read categories" on public.categories for select to anon, authenticated using (true);
create policy "read areas"      on public.areas      for select to anon, authenticated using (true);
create policy "read reports"    on public.reports    for select to anon, authenticated using (true);
create policy "read muni refs"  on public.muni_refs  for select to anon, authenticated using (true);

-- Only admins manage issue types and areas.
create policy "admin insert categories" on public.categories for insert to authenticated with check (public.is_admin());
create policy "admin update categories" on public.categories for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin delete categories" on public.categories for delete to authenticated using (public.is_admin());
create policy "admin insert areas" on public.areas for insert to authenticated with check (public.is_admin());
create policy "admin update areas" on public.areas for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin delete areas" on public.areas for delete to authenticated using (public.is_admin());

-- Signed-in users log reports; the reporter (or an admin) updates or deletes them.
create policy "insert own report" on public.reports for insert to authenticated
  with check (user_id = (select auth.uid()));
create policy "update own report" on public.reports for update to authenticated
  using (user_id = (select auth.uid()) or public.is_admin())
  with check (user_id = (select auth.uid()) or public.is_admin());
create policy "delete own report" on public.reports for delete to authenticated
  using (user_id = (select auth.uid()) or public.is_admin());

-- The reporter (or an admin) adds municipal reference numbers.
create policy "insert muni ref" on public.muni_refs for insert to authenticated
  with check (
    created_by = (select auth.uid())
    and exists (select 1 from public.reports r
                where r.id = report_id and (r.user_id = (select auth.uid()) or public.is_admin()))
  );
create policy "delete muni ref" on public.muni_refs for delete to authenticated
  using (created_by = (select auth.uid()) or public.is_admin());

-- ---------- Starting data ----------
insert into public.categories (name, color, sort) values
  ('Pothole',             '#1e6fd9', 1),
  ('Streetlight out',     '#d62828', 2),
  ('Streetlight working', '#2e9e44', 3),
  ('Water leak',          '#0bb5c4', 4),
  ('Damaged road sign',   '#8e44ad', 5);

-- Approximate block bounded by Botha Ave, Smuts, Trichardt Rd and River Rd.
-- Redraw it on the real streets from the app's Setup tab.
insert into public.areas (name, points) values
  ('Lyttelton Manor, Centurion',
   '[[-25.8262,28.1952],[-25.8262,28.2148],[-25.8458,28.2148],[-25.8458,28.1952]]');

-- ---------- Make yourself admin ----------
-- After you have created your account in the app, run this line on its own
-- (with your own email address):
--
--   insert into public.admins (user_id) select id from auth.users where email = 'you@example.com';
