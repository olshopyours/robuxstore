-- =====================================================================
-- SETUP LENGKAP SEMUA TABEL, RLS POLICIES, STORAGE & RPC (PIXELSTORE)
-- =====================================================================

-- 1. Pastikan baris pengaturan toko (id = 1) tersedia
INSERT INTO public.store_settings (id, store_name, marquee_text, wa_admin, primary_color, secondary_color, bg_color)
VALUES (
  1,
  'PIXELSTORE',
  '🔥 PROMO ROBUX MURAH & CEPAT • PROSES 1-5 MENIT • 100% AMAN & GARANSI 🔥',
  '6281234567890',
  '#00ff88',
  '#ffcc00',
  '#0f0f1a'
)
ON CONFLICT (id) DO NOTHING;

-- 2. Berikan izin akses schema & tabel ke role anon (pengunjung) dan authenticated (Admin1 & Owner)
GRANT USAGE ON SCHEMA public TO anon, authenticated;

GRANT SELECT ON TABLE public.products TO anon;
GRANT ALL ON TABLE public.products TO authenticated;

GRANT SELECT ON TABLE public.store_settings TO anon;
GRANT ALL ON TABLE public.store_settings TO authenticated;

GRANT SELECT ON TABLE public.payment_methods TO anon;
GRANT ALL ON TABLE public.payment_methods TO authenticated;

GRANT SELECT ON TABLE public.promos TO anon;
GRANT ALL ON TABLE public.promos TO authenticated;

GRANT SELECT, INSERT, UPDATE ON TABLE public.orders TO anon;
GRANT ALL ON TABLE public.orders TO authenticated;

REVOKE ALL ON TABLE public.customers FROM anon;
GRANT SELECT, UPDATE ON TABLE public.customers TO authenticated;

-- 3. Aktifkan RLS & Buat Policy untuk PRODUCTS
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read active products" ON public.products;
CREATE POLICY "Public read active products"
ON public.products FOR SELECT
TO anon
USING (is_active = true);

DROP POLICY IF EXISTS "Staff full access products" ON public.products;
CREATE POLICY "Staff full access products"
ON public.products FOR ALL
TO authenticated
USING (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid))
WITH CHECK (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid));

-- 4. Aktifkan RLS & Buat Policy untuk STORE_SETTINGS
ALTER TABLE public.store_settings ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read store_settings" ON public.store_settings;
CREATE POLICY "Public read store_settings"
ON public.store_settings FOR SELECT
TO anon
USING (true);

DROP POLICY IF EXISTS "Staff full access store_settings" ON public.store_settings;
CREATE POLICY "Staff full access store_settings"
ON public.store_settings FOR ALL
TO authenticated
USING (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid))
WITH CHECK (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid));

-- 5. Aktifkan RLS & Buat Policy untuk PAYMENT_METHODS
ALTER TABLE public.payment_methods ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read active payment_methods" ON public.payment_methods;
CREATE POLICY "Public read active payment_methods"
ON public.payment_methods FOR SELECT
TO anon
USING (is_active = true);

DROP POLICY IF EXISTS "Staff full access payment_methods" ON public.payment_methods;
CREATE POLICY "Staff full access payment_methods"
ON public.payment_methods FOR ALL
TO authenticated
USING (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid))
WITH CHECK (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid));

-- 6. Aktifkan RLS & Buat Policy untuk PROMOS
ALTER TABLE public.promos ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read active promos" ON public.promos;
CREATE POLICY "Public read active promos"
ON public.promos FOR SELECT
TO anon
USING (is_active = true);

DROP POLICY IF EXISTS "Staff full access promos" ON public.promos;
CREATE POLICY "Staff full access promos"
ON public.promos FOR ALL
TO authenticated
USING (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid))
WITH CHECK (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid));

-- 7. Aktifkan RLS & Buat Policy untuk ORDERS
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public insert orders" ON public.orders;
CREATE POLICY "Public insert orders"
ON public.orders FOR INSERT
TO anon
WITH CHECK (true);

DROP POLICY IF EXISTS "Public read orders" ON public.orders;
CREATE POLICY "Public read orders"
ON public.orders FOR SELECT
TO anon
USING (true);

DROP POLICY IF EXISTS "Staff full access orders" ON public.orders;
CREATE POLICY "Staff full access orders"
ON public.orders FOR ALL
TO authenticated
USING (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid))
WITH CHECK (auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid));

-- 8. Aktifkan RLS & Buat Policy untuk CUSTOMERS (Khusus Owner)
ALTER TABLE public.customers ADD COLUMN IF NOT EXISTS must_change_password BOOLEAN DEFAULT FALSE;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Owner full access customers" ON public.customers;
CREATE POLICY "Owner full access customers"
ON public.customers FOR ALL
TO authenticated
USING (auth.uid() = '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid)
WITH CHECK (auth.uid() = '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid);

-- 9. Storage Bucket & Policy (store-assets)
INSERT INTO storage.buckets (id, name, public)
VALUES ('store-assets', 'store-assets', true)
ON CONFLICT (id) DO UPDATE SET public = true;

DROP POLICY IF EXISTS "Public read store-assets" ON storage.objects;
CREATE POLICY "Public read store-assets"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'store-assets');

DROP POLICY IF EXISTS "Staff manage store-assets" ON storage.objects;
CREATE POLICY "Staff manage store-assets"
ON storage.objects FOR ALL
TO authenticated
USING (
  bucket_id = 'store-assets'
  AND auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid)
)
WITH CHECK (
  bucket_id = 'store-assets'
  AND auth.uid() IN ('f90041dd-ac6b-4edf-b64a-6ad550ce8d50'::uuid, '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid)
);

-- 10. RPC Functions untuk Pelanggan & Owner
CREATE OR REPLACE FUNCTION public.register_customer(
  p_name TEXT,
  p_email TEXT,
  p_phone TEXT,
  p_password TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_row public.customers;
BEGIN
  IF EXISTS (SELECT 1 FROM public.customers WHERE lower(email) = lower(trim(p_email))) THEN
    RAISE EXCEPTION 'Email sudah terdaftar!';
  END IF;

  INSERT INTO public.customers (name, email, phone, password, must_change_password)
  VALUES (trim(p_name), lower(trim(p_email)), trim(p_phone), p_password, FALSE)
  RETURNING * INTO v_row;

  RETURN jsonb_build_object(
    'id', v_row.id,
    'name', v_row.name,
    'email', v_row.email,
    'phone', v_row.phone,
    'must_change_password', v_row.must_change_password
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.login_customer(
  p_email TEXT,
  p_password TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_row public.customers;
BEGIN
  SELECT * INTO v_row
  FROM public.customers
  WHERE lower(email) = lower(trim(p_email))
    AND password = p_password;

  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  RETURN jsonb_build_object(
    'id', v_row.id,
    'name', v_row.name,
    'email', v_row.email,
    'phone', v_row.phone,
    'must_change_password', v_row.must_change_password
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.update_customer_password(
  p_id UUID,
  p_new_password TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_row public.customers;
BEGIN
  UPDATE public.customers
  SET password = p_new_password,
      must_change_password = FALSE
  WHERE id = p_id
  RETURNING * INTO v_row;

  RETURN jsonb_build_object(
    'id', v_row.id,
    'name', v_row.name,
    'email', v_row.email,
    'phone', v_row.phone,
    'must_change_password', FALSE
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.owner_reset_customer_password(p_id UUID)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_temp_pass TEXT;
BEGIN
  IF auth.uid() <> '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid THEN
    RAISE EXCEPTION 'Akses ditolak: Hanya Owner yang dapat mereset password.';
  END IF;

  v_temp_pass := concat('PX-', upper(substring(md5(random()::text) from 1 for 6)));

  UPDATE public.customers
  SET password = v_temp_pass,
      must_change_password = TRUE
  WHERE id = p_id;

  RETURN v_temp_pass;
END;
$$;

GRANT EXECUTE ON FUNCTION public.register_customer(TEXT, TEXT, TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.login_customer(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.update_customer_password(UUID, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.owner_reset_customer_password(UUID) TO authenticated;
