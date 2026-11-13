-- The previous policy queried public.profiles from inside a policy on the
-- same table, which causes PostgreSQL RLS infinite recursion at login.
DROP POLICY IF EXISTS profiles_select_policy ON public.profiles;
DROP POLICY IF EXISTS profiles_select_own ON public.profiles;

CREATE POLICY profiles_select_own
ON public.profiles
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = id);
