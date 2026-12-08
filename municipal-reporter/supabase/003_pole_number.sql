-- Street Fault Log, update 3: streetlight pole numbers.
-- Run once in Supabase > SQL Editor > New query, after 002_portal_fields.sql.

alter table public.categories add column if not exists asks_pole boolean not null default false;
update public.categories set asks_pole = true where name ilike '%streetlight%' or portal_query ilike '%street light%';

alter table public.reports add column if not exists pole_number text check (length(pole_number) <= 30);
