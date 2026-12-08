-- Street Fault Log, update 2: municipal portal fields, private contact details, photos.
-- Run once in Supabase > SQL Editor > New query, after schema.sql.

-- ---------- Issue types: portal department, query type and sub-types ----------
alter table public.categories
  add column department text check (length(department) <= 80),
  add column portal_query text check (length(portal_query) <= 80),
  add column subtypes text[] not null default '{}';

-- Starting values; edit them in the app's Setup tab to match the portal exactly.
update public.categories set department = 'Roads and Transport', portal_query = 'Potholes',
  subtypes = array['Pothole','Road surface damage'] where name = 'Pothole';
update public.categories set department = 'Energy & Electricity', portal_query = 'Street Lights',
  subtypes = array['Single Light Fault','Multiple Lights Fault','Light On During Day','Damaged Pole'] where name = 'Streetlight out';
update public.categories set department = 'Water and Sanitation', portal_query = 'Water Leaks',
  subtypes = array['Burst Pipe','Leak in Street','Leaking Meter'] where name = 'Water leak';
update public.categories set department = 'Roads and Transport', portal_query = 'Road Signs',
  subtypes = array['Damaged Sign','Missing Sign'] where name = 'Damaged road sign';

-- ---------- Areas: the suburb / ward line used on the portal ----------
alter table public.areas add column portal_suburb text check (length(portal_suburb) <= 120);
update public.areas set portal_suburb = 'LYTTELTON MANOR X01 - NA - WARD 79'
  where name = 'Lyttelton Manor, Centurion';

-- ---------- Reports: the portal's query details ----------
alter table public.reports
  add column sub_type      text check (length(sub_type) <= 80),
  add column street_name   text check (length(street_name) <= 120),
  add column location_desc text check (length(location_desc) <= 120),
  add column suburb        text check (length(suburb) <= 120),
  add column intersection  text check (length(intersection) <= 120),
  add column street_number text check (length(street_number) <= 20),
  add column photo_paths   text[] not null default '{}';

-- ---------- Contact details: private, only the reporter and admins can read ----------
create table public.report_contacts (
  report_id bigint primary key references public.reports on delete cascade,
  first_name text check (length(first_name) <= 60),
  surname    text check (length(surname) <= 60),
  phone      text check (length(phone) <= 30),
  email      text check (length(email) <= 120)
);
alter table public.report_contacts enable row level security;
grant select, insert, update, delete on public.report_contacts to authenticated;

create or replace function public.owns_report(rid bigint)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.reports r where r.id = rid and r.user_id = (select auth.uid()));
$$;
grant execute on function public.owns_report(bigint) to authenticated;

create policy "contacts read"   on public.report_contacts for select to authenticated
  using (public.owns_report(report_id) or public.is_admin());
create policy "contacts insert" on public.report_contacts for insert to authenticated
  with check (public.owns_report(report_id) or public.is_admin());
create policy "contacts update" on public.report_contacts for update to authenticated
  using (public.owns_report(report_id) or public.is_admin())
  with check (public.owns_report(report_id) or public.is_admin());
create policy "contacts delete" on public.report_contacts for delete to authenticated
  using (public.owns_report(report_id) or public.is_admin());

-- Each user's saved contact details, used to pre-fill new reports. Only they can see them.
create table public.profiles (
  user_id uuid primary key default auth.uid() references auth.users on delete cascade,
  first_name text check (length(first_name) <= 60),
  surname    text check (length(surname) <= 60),
  phone      text check (length(phone) <= 30)
);
alter table public.profiles enable row level security;
grant select, insert, update on public.profiles to authenticated;
create policy "own profile read"   on public.profiles for select to authenticated using (user_id = (select auth.uid()));
create policy "own profile insert" on public.profiles for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own profile update" on public.profiles for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- ---------- Photos (Supabase Storage, free tier includes 1 GB) ----------
-- Photos are public to view, like the rest of a report. Each user uploads into their own folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('report-photos', 'report-photos', true, 5242880, array['image/jpeg','image/png','image/webp']);

create policy "upload own report photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'report-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "delete own report photos" on storage.objects for delete to authenticated
  using (bucket_id = 'report-photos'
         and ((storage.foldername(name))[1] = (select auth.uid())::text or public.is_admin()));
