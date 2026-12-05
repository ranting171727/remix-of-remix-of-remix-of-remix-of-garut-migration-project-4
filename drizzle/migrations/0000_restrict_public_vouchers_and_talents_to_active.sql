ALTER POLICY "Public can read vouchers" ON public.vouchers USING (active IS TRUE);
ALTER POLICY "Public can read talents" ON public.talents USING (active IS TRUE);