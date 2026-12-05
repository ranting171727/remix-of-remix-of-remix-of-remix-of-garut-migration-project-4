CREATE OR REPLACE FUNCTION public.ggs_receive_booking(payload jsonb, ip_hash text) RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE rate_data jsonb; hits integer; rate_key text;
BEGIN
  IF length(ip_hash) <> 64 OR payload->>'sumber' <> 'web' OR payload->>'status' <> 'baru' THEN RAISE EXCEPTION 'invalid booking'; END IF;
  rate_key := 'booking-rate:' || ip_hash;
  PERFORM pg_advisory_xact_lock(hashtextextended(rate_key, 0));
  IF EXISTS (SELECT 1 FROM public.ggs_cms WHERE key = 'booking:' || (payload->>'id')) THEN RETURN true; END IF;
  SELECT data INTO rate_data FROM public.ggs_cms WHERE key = rate_key AND updated_at > now() - interval '15 minutes';
  hits := COALESCE((rate_data->>'hits')::integer, 0);
  IF hits >= 5 THEN RETURN false; END IF;
  INSERT INTO public.ggs_cms(key, data, updated_at) VALUES (rate_key, jsonb_build_object('hits', hits + 1), now()) ON CONFLICT(key) DO UPDATE SET data = EXCLUDED.data, updated_at = EXCLUDED.updated_at;
  INSERT INTO public.ggs_cms(key, data, updated_at) VALUES ('booking:' || (payload->>'id'), payload, now());
  RETURN true;
END;
$$;
REVOKE ALL ON FUNCTION public.ggs_receive_booking(jsonb, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.ggs_receive_booking(jsonb, text) TO service_role;