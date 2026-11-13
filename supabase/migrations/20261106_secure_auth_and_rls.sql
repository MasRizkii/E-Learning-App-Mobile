-- Apply after 20261105_submissions_and_materials.sql.
-- Auth identities and roles are server-owned; clients never choose their role.
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  identifier_id TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL DEFAULT '',
  nama_lengkap TEXT NOT NULL DEFAULT '',
  role TEXT NOT NULL DEFAULT 'mahasiswa'
    CHECK (role IN ('mahasiswa', 'dosen')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.submissions ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

CREATE OR REPLACE FUNCTION public.has_role(required_role TEXT)
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$ SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = required_role) $$;

CREATE OR REPLACE FUNCTION public.create_profile_for_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, email, nama_lengkap, identifier_id)
  VALUES (NEW.id, COALESCE(NEW.email, ''), COALESCE(NEW.raw_user_meta_data->>'nama_lengkap', ''), COALESCE(NEW.raw_user_meta_data->>'identifier_id', ''))
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.create_profile_for_user();

-- Do not trust student identity or grading fields supplied by a mobile client.
CREATE OR REPLACE FUNCTION public.enforce_submission_owner()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE profile_row public.profiles;
BEGIN
  IF TG_OP = 'INSERT' THEN
    SELECT * INTO profile_row FROM public.profiles WHERE id = auth.uid();
    IF profile_row.id IS NULL THEN RAISE EXCEPTION 'Profile tidak ditemukan'; END IF;
    NEW.user_id := auth.uid();
    NEW.student_id := auth.uid()::text;
    NEW.student_name := profile_row.nama_lengkap;
    NEW.student_nim := profile_row.identifier_id;
    NEW.grade := NULL;
    NEW.feedback := NULL;
    NEW.graded_at := NULL;
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS enforce_submission_owner ON public.submissions;
CREATE TRIGGER enforce_submission_owner BEFORE INSERT ON public.submissions
FOR EACH ROW EXECUTE FUNCTION public.enforce_submission_owner();

-- Existing unrestricted policies must be removed before the restrictive rules below.
DROP POLICY IF EXISTS "Allow public read access to submissions" ON public.submissions;
DROP POLICY IF EXISTS "Allow public insert to submissions" ON public.submissions;
DROP POLICY IF EXISTS "Allow public update to submissions" ON public.submissions;
DROP POLICY IF EXISTS "Allow public read access to course_materials" ON public.course_materials;
DROP POLICY IF EXISTS "Allow public insert/update to course_materials" ON public.course_materials;

CREATE POLICY "Users read own profile" ON public.profiles FOR SELECT TO authenticated USING (id = auth.uid());
CREATE POLICY "Students read own submissions; lecturers read course submissions" ON public.submissions
  FOR SELECT TO authenticated USING (user_id = auth.uid() OR public.has_role('dosen'));
CREATE POLICY "Students submit only as themselves" ON public.submissions
  FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid() AND public.has_role('mahasiswa'));
CREATE POLICY "Lecturers grade submissions" ON public.submissions
  FOR UPDATE TO authenticated USING (public.has_role('dosen')) WITH CHECK (public.has_role('dosen'));
CREATE POLICY "Authenticated users read materials" ON public.course_materials
  FOR SELECT TO authenticated USING (true);
CREATE POLICY "Lecturers manage materials" ON public.course_materials
  FOR ALL TO authenticated USING (public.has_role('dosen')) WITH CHECK (public.has_role('dosen'));

-- Reject legacy seed rows without an authenticated owner from client views.
CREATE INDEX IF NOT EXISTS idx_submissions_user_id ON public.submissions(user_id);
