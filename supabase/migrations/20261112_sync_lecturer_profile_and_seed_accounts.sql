-- 1. Add lecturer_avatar_url to public.courses & assignment format/size columns to public.course_materials
ALTER TABLE public.courses
  ADD COLUMN IF NOT EXISTS lecturer_avatar_url text;

ALTER TABLE public.course_materials
  ADD COLUMN IF NOT EXISTS assignment_allowed_formats text,
  ADD COLUMN IF NOT EXISTS assignment_max_size text;

-- 2. Sync all existing courses with their creator lecturer's current nama_lengkap and avatar_url
UPDATE public.courses c
SET lecturer_name = p.nama_lengkap,
    lecturer_avatar_url = p.avatar_url,
    updated_at = now()
FROM public.profiles p
WHERE c.lecturer_id = p.id;

-- 3. Update trigger function on public.courses so INSERT/UPDATE always pulls lecturer_name & lecturer_avatar_url from public.profiles
CREATE OR REPLACE FUNCTION private.sync_course_lecturer_name()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF new.lecturer_id IS NOT NULL THEN
    SELECT p.nama_lengkap, p.avatar_url
    INTO new.lecturer_name, new.lecturer_avatar_url
    FROM public.profiles p
    WHERE p.id = new.lecturer_id;
  END IF;
  new.kode_mk := upper(trim(coalesce(new.kode_mk, '')));
  new.updated_at := now();
  RETURN new;
END;
$$;

-- 4. Add trigger on public.profiles so updating lecturer nama_lengkap or avatar_url propagates immediately to public.courses
CREATE OR REPLACE FUNCTION private.propagate_lecturer_profile_to_courses()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF new.nama_lengkap IS DISTINCT FROM old.nama_lengkap
     OR new.avatar_url IS DISTINCT FROM old.avatar_url THEN
    UPDATE public.courses
    SET lecturer_name = new.nama_lengkap,
        lecturer_avatar_url = new.avatar_url,
        updated_at = now()
    WHERE lecturer_id = new.id;
  END IF;
  RETURN new;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger
    WHERE tgrelid = 'public.profiles'::regclass
      AND tgname = 'trg_propagate_lecturer_profile_to_courses'
  ) THEN
    CREATE TRIGGER trg_propagate_lecturer_profile_to_courses
    AFTER UPDATE OF nama_lengkap, avatar_url ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION private.propagate_lecturer_profile_to_courses();
  END IF;
END $$;

-- 5. Allow authenticated users to read profiles (needed for realtime lecturer name & avatar in CourseDetailScreen)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policy
    WHERE polrelid = 'public.profiles'::regclass
      AND polname = 'Authenticated users read profiles'
  ) THEN
    CREATE POLICY "Authenticated users read profiles"
      ON public.profiles FOR SELECT
      TO authenticated
      USING (true);
  END IF;
END $$;

-- 6. Make profile-avatars bucket public with 15MB limit so avatar URLs are stable and don't flicker
UPDATE storage.buckets
SET public = true,
    file_size_limit = 15728640,
    allowed_mime_types = ARRAY['image/jpeg', 'image/png']
WHERE id = 'profile-avatars';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policy
    WHERE polrelid = 'storage.objects'::regclass
      AND polname = 'Anyone reads profile avatars'
  ) THEN
    CREATE POLICY "Anyone reads profile avatars"
      ON storage.objects FOR SELECT
      TO anon, authenticated
      USING (bucket_id = 'profile-avatars');
  END IF;
END $$;

-- 7. Enforce case-insensitive uniqueness on kode_mk
CREATE UNIQUE INDEX IF NOT EXISTS idx_courses_kode_mk_upper_unique
  ON public.courses (upper(trim(kode_mk)));

NOTIFY pgrst, 'reload schema';
