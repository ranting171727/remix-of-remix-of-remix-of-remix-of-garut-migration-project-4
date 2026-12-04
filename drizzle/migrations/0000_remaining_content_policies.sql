CREATE POLICY "Admins manage kamus_sunda" ON public.kamus_sunda AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read kamus_sunda" ON public.kamus_sunda AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage kuliner" ON public.kuliner AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read kuliner" ON public.kuliner AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage media archive" ON public.media_archive AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Admins manage partners" ON public.partners AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read partners" ON public.partners AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage partnership proposals" ON public.partnership_proposals AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Anyone can propose a partnership" ON public.partnership_proposals AS PERMISSIVE FOR insert TO anon, authenticated  WITH CHECK (((char_length(btrim(brand_name)) >= 2) AND (char_length(btrim(brand_name)) <= 120) AND ((char_length(btrim(contact_name)) >= 2) AND (char_length(btrim(contact_name)) <= 100)) AND (char_length(email) <= 255) AND (email ~ '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$'::text) AND ((char_length(whatsapp) >= 9) AND (char_length(whatsapp) <= 16)) AND (whatsapp ~ '^[0-9+[:space:]-]+$'::text) AND (brand_category = ANY (ARRAY['Kuliner & F&B'::text, 'Kopi & Cafe'::text, 'Fashion & Apparel'::text, 'Kosmetik & Perawatan'::text, 'Ritel & UMKM'::text, 'Teknologi & Aplikasi'::text, 'Pendidikan & Sekolah'::text, 'Instansi & Pemerintah'::text, 'Media & Televisi'::text, 'Lainnya'::text])) AND ((char_length(btrim(collaboration_types)) >= 2) AND (char_length(btrim(collaboration_types)) <= 300)) AND (NOT (EXISTS ( SELECT 1
   FROM unnest(string_to_array(partnership_proposals.collaboration_types, ','::text)) picked(item)
  WHERE (btrim(picked.item) <> ALL (ARRAY['Sponsorship acara'::text, 'Sponsorship produk'::text, 'Booth & stand'::text, 'Kerja sama konten'::text, 'Media partner'::text, 'Hadiah & doorprize'::text, 'Lainnya'::text]))))) AND ((budget_range IS NULL) OR (budget_range = ANY (ARRAY['Belum ditentukan'::text, 'Barter produk / jasa'::text, 'Di bawah Rp 5 juta'::text, 'Rp 5 – 15 juta'::text, 'Rp 15 – 30 juta'::text, 'Di atas Rp 30 juta'::text]))) AND (char_length(COALESCE(message, ''::text)) <= 1500) AND (status = 'diajukan'::text)));
CREATE POLICY "Admins manage penginapan" ON public.penginapan AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read penginapan" ON public.penginapan AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage perlombaan" ON public.perlombaan AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read perlombaan" ON public.perlombaan AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage price_list" ON public.price_list AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read price_list" ON public.price_list AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage promo_banners" ON public.promo_banners AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read promo_banners" ON public.promo_banners AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage site_settings" ON public.site_settings AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Admins manage talents" ON public.talents AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read talents" ON public.talents AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage transportasi" ON public.transportasi AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read transportasi" ON public.transportasi AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage roles" ON public.user_roles AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Users read own roles" ON public.user_roles AS PERMISSIVE FOR select TO authenticated USING (((auth.uid() = user_id) OR has_role(auth.uid(), 'admin'::app_role)));
CREATE POLICY "Admins manage vouchers" ON public.vouchers AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read vouchers" ON public.vouchers AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage wisata" ON public.wisata AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));
CREATE POLICY "Public can read wisata" ON public.wisata AS PERMISSIVE FOR select TO anon, authenticated USING (true);
CREATE POLICY "Admins manage yearbook submissions" ON public.yearbook_photo_submissions AS PERMISSIVE FOR all TO authenticated USING (has_role(auth.uid(), 'admin'::app_role)) WITH CHECK (has_role(auth.uid(), 'admin'::app_role));

CREATE OR REPLACE FUNCTION public.grant_allowlisted_admin()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NEW.email_confirmed_at IS NOT NULL AND NEW.email IS NOT NULL
     AND EXISTS (SELECT 1 FROM public.admin_allowlist WHERE email = lower(NEW.email)) THEN
    INSERT INTO public.user_roles (user_id, role) VALUES (NEW.id, 'admin')
    ON CONFLICT (user_id, role) DO NOTHING;
  END IF;
  RETURN NEW;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.grant_allowlisted_admin() FROM PUBLIC, anon, authenticated;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'on_auth_user_confirmed_grant_admin') THEN
    CREATE TRIGGER on_auth_user_confirmed_grant_admin
    AFTER INSERT OR UPDATE OF email_confirmed_at ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.grant_allowlisted_admin();
  END IF;
END $$;