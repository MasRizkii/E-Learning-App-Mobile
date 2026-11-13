-- The enrollment flag is safe to expose to authenticated students; the actual
-- enrollment secret is never returned by course catalogue queries.
ALTER TABLE public.courses
  ADD COLUMN IF NOT EXISTS enrollment_required boolean NOT NULL DEFAULT false;
