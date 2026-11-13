-- Keep the client streams in sync after a task is submitted or a lecturer
-- changes course material. RLS still determines which rows each user receives.
ALTER PUBLICATION supabase_realtime ADD TABLE public.submissions;
ALTER PUBLICATION supabase_realtime ADD TABLE public.course_materials;
