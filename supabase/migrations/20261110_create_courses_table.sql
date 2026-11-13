-- Base definition for public.courses so fresh setups succeed cleanly
-- before subsequent ALTER TABLE migrations run.
create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  kode_mk text not null unique,
  nama_mk text not null,
  sks integer not null default 3,
  semester integer not null default 1,
  lecturer_id uuid references public.profiles(id) on delete set null,
  is_active boolean not null default true,
  kelas text not null default 'A',
  jadwal_hari text,
  jadwal_jam text,
  ruang text,
  kuota_terisi integer not null default 0,
  kuota_maks integer not null default 40,
  jenis text not null default 'Wajib',
  is_wajib boolean not null default true,
  image_url text,
  description text,
  program_studi text,
  enrollment_required boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_courses_lecturer_id
  on public.courses(lecturer_id);

create index if not exists idx_courses_program_studi
  on public.courses(program_studi);

alter table public.courses enable row level security;
