-- 1. Increase course-headers bucket limit to 15 MB
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'course-headers',
  'course-headers',
  true,
  15728640,
  array['image/png', 'image/jpeg']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- 2. Create course-materials bucket (15 MB) for lecturer material & assignment files
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'course-materials',
  'course-materials',
  true,
  15728640,
  array[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/zip',
    'application/x-zip-compressed',
    'image/png',
    'image/jpeg'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'Anyone reads course material files'
  ) then
    create policy "Anyone reads course material files"
      on storage.objects for select
      to anon, authenticated
      using (bucket_id = 'course-materials');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'Lecturers upload course material files'
  ) then
    create policy "Lecturers upload course material files"
      on storage.objects for insert
      to authenticated
      with check (bucket_id = 'course-materials' and (select private.is_dosen()));
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects' and policyname = 'Lecturers update course material files'
  ) then
    create policy "Lecturers update course material files"
      on storage.objects for update
      to authenticated
      using (bucket_id = 'course-materials' and (select private.is_dosen()))
      with check (bucket_id = 'course-materials' and (select private.is_dosen()));
  end if;
end $$;

-- 3. Add real file attachment & assignment columns to public.course_materials
alter table public.course_materials
  add column if not exists attachment_name text,
  add column if not exists attachment_size text,
  add column if not exists attachment_url text,
  add column if not exists assignment_title text,
  add column if not exists assignment_description text,
  add column if not exists assignment_file_name text,
  add column if not exists assignment_file_size text,
  add column if not exists assignment_file_url text;

-- Clean '(Ada Tugas)' suffix from existing material titles
update public.course_materials
set title = trim(replace(title, '(Ada Tugas)', ''))
where title like '%(Ada Tugas)%';

-- 4. Allow lecturers to read student profiles & provide RPC get_course_students
do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'profiles' and policyname = 'Lecturers read profiles'
  ) then
    create policy "Lecturers read profiles"
      on public.profiles for select
      to authenticated
      using ((select private.is_dosen()));
  end if;
end $$;

create or replace function public.get_course_students(p_course_code text)
returns table (
  enrollment_id uuid,
  student_id uuid,
  course_code text,
  nama_lengkap text,
  nim text,
  email text,
  program_studi text,
  semester integer,
  avatar_url text,
  enrolled_at timestamptz,
  submitted_count bigint
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    ce.id as enrollment_id,
    ce.student_id,
    ce.course_code,
    coalesce(nullif(trim(p.nama_lengkap), ''), 'Mahasiswa UNWAHAS') as nama_lengkap,
    coalesce(
      nullif(trim(to_jsonb(p)->>'nim'), ''),
      nullif(trim(to_jsonb(p)->>'identifier_id'), ''),
      '-'
    ) as nim,
    coalesce(nullif(trim(p.email), ''), nullif(trim(u.email), ''), '-') as email,
    coalesce(nullif(trim(p.program_studi), ''), 'Teknik Informatika') as program_studi,
    p.semester,
    p.avatar_url,
    ce.enrolled_at,
    (
      select count(*)
      from public.submissions s
      where s.user_id = ce.student_id
        and upper(trim(s.course_code)) = upper(trim(p_course_code))
    ) as submitted_count
  from public.course_enrollments ce
  left join public.profiles p on p.id = ce.student_id
  left join auth.users u on u.id = ce.student_id
  where upper(trim(ce.course_code)) = upper(trim(p_course_code))
  order by ce.enrolled_at desc;
$$;

revoke all on function public.get_course_students(text) from public;
grant execute on function public.get_course_students(text) to authenticated;

notify pgrst, 'reload schema';
