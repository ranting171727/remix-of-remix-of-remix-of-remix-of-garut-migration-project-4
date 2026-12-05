DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'on_auth_user_confirmed_grant_admin') THEN
    CREATE TRIGGER on_auth_user_confirmed_grant_admin
    AFTER INSERT OR UPDATE OF email_confirmed_at ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.grant_allowlisted_admin();
  END IF;
END $$;