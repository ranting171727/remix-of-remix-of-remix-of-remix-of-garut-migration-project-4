-- ===== Tim: identitas & peran =====
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username text NOT NULL UNIQUE,
  display_name text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users read own profile" ON public.profiles FOR SELECT TO authenticated USING (id = (select auth.uid()));

CREATE TABLE public.team_members (
  user_id uuid PRIMARY KEY,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.team_members TO authenticated;
GRANT ALL ON public.team_members TO service_role;
ALTER TABLE public.team_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users read own team membership" ON public.team_members FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

CREATE TABLE public.team_access_roles (
  user_id uuid PRIMARY KEY,
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('member', 'manager'))
);
GRANT SELECT ON public.team_access_roles TO authenticated;
GRANT ALL ON public.team_access_roles TO service_role;
ALTER TABLE public.team_access_roles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users read own team role" ON public.team_access_roles FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

CREATE OR REPLACE FUNCTION public.is_team_member()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT EXISTS (SELECT 1 FROM public.team_members WHERE user_id = auth.uid() AND active IS TRUE)
$$;
CREATE OR REPLACE FUNCTION public.is_team_manager()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT EXISTS (SELECT 1 FROM public.team_members WHERE user_id = auth.uid() AND active IS TRUE)
     AND EXISTS (SELECT 1 FROM public.team_access_roles WHERE user_id = auth.uid() AND role = 'manager')
$$;
REVOKE EXECUTE ON FUNCTION public.is_team_member() FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION public.is_team_manager() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_team_member() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.is_team_manager() TO authenticated, service_role;

-- ===== Tim: ruang kerja =====
CREATE TABLE public.team_people (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  position text NOT NULL DEFAULT '',
  joined_on date,
  status text NOT NULL DEFAULT 'active',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_private_details (
  id uuid PRIMARY KEY REFERENCES public.team_people(id) ON DELETE CASCADE,
  phone text NOT NULL DEFAULT '',
  email text NOT NULL DEFAULT '',
  address text NOT NULL DEFAULT '',
  birth_date date,
  notes text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text NOT NULL DEFAULT '',
  person_id uuid REFERENCES public.team_people(id) ON DELETE SET NULL,
  due_on date,
  priority text NOT NULL DEFAULT 'normal',
  status text NOT NULL DEFAULT 'todo',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_kpis (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  person_id uuid REFERENCES public.team_people(id) ON DELETE SET NULL,
  period text NOT NULL DEFAULT '',
  target numeric NOT NULL DEFAULT 0,
  actual numeric NOT NULL DEFAULT 0,
  unit text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL DEFAULT '',
  category text NOT NULL DEFAULT '',
  file_name text NOT NULL,
  file_path text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  author text NOT NULL DEFAULT '',
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  location text NOT NULL DEFAULT '',
  starts_at timestamptz NOT NULL,
  ends_at timestamptz,
  person_id uuid REFERENCES public.team_people(id) ON DELETE SET NULL,
  notes text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_payroll (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id uuid NOT NULL REFERENCES public.team_people(id) ON DELETE CASCADE,
  period text NOT NULL,
  base_amount numeric NOT NULL DEFAULT 0,
  allowance numeric NOT NULL DEFAULT 0,
  deduction numeric NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'pending',
  paid_on date,
  notes text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_certificates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id uuid NOT NULL REFERENCES public.team_people(id) ON DELETE CASCADE,
  title text NOT NULL DEFAULT '',
  issuer text NOT NULL DEFAULT '',
  issued_on date,
  file_name text NOT NULL,
  file_path text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_base_prices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sort_order integer NOT NULL DEFAULT 0,
  category text NOT NULL DEFAULT '',
  item text NOT NULL DEFAULT '',
  details text NOT NULL DEFAULT '',
  price numeric,
  unit text NOT NULL DEFAULT '',
  notes text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_client_packages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  client text NOT NULL DEFAULT '',
  pax integer NOT NULL,
  total numeric NOT NULL DEFAULT 0,
  facilities jsonb NOT NULL DEFAULT '[]'::jsonb,
  options jsonb NOT NULL DEFAULT '[]'::jsonb,
  access_hash text NOT NULL UNIQUE,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_worksheet_settings (
  id uuid PRIMARY KEY,
  data jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.team_worksheet_backups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payload jsonb NOT NULL,
  reason text NOT NULL DEFAULT 'manual',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX team_tasks_person_id_idx ON public.team_tasks (person_id);
CREATE INDEX team_kpis_person_id_idx ON public.team_kpis (person_id);
CREATE INDEX team_events_person_id_idx ON public.team_events (person_id);
CREATE INDEX team_payroll_person_id_idx ON public.team_payroll (person_id);
CREATE INDEX team_certificates_person_id_idx ON public.team_certificates (person_id);
CREATE INDEX team_worksheet_backups_created_at_idx ON public.team_worksheet_backups (created_at DESC);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.team_people, public.team_private_details, public.team_tasks, public.team_kpis,
  public.team_documents, public.team_messages, public.team_events, public.team_payroll, public.team_certificates,
  public.team_base_prices, public.team_client_packages, public.team_worksheet_settings TO authenticated;
GRANT SELECT ON public.team_worksheet_backups TO authenticated;
GRANT ALL ON public.team_people, public.team_private_details, public.team_tasks, public.team_kpis,
  public.team_documents, public.team_messages, public.team_events, public.team_payroll, public.team_certificates,
  public.team_base_prices, public.team_client_packages, public.team_worksheet_settings, public.team_worksheet_backups TO service_role;

ALTER TABLE public.team_people ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_private_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_kpis ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_payroll ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_base_prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_client_packages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_worksheet_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_worksheet_backups ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Team members manage people" ON public.team_people FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage tasks" ON public.team_tasks FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage kpis" ON public.team_kpis FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage documents" ON public.team_documents FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage messages" ON public.team_messages FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage events" ON public.team_events FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage certificates" ON public.team_certificates FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage base prices" ON public.team_base_prices FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage client packages" ON public.team_client_packages FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team members manage worksheet settings" ON public.team_worksheet_settings FOR ALL TO authenticated USING ((select public.is_team_member())) WITH CHECK ((select public.is_team_member()));
CREATE POLICY "Team managers manage payroll" ON public.team_payroll FOR ALL TO authenticated USING ((select public.is_team_manager())) WITH CHECK ((select public.is_team_manager()));
CREATE POLICY "Team managers manage private details" ON public.team_private_details FOR ALL TO authenticated USING ((select public.is_team_manager())) WITH CHECK ((select public.is_team_manager()));
CREATE POLICY "Team managers read worksheet backups" ON public.team_worksheet_backups FOR SELECT TO authenticated USING ((select public.is_team_manager()));

-- Paket klien dibuka dengan kode; hanya hash kode yang disimpan.
CREATE OR REPLACE FUNCTION public.open_team_client_package(code text)
RETURNS TABLE (id uuid, name text, client text, pax integer, total numeric, facilities jsonb, options jsonb)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT p.id, p.name, p.client, p.pax, p.total, p.facilities, p.options
    FROM public.team_client_packages p
   WHERE p.active IS TRUE
     AND char_length(coalesce(code, '')) BETWEEN 1 AND 200
     AND p.access_hash = encode(sha256(convert_to(code, 'UTF8')), 'hex')
   LIMIT 1
$$;
REVOKE EXECUTE ON FUNCTION public.open_team_client_package(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.open_team_client_package(text) TO anon, authenticated, service_role;

-- Cadangan lembar kerja tim.
CREATE OR REPLACE FUNCTION public.capture_team_worksheet_backup(reason_text text DEFAULT 'manual')
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
DECLARE
  new_id uuid;
  doc jsonb;
BEGIN
  SELECT jsonb_build_object(
    'format', 'nempo-team-worksheet',
    'version', 1,
    'createdAt', to_char(now() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
    'prices', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'id', p.id, 'sort_order', p.sort_order, 'category', p.category, 'item', p.item, 'details', p.details,
        'price', p.price, 'unit', p.unit, 'notes', p.notes,
        'created_at', to_char(p.created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
        'updated_at', to_char(p.updated_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')
      ) ORDER BY p.sort_order, p.created_at) FROM public.team_base_prices p), '[]'::jsonb),
    'packages', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'id', c.id, 'name', c.name, 'client', c.client, 'pax', c.pax, 'total', c.total,
        'facilities', c.facilities, 'options', c.options, 'access_hash', c.access_hash, 'active', c.active,
        'created_at', to_char(c.created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')
      ) ORDER BY c.created_at) FROM public.team_client_packages c), '[]'::jsonb),
    'settings', coalesce((SELECT s.data FROM public.team_worksheet_settings s ORDER BY s.updated_at DESC LIMIT 1), '{}'::jsonb)
  ) INTO doc;
  INSERT INTO public.team_worksheet_backups (payload, reason)
  VALUES (doc, left(coalesce(reason_text, 'manual'), 100))
  RETURNING id INTO new_id;
  RETURN new_id;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.capture_team_worksheet_backup(text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.capture_team_worksheet_backup(text) TO service_role;

CREATE OR REPLACE FUNCTION public.create_team_worksheet_backup()
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.is_team_manager() THEN
    RAISE EXCEPTION 'TEAM_MANAGER_REQUIRED' USING ERRCODE = '42501';
  END IF;
  RETURN public.capture_team_worksheet_backup('manual');
END;
$$;
REVOKE EXECUTE ON FUNCTION public.create_team_worksheet_backup() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_team_worksheet_backup() TO authenticated, service_role;

-- Pemulihan mengganti isi lembar kerja; cadangan otomatis dibuat lebih dulu.
CREATE OR REPLACE FUNCTION public.restore_team_worksheet_backup(document jsonb)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  IF NOT public.is_team_manager() THEN
    RAISE EXCEPTION 'TEAM_MANAGER_REQUIRED' USING ERRCODE = '42501';
  END IF;
  IF document IS NULL OR document->>'format' <> 'nempo-team-worksheet'
     OR jsonb_typeof(document->'prices') <> 'array' OR jsonb_typeof(document->'packages') <> 'array' THEN
    RAISE EXCEPTION 'INVALID_WORKSHEET_BACKUP' USING ERRCODE = '22023';
  END IF;
  PERFORM public.capture_team_worksheet_backup('before-restore');

  DELETE FROM public.team_base_prices WHERE id IS NOT NULL;
  DELETE FROM public.team_client_packages WHERE id IS NOT NULL;
  DELETE FROM public.team_worksheet_settings WHERE id IS NOT NULL;

  INSERT INTO public.team_base_prices (id, sort_order, category, item, details, price, unit, notes, created_at, updated_at)
  SELECT x.id, coalesce(x.sort_order, 0), coalesce(x.category, ''), coalesce(x.item, ''), coalesce(x.details, ''), x.price,
         coalesce(x.unit, ''), coalesce(x.notes, ''), coalesce(x.created_at, now()), coalesce(x.updated_at, now())
    FROM jsonb_to_recordset(document->'prices') AS x(id uuid, sort_order integer, category text, item text, details text,
         price numeric, unit text, notes text, created_at timestamptz, updated_at timestamptz);

  INSERT INTO public.team_client_packages (id, name, client, pax, total, facilities, options, access_hash, active, created_at)
  SELECT x.id, x.name, coalesce(x.client, ''), x.pax, coalesce(x.total, 0), coalesce(x.facilities, '[]'::jsonb),
         coalesce(x.options, '[]'::jsonb), x.access_hash, coalesce(x.active, true), coalesce(x.created_at, now())
    FROM jsonb_to_recordset(document->'packages') AS x(id uuid, name text, client text, pax integer, total numeric,
         facilities jsonb, options jsonb, access_hash text, active boolean, created_at timestamptz);

  INSERT INTO public.team_worksheet_settings (id, data)
  VALUES (gen_random_uuid(), coalesce(document->'settings', '{}'::jsonb));
END;
$$;
REVOKE EXECUTE ON FUNCTION public.restore_team_worksheet_backup(jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.restore_team_worksheet_backup(jsonb) TO authenticated, service_role;

-- ===== Isi halaman =====
CREATE TABLE public.page_content (
  key text PRIMARY KEY,
  data jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.page_content TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.page_content TO authenticated;
GRANT ALL ON public.page_content TO service_role;
ALTER TABLE public.page_content ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public can read page_content" ON public.page_content FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Admins insert page_content" ON public.page_content FOR INSERT TO authenticated WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins update page_content" ON public.page_content FOR UPDATE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'))) WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins delete page_content" ON public.page_content FOR DELETE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin')));

-- ===== Portofolio acara =====
CREATE TABLE public.portfolio_events (
  id bigint GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
  slug text NOT NULL UNIQUE,
  name text NOT NULL,
  location text NOT NULL DEFAULT '',
  start_date date NOT NULL,
  end_date date,
  badge text NOT NULL DEFAULT '',
  category text NOT NULL DEFAULT '',
  image_url text,
  thumb_url text,
  builtin_poster text,
  link text,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX portfolio_events_start_date_idx ON public.portfolio_events (start_date);
GRANT SELECT ON public.portfolio_events TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.portfolio_events TO authenticated;
GRANT ALL ON public.portfolio_events TO service_role;
ALTER TABLE public.portfolio_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public reads active portfolio events" ON public.portfolio_events FOR SELECT TO anon USING (active IS TRUE);
CREATE POLICY "Signed-in read portfolio events" ON public.portfolio_events FOR SELECT TO authenticated USING (active IS TRUE OR (select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins insert portfolio events" ON public.portfolio_events FOR INSERT TO authenticated WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins update portfolio events" ON public.portfolio_events FOR UPDATE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'))) WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins delete portfolio events" ON public.portfolio_events FOR DELETE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin')));

-- Kunci poster bawaan yang disembunyikan admin, tanpa membuka baris nonaktif.
CREATE OR REPLACE FUNCTION public.hidden_portfolio_event_keys()
RETURNS text[] LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT coalesce(array_agg(builtin_poster), '{}'::text[])
    FROM public.portfolio_events
   WHERE active IS NOT TRUE AND builtin_poster IS NOT NULL
$$;
REVOKE EXECUTE ON FUNCTION public.hidden_portfolio_event_keys() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.hidden_portfolio_event_keys() TO anon, authenticated, service_role;

-- ===== GGS =====
CREATE TABLE public.ggs_cms (
  key text PRIMARY KEY,
  data jsonb NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.ggs_cms TO authenticated;
GRANT ALL ON public.ggs_cms TO service_role;
ALTER TABLE public.ggs_cms ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins manage ggs_cms" ON public.ggs_cms FOR ALL TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'))) WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));

-- Transaksi kasir: hanya lewat server GGS (service role); tidak ada kebijakan untuk akun mana pun.
CREATE TABLE public.ggs_sales (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  studio text NOT NULL,
  customer text NOT NULL DEFAULT '',
  customer_wa text NOT NULL DEFAULT '',
  staff_id text NOT NULL DEFAULT '',
  items jsonb NOT NULL,
  total bigint NOT NULL,
  paid bigint NOT NULL,
  payment text NOT NULL,
  note text NOT NULL DEFAULT '',
  discount_id text,
  share_type text NOT NULL DEFAULT '',
  share_value numeric NOT NULL DEFAULT 0,
  share_amount bigint NOT NULL DEFAULT 0
);
COMMENT ON COLUMN public.ggs_sales.customer_wa IS 'Optional normalized WhatsApp number; only transactions with a valid number qualify for customer loyalty points.';
CREATE INDEX ggs_sales_created_at_idx ON public.ggs_sales (created_at);
GRANT ALL ON public.ggs_sales TO service_role;
ALTER TABLE public.ggs_sales ENABLE ROW LEVEL SECURITY;

-- ===== Donasi bibit =====
CREATE TABLE public.donasi_bibit (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kode text NOT NULL UNIQUE,
  nama text NOT NULL,
  whatsapp text NOT NULL,
  jenis_bibit text NOT NULL,
  jumlah integer NOT NULL CHECK (jumlah > 0),
  catatan text,
  status text NOT NULL DEFAULT 'terdaftar' CHECK (status IN ('terdaftar', 'disalurkan', 'ditanam', 'dipantau')),
  lokasi_tanam text,
  catatan_tim text,
  dibuat timestamptz NOT NULL DEFAULT now(),
  diperbarui timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX donasi_bibit_whatsapp_idx ON public.donasi_bibit (whatsapp);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.donasi_bibit TO authenticated;
GRANT ALL ON public.donasi_bibit TO service_role;
ALTER TABLE public.donasi_bibit ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins manage donasi_bibit" ON public.donasi_bibit FOR ALL TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'))) WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));

CREATE OR REPLACE FUNCTION public.cek_donasi_bibit(_kode text)
RETURNS TABLE (kode text, nama text, jenis_bibit text, jumlah integer, status text, lokasi_tanam text, catatan_tim text, dibuat timestamptz, diperbarui timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT d.kode, d.nama, d.jenis_bibit, d.jumlah, d.status, d.lokasi_tanam, d.catatan_tim, d.dibuat, d.diperbarui
    FROM public.donasi_bibit d
   WHERE d.kode = upper(btrim(coalesce(_kode, '')))
   LIMIT 1
$$;

-- Papan peringkat: satu baris per nomor WhatsApp, nama disamarkan (kata pertama + inisial).
CREATE OR REPLACE FUNCTION public.peringkat_donasi_bibit(_batas integer DEFAULT 10)
RETURNS TABLE (peringkat integer, nama text, jumlah bigint, donasi bigint, terakhir timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  WITH per_donor AS (
    SELECT d.whatsapp,
           sum(d.jumlah)::bigint AS jumlah,
           count(*)::bigint AS donasi,
           max(d.dibuat) AS terakhir,
           (array_agg(btrim(regexp_replace(d.nama, '\s+', ' ', 'g')) ORDER BY d.dibuat DESC))[1] AS nama_asli
      FROM public.donasi_bibit d
     GROUP BY d.whatsapp
  ), samar AS (
    SELECT p.jumlah, p.donasi, p.terakhir,
           split_part(p.nama_asli, ' ', 1) || coalesce((
             SELECT string_agg(' ' || upper(left(k.kata, 1)) || '.', '' ORDER BY k.urut)
               FROM unnest(string_to_array(p.nama_asli, ' ')) WITH ORDINALITY AS k(kata, urut)
              WHERE k.urut > 1 AND k.kata <> ''), '') AS nama
      FROM per_donor p
  )
  SELECT (row_number() OVER (ORDER BY s.jumlah DESC, s.donasi ASC, s.nama ASC))::integer AS peringkat,
         s.nama, s.jumlah, s.donasi, s.terakhir
    FROM samar s
   ORDER BY 1
   LIMIT least(greatest(coalesce(_batas, 10), 1), 50)
$$;

CREATE OR REPLACE FUNCTION public.ringkasan_donasi_bibit()
RETURNS TABLE (total_bibit bigint, total_donasi bigint, total_donor bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT coalesce(sum(d.jumlah), 0)::bigint, count(*)::bigint, count(DISTINCT d.whatsapp)::bigint
    FROM public.donasi_bibit d
$$;
REVOKE EXECUTE ON FUNCTION public.cek_donasi_bibit(text) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.peringkat_donasi_bibit(integer) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.ringkasan_donasi_bibit() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.cek_donasi_bibit(text) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.peringkat_donasi_bibit(integer) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ringkasan_donasi_bibit() TO anon, authenticated, service_role;

-- ===== Pendaftaran lomba =====
CREATE TABLE public.lomba_pendaftaran (
  id bigint GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
  lomba_slug text NOT NULL,
  kategori text NOT NULL,
  nama_lengkap text NOT NULL,
  usia smallint NOT NULL,
  alamat text NOT NULL,
  asal text,
  whatsapp text NOT NULL,
  musik_path text NOT NULL,
  musik_nama text NOT NULL,
  musik_mime text NOT NULL,
  foto_path text NOT NULL,
  foto_mime text NOT NULL,
  status text NOT NULL DEFAULT 'menunggu_bayar',
  catatan text,
  gelombang smallint,
  biaya integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT lomba_pendaftaran_slug_ok CHECK (lomba_slug = 'pasanggiri-jaipong'),
  CONSTRAINT lomba_pendaftaran_kategori_ok CHECK (kategori IN ('tk', 'sd-1-3', 'sd-4-6', 'smp-sma')),
  CONSTRAINT lomba_pendaftaran_nama_ok CHECK (char_length(btrim(nama_lengkap)) BETWEEN 2 AND 100),
  CONSTRAINT lomba_pendaftaran_usia_ok CHECK (usia BETWEEN 3 AND 25),
  CONSTRAINT lomba_pendaftaran_alamat_ok CHECK (char_length(btrim(alamat)) BETWEEN 5 AND 300),
  CONSTRAINT lomba_pendaftaran_asal_ok CHECK (asal IS NULL OR char_length(asal) <= 100),
  CONSTRAINT lomba_pendaftaran_wa_ok CHECK (char_length(whatsapp) BETWEEN 9 AND 20 AND whatsapp ~ '^[0-9+[:space:]-]+$'),
  CONSTRAINT lomba_pendaftaran_musik_ok CHECK (musik_path LIKE 'musik/%' AND char_length(musik_nama) <= 200),
  CONSTRAINT lomba_pendaftaran_foto_ok CHECK (foto_path LIKE 'foto/%' AND foto_mime IN ('image/jpeg', 'image/png', 'image/webp')),
  CONSTRAINT lomba_pendaftaran_status_ok CHECK (status IN ('menunggu_bayar', 'terkonfirmasi', 'ditolak')),
  CONSTRAINT lomba_pendaftaran_catatan_ok CHECK (catatan IS NULL OR char_length(catatan) <= 500),
  CONSTRAINT lomba_pendaftaran_gelombang_ok CHECK (gelombang IS NULL OR gelombang BETWEEN 1 AND 3),
  CONSTRAINT lomba_pendaftaran_biaya_ok CHECK (biaya IS NULL OR biaya BETWEEN 0 AND 10000000)
);
CREATE INDEX lomba_pendaftaran_kategori_idx ON public.lomba_pendaftaran (lomba_slug, kategori);

GRANT SELECT, UPDATE, DELETE ON public.lomba_pendaftaran TO authenticated;
GRANT ALL ON public.lomba_pendaftaran TO service_role;

ALTER TABLE public.lomba_pendaftaran ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins read lomba registrations" ON public.lomba_pendaftaran
  FOR SELECT TO authenticated USING (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins update lomba registrations" ON public.lomba_pendaftaran
  FOR UPDATE TO authenticated USING (public.has_role(auth.uid(), 'admin')) WITH CHECK (public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins delete lomba registrations" ON public.lomba_pendaftaran
  FOR DELETE TO authenticated USING (public.has_role(auth.uid(), 'admin'));

-- Kuota 25 peserta per kategori; pendaftar yang ditolak tidak dihitung.
CREATE OR REPLACE FUNCTION public.lomba_cek_kuota()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
DECLARE
  terisi integer;
BEGIN
  IF NEW.status = 'ditolak' THEN
    RETURN NEW;
  END IF;
  IF TG_OP = 'UPDATE' AND OLD.status <> 'ditolak' AND OLD.kategori = NEW.kategori THEN
    RETURN NEW;
  END IF;
  PERFORM pg_advisory_xact_lock(hashtext('lomba:' || NEW.lomba_slug || ':' || NEW.kategori));
  SELECT count(*) INTO terisi FROM public.lomba_pendaftaran
   WHERE lomba_slug = NEW.lomba_slug AND kategori = NEW.kategori AND status <> 'ditolak' AND id <> NEW.id;
  IF terisi >= 25 THEN
    RAISE EXCEPTION 'KUOTA_PENUH' USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.lomba_cek_kuota() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER lomba_pendaftaran_kuota
  BEFORE INSERT OR UPDATE OF status, kategori ON public.lomba_pendaftaran
  FOR EACH ROW EXECUTE FUNCTION public.lomba_cek_kuota();

-- ===== Berkas =====
CREATE POLICY "Admins read lomba files" ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'lomba-pendaftaran' AND public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins delete lomba files" ON storage.objects
  FOR DELETE TO authenticated
  USING (bucket_id = 'lomba-pendaftaran' AND public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Admins read event posters" ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'event-posters' AND public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins upload event posters" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'event-posters' AND public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins delete event posters" ON storage.objects
  FOR DELETE TO authenticated
  USING (bucket_id = 'event-posters' AND public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Admins read yearbook photos" ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'yearbook-moments' AND public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins delete yearbook photos" ON storage.objects
  FOR DELETE TO authenticated
  USING (bucket_id = 'yearbook-moments' AND public.has_role(auth.uid(), 'admin'));

CREATE POLICY "Team members read team documents" ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'team-documents' AND public.is_team_member());
CREATE POLICY "Team members upload team documents" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'team-documents' AND public.is_team_member());
CREATE POLICY "Team members delete team documents" ON storage.objects
  FOR DELETE TO authenticated
  USING (bucket_id = 'team-documents' AND public.is_team_member());