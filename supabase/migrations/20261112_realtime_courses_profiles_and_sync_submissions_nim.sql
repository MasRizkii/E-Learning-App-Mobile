-- Enable Realtime on courses and profiles, add lookup indexes, backfill
-- submission NIMs, and keep submissions & courses synced on profile changes.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'courses'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.courses;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'profiles'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.profiles;
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_courses_lecturer_id ON public.courses (lecturer_id);
CREATE INDEX IF NOT EXISTS idx_submissions_user_id ON public.submissions (user_id);
CREATE INDEX IF NOT EXISTS idx_submissions_course_code ON public.submissions (course_code);

UPDATE public.courses c
SET lecturer_name = p.nama_lengkap,
    lecturer_avatar_url = p.avatar_url,
    updated_at = now()
FROM public.profiles p
WHERE c.lecturer_id = p.id
  AND (
    c.lecturer_name IS DISTINCT FROM p.nama_lengkap
    OR c.lecturer_avatar_url IS DISTINCT FROM p.avatar_url
  );

UPDATE public.submissions s
SET student_name = coalesce(nullif(trim(p.nama_lengkap), ''), s.student_name),
    student_nim = coalesce(nullif(trim(p.nim), ''), s.student_nim),
    student_avatar = coalesce(p.avatar_url, s.student_avatar)
FROM public.profiles p
WHERE (s.user_id = p.id OR s.student_id = p.id::text)
  AND (
    s.student_nim IS DISTINCT FROM coalesce(nullif(trim(p.nim), ''), s.student_nim)
    OR s.student_name IS DISTINCT FROM coalesce(nullif(trim(p.nama_lengkap), ''), s.student_name)
    OR s.student_avatar IS DISTINCT FROM coalesce(p.avatar_url, s.student_avatar)
  );

CREATE OR REPLACE FUNCTION private.enforce_submission_owner()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  p public.profiles;
BEGIN
  SELECT * INTO p FROM public.profiles WHERE id = auth.uid();
  IF p.id IS NULL THEN
    RAISE EXCEPTION 'Profile tidak ditemukan';
  END IF;
  new.user_id := auth.uid();
  new.student_id := auth.uid()::text;
  new.student_name := p.nama_lengkap;
  new.student_nim := coalesce(p.nim, '');
  new.student_avatar := p.avatar_url;
  new.grade := null;
  new.feedback := null;
  new.graded_at := null;
  RETURN new;
END;
$$;

CREATE OR REPLACE FUNCTION private.propagate_profile_updates()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO ''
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

  IF new.nama_lengkap IS DISTINCT FROM old.nama_lengkap
     OR new.nim IS DISTINCT FROM old.nim
     OR new.avatar_url IS DISTINCT FROM old.avatar_url THEN
    UPDATE public.submissions
    SET student_name = coalesce(nullif(trim(new.nama_lengkap), ''), student_name),
        student_nim = coalesce(nullif(trim(new.nim), ''), ''),
        student_avatar = new.avatar_url
    WHERE user_id = new.id OR student_id = new.id::text;
  END IF;
  RETURN new;
END;
$$;

DROP TRIGGER IF EXISTS trg_propagate_lecturer_profile_to_courses ON public.profiles;
DROP TRIGGER IF EXISTS trg_propagate_profile_updates ON public.profiles;
CREATE TRIGGER trg_propagate_profile_updates
AFTER UPDATE OF nama_lengkap, nim, avatar_url ON public.profiles
FOR EACH ROW EXECUTE FUNCTION private.propagate_profile_updates();
