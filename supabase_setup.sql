-- =====================================================================
-- SETUP RLS & RPC AUTENTIKASI PELANGGAN + RESET PASSWORD OWNER (PIXELSTORE)
-- =====================================================================

-- 1. Aktifkan ekstensi enkripsi password
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2. Pastikan kolom must_change_password tersedia
ALTER TABLE public.customers 
ADD COLUMN IF NOT EXISTS must_change_password BOOLEAN DEFAULT FALSE;

-- 3. Aktifkan RLS & amankan akses tabel customers
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.customers FROM anon;
GRANT SELECT, UPDATE ON TABLE public.customers TO authenticated;

DROP POLICY IF EXISTS "Owner full access customers" ON public.customers;
CREATE POLICY "Owner full access customers"
ON public.customers
FOR ALL
TO authenticated
USING (auth.uid() = '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid)
WITH CHECK (auth.uid() = '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid);

-- 4. Fungsi RPC Registrasi Pelanggan (Password otomatis di-hash bcrypt)
CREATE OR REPLACE FUNCTION public.register_customer(
  p_name TEXT,
  p_email TEXT,
  p_phone TEXT,
  p_password TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_row public.customers;
BEGIN
  IF EXISTS (SELECT 1 FROM public.customers WHERE lower(email) = lower(trim(p_email))) THEN
    RAISE EXCEPTION 'Email sudah terdaftar!';
  END IF;

  INSERT INTO public.customers (name, email, phone, password, must_change_password)
  VALUES (
    trim(p_name),
    lower(trim(p_email)),
    trim(p_phone),
    crypt(p_password, gen_salt('bf')),
    FALSE
  )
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

-- 5. Fungsi RPC Login Pelanggan
CREATE OR REPLACE FUNCTION public.login_customer(
  p_email TEXT,
  p_password TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_row public.customers;
BEGIN
  SELECT * INTO v_row
  FROM public.customers
  WHERE lower(email) = lower(trim(p_email))
    AND password = crypt(p_password, password);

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

-- 6. Fungsi RPC Wajib Ganti Password Saat Login
CREATE OR REPLACE FUNCTION public.update_customer_password(
  p_id UUID,
  p_new_password TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_row public.customers;
BEGIN
  UPDATE public.customers
  SET password = crypt(p_new_password, gen_salt('bf')),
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

-- 7. Fungsi RPC Reset Password Acak Khusus Owner (admin.html)
CREATE OR REPLACE FUNCTION public.owner_reset_customer_password(p_id UUID)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_temp_pass TEXT;
BEGIN
  IF auth.uid() <> '440246d8-1c4c-42e4-9f40-2d3f84f16e7f'::uuid THEN
    RAISE EXCEPTION 'Akses ditolak: Hanya Owner yang dapat mereset password.';
  END IF;

  v_temp_pass := concat('PX-', upper(substring(md5(random()::text) from 1 for 6)));

  UPDATE public.customers
  SET password = crypt(v_temp_pass, gen_salt('bf')),
      must_change_password = TRUE
  WHERE id = p_id;

  RETURN v_temp_pass;
END;
$$;

-- 8. Berikan izin eksekusi fungsi ke publik & staff
GRANT EXECUTE ON FUNCTION public.register_customer(TEXT, TEXT, TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.login_customer(TEXT, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.update_customer_password(UUID, TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.owner_reset_customer_password(UUID) TO authenticated;
