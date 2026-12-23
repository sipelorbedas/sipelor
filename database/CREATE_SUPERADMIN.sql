-- ======================================================================
-- SIPELOR BEDAS - SQL Script: Buat Akun Superadmin Full Akses
-- ======================================================================
-- Jalankan skrip ini di SQL Editor Supabase Anda untuk membuat
-- akun Superadmin yang memiliki akses penuh ke dashboard admin.
-- ======================================================================

-- Pastikan extension pgcrypto aktif untuk enkripsi password bcrypt
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  new_uid      UUID := gen_random_uuid();
  login_email  TEXT := 'sipelorbandungkab@sipelor.go.id';
  login_name   TEXT := 'Superadmin SIPELOR';
  login_user   TEXT := 'superadmin_sipelor';
  raw_pw       TEXT := 'Superadmin123!@';
  enc_pw       TEXT;
BEGIN
  -- 1. Cek apakah email sudah terdaftar di auth.users
  IF EXISTS (SELECT 1 FROM auth.users WHERE email = login_email) THEN
    RAISE NOTICE 'Akun dengan email % sudah terdaftar. Mengupdate role menjadi superadmin...', login_email;
    
    -- Update role di profiles menjadi superadmin
    UPDATE public.profiles 
    SET role = 'superadmin', full_name = login_name, updated_at = now()
    WHERE email = login_email;
    
    -- Update role di staff menjadi admin
    UPDATE public.staff
    SET role = 'admin', name = login_name, is_active = true, updated_at = now()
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
      'role',      'superadmin'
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

  -- 4. Insert ke tabel public.profiles (tipe role wajib di-cast ke user_role jika bertipe ENUM)
  -- Catatan: Trigger handle_new_user mungkin secara otomatis membuat profile,
  -- oleh karena itu kita gunakan ON CONFLICT DO UPDATE untuk sinkronisasi role.
  INSERT INTO public.profiles (
    id, username, email, full_name, role, created_at, updated_at
  ) VALUES (
    new_uid,
    login_user,
    login_email,
    login_name,
    'superadmin'::user_role,
    now(),
    now()
  )
  ON CONFLICT (id) DO UPDATE
    SET role = 'superadmin'::user_role,
        full_name = EXCLUDED.full_name,
        username = EXCLUDED.username,
        updated_at = now();

  -- 5. Insert ke tabel public.staff agar admin terdaftar sebagai bagian dari manajemen
  INSERT INTO public.staff (
    id, user_id, name, email, phone, role, assigned_venues, is_active, created_at, updated_at
  ) VALUES (
    gen_random_uuid(),
    new_uid,
    login_name,
    login_email,
    '081234567890',
    'admin',
    '{}',
    true,
    now(),
    now()
  )
  ON CONFLICT (email) DO UPDATE
    SET role = 'admin',
        name = EXCLUDED.name,
        is_active = true,
        updated_at = now();

  RAISE NOTICE '✅ Akun Superadmin berhasil dibuat dengan email: %', login_email;
END $$;
