-- ======================================================================
-- SIPELOR BEDAS - SQL Script: Buat Akun Operator
-- ======================================================================
-- Jalankan skrip ini di SQL Editor Supabase Anda untuk membuat
-- akun Operator yang memiliki akses manajemen harian dan verifikasi pembayaran.
-- ======================================================================

-- Pastikan extension pgcrypto aktif untuk enkripsi password bcrypt
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  new_uid      UUID := gen_random_uuid();
  login_email  TEXT := 'operator@sipelor.go.id'; -- Silakan ubah email di sini jika perlu
  login_name   TEXT := 'Operator SIPELOR';       -- Silakan ubah nama di sini jika perlu
  login_user   TEXT := 'operator_sipelor';       -- Silakan ubah username di sini jika perlu
  raw_pw       TEXT := 'Operator123!@';          -- Silakan ubah password di sini jika perlu
  enc_pw       TEXT;
BEGIN
  -- 1. Cek apakah email sudah terdaftar di auth.users
  IF EXISTS (SELECT 1 FROM auth.users WHERE email = login_email) THEN
    RAISE NOTICE 'Akun dengan email % sudah terdaftar. Mengupdate role menjadi operator...', login_email;
    
    -- Update role di profiles menjadi operator
    UPDATE public.profiles 
    SET role = 'operator'::user_role, full_name = login_name, updated_at = now()
    WHERE email = login_email;
    
    -- Update role di staff menjadi operator
    UPDATE public.staff
    SET role = 'operator', name = login_name, is_active = true, updated_at = now()
    WHERE email = login_email;
    
    RETURN;
  END IF;

  -- 2. Hash password menggunakan bcrypt (gen_salt('bf'))
  enc_pw := crypt(raw_pw, gen_salt('bf'));

  -- 3. Insert ke tabel auth.users
  INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    invited_at,
    confirmation_token,
    confirmation_sent_at,
    recovery_token,
    recovery_sent_at,
    email_change_token_new,
    email_change,
    email_change_sent_at,
    last_sign_in_at,
    raw_app_meta_data,
    raw_user_meta_data,
    is_super_admin,
    created_at,
    updated_at,
    phone,
    phone_confirmed_at,
    phone_change,
    phone_change_token,
    phone_change_sent_at,
    email_change_token_current,
    email_change_confirm_status,
    banned_until,
    reauthentication_token,
    reauthentication_sent_at,
    is_sso_user,
    deleted_at,
    is_anonymous
  ) VALUES (
    '00000000-0000-0000-0000-000000000000', -- instance_id
    new_uid,
    'authenticated',
    'authenticated',
    login_email,
    enc_pw,
    now(),                                 -- email_confirmed_at (langsung terkonfirmasi)
    NULL,
    '',
    NULL,
    '',
    NULL,
    '',
    '',
    NULL,
    NULL,
    '{"provider":"email","providers":["email"]}'::jsonb,
    jsonb_build_object(
      'full_name', login_name,
      'username',  login_user,
      'role',      'operator'
    ),
    false,
    now(),
    now(),
    NULL,
    NULL,
    '',
    '',
    NULL,
    '',
    0,
    NULL,
    '',
    NULL,
    false,
    NULL,
    false
  );

  -- 4. Insert ke tabel public.profiles (tipe role wajib di-cast ke user_role karena bertipe ENUM)
  INSERT INTO public.profiles (
    id, username, email, full_name, role, created_at, updated_at
  ) VALUES (
    new_uid,
    login_user,
    login_email,
    login_name,
    'operator'::user_role,
    now(),
    now()
  )
  ON CONFLICT (id) DO UPDATE
    SET role = 'operator'::user_role,
        full_name = EXCLUDED.full_name,
        username = EXCLUDED.username,
        updated_at = now();

  -- 5. Insert ke tabel public.staff agar terdaftar sebagai bagian dari manajemen
  INSERT INTO public.staff (
    id, user_id, name, email, phone, role, assigned_venues, is_active, created_at, updated_at
  ) VALUES (
    gen_random_uuid(),
    new_uid,
    login_name,
    login_email,
    '081234567891',
    'operator',
    '{}',
    true,
    now(),
    now()
  )
  ON CONFLICT (email) DO UPDATE
    SET role = 'operator',
        name = EXCLUDED.name,
        is_active = true,
        updated_at = now();

  RAISE NOTICE '✅ Akun Operator berhasil dibuat dengan email: %', login_email;
END $$;
