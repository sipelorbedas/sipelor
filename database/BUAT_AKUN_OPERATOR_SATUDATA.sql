-- ======================================================================
-- SIPELOR BEDAS - BUAT AKUN OPERATOR EKOSISTEM SATU DATA
-- ======================================================================
-- ⚠️ PENTING (Aturan Database PostgreSQL):
-- PostgreSQL melarang penambahan ENUM baru dan pemakaiannya di transaksi yang sama.
-- Oleh karena itu, jalankan secara bertahap (2 Langkah Singkat di bawah ini):
-- ======================================================================

-- ──────────────────────────────────────────────────────────────────────
-- 👉 LANGKAH 1: Jalankan baris di bawah ini DULU, lalu klik tombol "RUN"
-- ──────────────────────────────────────────────────────────────────────
ALTER TYPE user_role ADD VALUE IF NOT EXISTS 'operator_satudata';


-- ──────────────────────────────────────────────────────────────────────
-- 👉 LANGKAH 2: Setelah Langkah 1 selesai (Success), blok/jalankan script di bawah ini:
-- ──────────────────────────────────────────────────────────────────────
/*
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  new_uid      UUID := gen_random_uuid();
  login_email  TEXT := 'satudata@sipelor.go.id';
  login_name   TEXT := 'Operator Ekosistem Satu Data';
  login_user   TEXT := 'satudata';
  raw_pw       TEXT := 'SatuDataBedas2026!';
  enc_pw       TEXT;
BEGIN
  -- Hash password menggunakan bcrypt
  enc_pw := crypt(raw_pw, gen_salt('bf'));

  -- Update jika akun sudah ada
  IF EXISTS (SELECT 1 FROM auth.users WHERE email = login_email) THEN
    UPDATE auth.users 
    SET encrypted_password = enc_pw,
        raw_user_meta_data = jsonb_build_object(
          'full_name', login_name,
          'username',  login_user,
          'role',      'operator_satudata'
        ),
        updated_at = now()
    WHERE email = login_email;

    UPDATE public.profiles 
    SET role = 'operator_satudata'::user_role,
        full_name = login_name,
        username = login_user,
        updated_at = now()
    WHERE email = login_email;

    RAISE NOTICE '✅ Akun % berhasil diperbarui!', login_email;
    RETURN;
  END IF;

  -- Buat user baru di auth.users
  INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    is_super_admin,
    created_at,
    updated_at
  ) VALUES (
    '00000000-0000-0000-0000-000000000000',
    new_uid,
    'authenticated',
    'authenticated',
    login_email,
    enc_pw,
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    jsonb_build_object(
      'full_name', login_name,
      'username',  login_user,
      'role',      'operator_satudata'
    ),
    false,
    now(),
    now()
  );

  -- Buat profile di public.profiles
  INSERT INTO public.profiles (
    id, username, email, full_name, role, created_at, updated_at
  ) VALUES (
    new_uid,
    login_user,
    login_email,
    login_name,
    'operator_satudata'::user_role,
    now(),
    now()
  )
  ON CONFLICT (id) DO UPDATE
    SET role = 'operator_satudata'::user_role,
        full_name = EXCLUDED.full_name,
        username = EXCLUDED.username,
        updated_at = now();

  RAISE NOTICE '✅ Akun Operator Satu Data BERHASIL dibuat!';
  RAISE NOTICE '👉 Email: %', login_email;
  RAISE NOTICE '👉 Username: %', login_user;
  RAISE NOTICE '👉 Password: %', raw_pw;
  RAISE NOTICE '👉 Role: operator_satudata (Khusus Ekosistem Satu Data)';
END $$;
*/
