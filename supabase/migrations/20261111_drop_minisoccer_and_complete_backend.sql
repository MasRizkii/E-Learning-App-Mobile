-- 1. Drop 12 legacy Laravel / minisoccer tables in public schema
drop table if exists
  public.bookings,
  public.schedules,
  public.web_contents,
  public.failed_jobs,
  public.job_batches,
  public.jobs,
  public.cache_locks,
  public.cache,
  public.sessions,
  public.password_reset_tokens,
  public.users,
  public.migrations
cascade;

-- 2. Remove redundant SELECT policy on public.profiles
drop policy if exists "Users read own profile" on public.profiles;

-- Ensure private schema & pgcrypto extension exist for helper functions & enrollment key hashes
create schema if not exists private;
create extension if not exists pgcrypto with schema extensions;

create or replace function private.is_dosen()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and lower(coalesce(p.role, '')) = 'dosen'
  );
$$;

-- 3. Secure NIM / NIDN -> Email lookup RPC for login without opening profiles RLS
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'profiles' and column_name = 'nim'
  ) then
    execute 'create index if not exists idx_profiles_nim_lookup on public.profiles (lower(trim(nim))) where nim is not null';
  end if;
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'profiles' and column_name = 'identifier_id'
  ) then
    execute 'create index if not exists idx_profiles_identifier_lookup on public.profiles (lower(trim(identifier_id))) where identifier_id is not null';
  end if;
end $$;

create or replace function public.resolve_login_email(p_identifier text)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_ident text := trim(coalesce(p_identifier, ''));
  v_email text;
begin
  if v_ident = '' then
    return null;
  end if;

  if position('@' in v_ident) > 0 then
    return lower(v_ident);
  end if;

  select p.email
  into v_email
  from public.profiles p
  where lower(trim(coalesce(
    nullif(to_jsonb(p)->>'nim', ''),
    nullif(to_jsonb(p)->>'identifier_id', ''),
    ''
  ))) = lower(v_ident)
  limit 1;

  return v_email;
end;
$$;

revoke all on function public.resolve_login_email(text) from public;
grant execute on function public.resolve_login_email(text) to anon, authenticated;

-- 4. Complete courses metadata, lecturer_name sync, and RLS policies
alter table public.courses
  add column if not exists lecturer_name text;

update public.courses c
set lecturer_name = p.nama_lengkap
from public.profiles p
where c.lecturer_id = p.id
  and (c.lecturer_name is null or trim(c.lecturer_name) = '');

create or replace function private.sync_course_lecturer_name()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.lecturer_id is not null and (new.lecturer_name is null or trim(new.lecturer_name) = '') then
    select p.nama_lengkap
    into new.lecturer_name
    from public.profiles p
    where p.id = new.lecturer_id;
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_sync_course_lecturer_name on public.courses;
create trigger trg_sync_course_lecturer_name
before insert or update on public.courses
for each row execute function private.sync_course_lecturer_name();

drop policy if exists "Authenticated users read active courses" on public.courses;
create policy "Authenticated users read active courses"
  on public.courses for select
  to authenticated
  using (is_active = true or lecturer_id = (select auth.uid()));

drop policy if exists "Lecturers create own courses" on public.courses;
create policy "Lecturers create own courses"
  on public.courses for insert
  to authenticated
  with check ((select private.is_dosen()) and lecturer_id = (select auth.uid()));

drop policy if exists "Lecturers update own courses" on public.courses;
create policy "Lecturers update own courses"
  on public.courses for update
  to authenticated
  using ((select private.is_dosen()) and lecturer_id = (select auth.uid()))
  with check ((select private.is_dosen()) and lecturer_id = (select auth.uid()));

drop policy if exists "Lecturers delete own courses" on public.courses;
create policy "Lecturers delete own courses"
  on public.courses for delete
  to authenticated
  using ((select private.is_dosen()) and lecturer_id = (select auth.uid()));

-- 5. Course enrollment keys (stored hashed in private schema) & public.course_enrollments
create table if not exists private.course_enrollment_keys (
  course_id uuid primary key references public.courses(id) on delete cascade,
  key_hash text not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.course_enrollments (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  course_code text not null,
  student_id uuid not null references public.profiles(id) on delete cascade,
  enrolled_at timestamptz not null default now(),
  unique (course_id, student_id)
);

create index if not exists idx_course_enrollments_student_id
  on public.course_enrollments(student_id);

create index if not exists idx_course_enrollments_course_code
  on public.course_enrollments(course_code);

alter table public.course_enrollments enable row level security;

drop policy if exists "Students read own enrollments" on public.course_enrollments;
create policy "Students read own enrollments"
  on public.course_enrollments for select
  to authenticated
  using (
    student_id = (select auth.uid())
    or exists (
      select 1
      from public.courses c
      where c.id = course_enrollments.course_id
        and c.lecturer_id = (select auth.uid())
    )
  );

drop policy if exists "Students delete own enrollments" on public.course_enrollments;
create policy "Students delete own enrollments"
  on public.course_enrollments for delete
  to authenticated
  using (student_id = (select auth.uid()));

create or replace function public.set_course_enrollment_key(
  p_course_code text,
  p_enrollment_key text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_code text := upper(trim(coalesce(p_course_code, '')));
  v_key text := trim(coalesce(p_enrollment_key, ''));
  v_course_id uuid;
begin
  if v_uid is null or not (select private.is_dosen()) then
    raise exception 'Hanya dosen yang dapat mengatur kunci pendaftaran.';
  end if;

  select c.id
  into v_course_id
  from public.courses c
  where upper(trim(c.kode_mk)) = v_code
    and c.lecturer_id = v_uid
  limit 1;

  if v_course_id is null then
    raise exception 'Kursus % tidak ditemukan atau bukan milik Anda.', v_code;
  end if;

  if v_key = '' then
    delete from private.course_enrollment_keys where course_id = v_course_id;
    update public.courses
    set enrollment_required = false, updated_at = now()
    where id = v_course_id;
  else
    insert into private.course_enrollment_keys (course_id, key_hash, updated_at)
    values (v_course_id, extensions.crypt(v_key, extensions.gen_salt('bf')), now())
    on conflict (course_id) do update
      set key_hash = excluded.key_hash,
          updated_at = now();

    update public.courses
    set enrollment_required = true, updated_at = now()
    where id = v_course_id;
  end if;
end;
$$;

revoke all on function public.set_course_enrollment_key(text, text) from public;
grant execute on function public.set_course_enrollment_key(text, text) to authenticated;

create or replace function public.enroll_in_course(
  p_course_code text,
  p_enrollment_key text default null
)
returns setof public.course_enrollments
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_code text := upper(trim(coalesce(p_course_code, '')));
  v_key text := trim(coalesce(p_enrollment_key, ''));
  v_course public.courses%rowtype;
  v_existing public.course_enrollments%rowtype;
  v_key_hash text;
  v_inserted public.course_enrollments%rowtype;
begin
  if v_uid is null then
    raise exception 'Pengguna belum masuk.';
  end if;

  select *
  into v_course
  from public.courses c
  where upper(trim(c.kode_mk)) = v_code
    and c.is_active = true
  for update;

  if not found then
    raise exception 'Mata kuliah % tidak ditemukan atau tidak aktif.', v_code;
  end if;

  select *
  into v_existing
  from public.course_enrollments ce
  where ce.course_id = v_course.id
    and ce.student_id = v_uid
  limit 1;

  if found then
    return next v_existing;
    return;
  end if;

  if v_course.kuota_terisi >= v_course.kuota_maks then
    raise exception 'Kuota kelas % sudah penuh.', v_course.kode_mk;
  end if;

  if v_course.enrollment_required then
    if v_key = '' then
      raise exception 'Kunci pendaftaran wajib diisi untuk mata kuliah %.', v_course.kode_mk;
    end if;

    select k.key_hash
    into v_key_hash
    from private.course_enrollment_keys k
    where k.course_id = v_course.id;

    if v_key_hash is null or extensions.crypt(v_key, v_key_hash) <> v_key_hash then
      raise exception 'Kunci pendaftaran salah. Hubungi dosen pengampu.';
    end if;
  end if;

  insert into public.course_enrollments (course_id, course_code, student_id)
  values (v_course.id, v_course.kode_mk, v_uid)
  returning * into v_inserted;

  update public.courses
  set kuota_terisi = kuota_terisi + 1,
      updated_at = now()
  where id = v_course.id;

  return next v_inserted;
  return;
end;
$$;

revoke all on function public.enroll_in_course(text, text) from public;
grant execute on function public.enroll_in_course(text, text) to authenticated;

-- 6. Useful indexes for submissions queries
create index if not exists idx_submissions_material_id
  on public.submissions(material_id);

create index if not exists idx_submissions_user_id
  on public.submissions(user_id);

create index if not exists idx_submissions_course_code
  on public.submissions(course_code);

-- 7. Supabase Storage bucket & RLS policies for real student assignment uploads
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'assignment-submissions',
  'assignment-submissions',
  false,
  10485760,
  array[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/zip',
    'application/x-zip-compressed',
    'image/jpeg',
    'image/png'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Students upload own assignment files" on storage.objects;
create policy "Students upload own assignment files"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'assignment-submissions'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Students update own assignment files" on storage.objects;
create policy "Students update own assignment files"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'assignment-submissions'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'assignment-submissions'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Students delete own assignment files" on storage.objects;
create policy "Students delete own assignment files"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'assignment-submissions'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Read own or lecturer assignment files" on storage.objects;
create policy "Read own or lecturer assignment files"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'assignment-submissions'
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or (select private.is_dosen())
    )
  );

-- 8. Supabase Storage bucket & RLS policies for course header images (PNG/JPG/JPEG)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'course-headers',
  'course-headers',
  true,
  5242880,
  array['image/png', 'image/jpeg']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone reads course headers" on storage.objects;
create policy "Anyone reads course headers"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'course-headers');

drop policy if exists "Lecturers upload course headers" on storage.objects;
create policy "Lecturers upload course headers"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'course-headers'
    and (select private.is_dosen())
  );

drop policy if exists "Lecturers update course headers" on storage.objects;
create policy "Lecturers update course headers"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'course-headers'
    and (select private.is_dosen())
  )
  with check (
    bucket_id = 'course-headers'
    and (select private.is_dosen())
  );

-- Refresh PostgREST schema cache so new RPCs & tables are immediately callable
notify pgrst, 'reload schema';
