-- Street Fault Log, update 4: official ward boundaries.
-- Run once in Supabase > SQL Editor > New query, after 003_pole_number.sql. Safe to re-run.
--
-- Each service area can now be an official municipal ward. Reports remember their ward.
-- Ward 79 is opened with its official boundary (Municipal Demarcation Board, via findmyward.co.za),
-- replacing the hand-drawn "Lyttelton Manor, Centurion" outline. Existing reports are kept.
-- To open more wards later, use Setup > Wards open for reports in the app.

alter table public.areas
  add column if not exists ward_code text check (ward_code ~ '^[0-9]{8}$'),
  add column if not exists ward_number int check (ward_number between 1 and 999);

alter table public.reports
  add column if not exists ward_code text check (ward_code ~ '^[0-9]{8}$');
create index if not exists reports_ward_idx on public.reports (ward_code);

-- Ward 79's official outline, as [[lat, lng], ...].
insert into public.areas (name, points, ward_code, ward_number)
select 'Ward 79', '[[-25.80667,28.22105],[-25.80364,28.2198],[-25.80163,28.21898],[-25.80408,28.21463],[-25.80653,28.21027],[-25.80846,28.20685],[-25.81149,28.20146],[-25.81127,28.20098],[-25.81108,28.20057],[-25.81384,28.20127],[-25.81518,28.20164],[-25.81775,28.20261],[-25.81905,28.20305],[-25.82061,28.20372],[-25.82456,28.20566],[-25.82863,28.20772],[-25.83193,28.20939],[-25.83518,28.21103],[-25.83983,28.21336],[-25.84006,28.2128],[-25.84128,28.21321],[-25.84277,28.21365],[-25.84526,28.21458],[-25.84989,28.21631],[-25.85221,28.21717],[-25.85286,28.21746],[-25.85457,28.21823],[-25.8557,28.21876],[-25.85898,28.22011],[-25.85889,28.22031],[-25.85873,28.22061],[-25.85848,28.22108],[-25.8581,28.22171],[-25.85785,28.2221],[-25.85749,28.22262],[-25.85726,28.2229],[-25.85777,28.22289],[-25.86176,28.22269],[-25.86185,28.22269],[-25.86439,28.22253],[-25.86531,28.2226],[-25.87347,28.22414],[-25.87559,28.22447],[-25.87731,28.22443],[-25.87731,28.22444],[-25.8772,28.22598],[-25.87698,28.22722],[-25.87658,28.22854],[-25.87619,28.2294],[-25.8752,28.23078],[-25.87432,28.23155],[-25.87233,28.23296],[-25.87,28.23457],[-25.86802,28.23589],[-25.86712,28.2364],[-25.86536,28.23754],[-25.86397,28.23871],[-25.86318,28.23966],[-25.86278,28.24065],[-25.86232,28.24333],[-25.8623,28.24401],[-25.86349,28.24862],[-25.86485,28.25297],[-25.86516,28.25399],[-25.86518,28.25399],[-25.86559,28.2554],[-25.86573,28.25587],[-25.86641,28.25739],[-25.86691,28.25842],[-25.86743,28.25941],[-25.86657,28.25949],[-25.86563,28.25949],[-25.8646,28.25939],[-25.86353,28.2592],[-25.8628,28.25905],[-25.86187,28.25887],[-25.86046,28.25861],[-25.85909,28.25835],[-25.85742,28.25802],[-25.85599,28.25773],[-25.85493,28.25736],[-25.85401,28.25702],[-25.85275,28.25655],[-25.85174,28.25623],[-25.85043,28.2559],[-25.84888,28.25548],[-25.84791,28.25512],[-25.84679,28.2545],[-25.84564,28.25386],[-25.84369,28.25272],[-25.84219,28.25185],[-25.84125,28.2513],[-25.84053,28.2509],[-25.84009,28.25073],[-25.83979,28.25066],[-25.83928,28.2506],[-25.83856,28.25059],[-25.83822,28.25071],[-25.83792,28.25082],[-25.83743,28.25103],[-25.83694,28.25137],[-25.83619,28.25196],[-25.83561,28.2523],[-25.83544,28.2524],[-25.83373,28.25331],[-25.83354,28.25347],[-25.83334,28.25365],[-25.83312,28.25389],[-25.83291,28.25411],[-25.83267,28.25436],[-25.83251,28.25453],[-25.83235,28.25468],[-25.83224,28.25479],[-25.83212,28.25488],[-25.83196,28.25499],[-25.83181,28.25508],[-25.83166,28.25516],[-25.83159,28.2552],[-25.83113,28.2554],[-25.83071,28.25547],[-25.83018,28.25547],[-25.82786,28.25552],[-25.82374,28.25557],[-25.82326,28.25553],[-25.82327,28.25544],[-25.82292,28.25538],[-25.82214,28.25558],[-25.82195,28.25567],[-25.82163,28.25581],[-25.82154,28.25585],[-25.82139,28.25587],[-25.82112,28.2559],[-25.81983,28.25304],[-25.81992,28.25297],[-25.82041,28.2525],[-25.82139,28.25155],[-25.82202,28.25092],[-25.82394,28.24906],[-25.82538,28.24762],[-25.82642,28.24658],[-25.82767,28.24536],[-25.82933,28.24376],[-25.82913,28.24365],[-25.82904,28.2436],[-25.82623,28.24209],[-25.82492,28.24138],[-25.8229,28.24029],[-25.82132,28.23943],[-25.82034,28.2389],[-25.81972,28.23855],[-25.81896,28.23807],[-25.81839,28.2377],[-25.81774,28.23724],[-25.81739,28.23697],[-25.81622,28.23609],[-25.81598,28.2359],[-25.81517,28.23526],[-25.81466,28.23487],[-25.81429,28.23457],[-25.81432,28.23401],[-25.8145,28.23082],[-25.81468,28.22779],[-25.81474,28.22686],[-25.81477,28.22626],[-25.81475,28.22582],[-25.81473,28.22552],[-25.81469,28.22524],[-25.81463,28.2249],[-25.81456,28.22464],[-25.81446,28.22434],[-25.81436,28.22409],[-25.81433,28.22402],[-25.81408,28.22403],[-25.81387,28.22398],[-25.81159,28.22303]]'::jsonb, '79900079', 79
where not exists (select 1 from public.areas where ward_code = '79900079' and active);

-- Keep the portal's suburb / ward line from the old area.
update public.areas set portal_suburb = coalesce(
    (select portal_suburb from public.areas where name = 'Lyttelton Manor, Centurion' and portal_suburb is not null limit 1),
    'LYTTELTON MANOR X01 - NA - WARD 79')
  where ward_code = '79900079' and portal_suburb is null;

-- Retire the hand-drawn outline.
update public.areas set active = false
  where name = 'Lyttelton Manor, Centurion' and ward_code is null;

-- ---------- Which ward is a point in? ----------
-- Point-in-polygon test against the open wards' outlines (no PostGIS needed).
create or replace function public.ward_at(plat double precision, plng double precision)
returns text language plpgsql stable set search_path = ''
as $$
declare a record; n int; i int; j int; yi float8; xi float8; yj float8; xj float8; inside boolean;
begin
  for a in select ward_code, points from public.areas where active and ward_code is not null loop
    n := jsonb_array_length(a.points); inside := false; j := n - 1;
    for i in 0 .. n - 1 loop
      yi := (a.points->i->>0)::float8; xi := (a.points->i->>1)::float8;
      yj := (a.points->j->>0)::float8; xj := (a.points->j->>1)::float8;
      if ((yi > plat) <> (yj > plat)) and (plng < (xj - xi) * (plat - yi) / (yj - yi) + xi) then
        inside := not inside;
      end if;
      j := i;
    end loop;
    if inside then return a.ward_code; end if;
  end loop;
  return null;
end $$;
grant execute on function public.ward_at(double precision, double precision) to anon, authenticated;

-- New reports must be inside an open ward; the database sets the ward, so it can't be faked.
create or replace function public.reports_set_ward()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if tg_op = 'INSERT' or new.lat is distinct from old.lat or new.lng is distinct from old.lng then
    new.ward_code := public.ward_at(new.lat, new.lng);
    if new.ward_code is null then
      raise exception 'That spot is not inside a ward that is open for reports';
    end if;
  else
    new.ward_code := old.ward_code;
  end if;
  return new;
end $$;
drop trigger if exists reports_set_ward on public.reports;
-- Tag existing reports with the ward they are in (those outside every open ward stay blank).
update public.reports set ward_code = public.ward_at(lat, lng) where ward_code is null;
create trigger reports_set_ward before insert or update on public.reports
  for each row execute function public.reports_set_ward();
