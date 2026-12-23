-- ======================================================================
-- LANGKAH 2: Jalankan ini SETELAH Langkah 1 sukses dijalankan
-- ======================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  new_uid      UUID := gen_random_uuid();
  login_email  TEXT := 'satudata@sipelor.go.id';
  login_name   TEXT := 'Operator Ekosistem Satu Data';
  login_user   TEXT := 'satudata';
  raw_pw       TEXT := 'SatuDataBedas2026!';
  enc_pw       TEXT;
  v_uid        UUID;
BEGIN
  enc_pw := crypt(raw_pw, gen_salt('bf'));

  SELECT id INTO v_uid FROM auth.users WHERE email = login_email LIMIT 1;

  IF v_uid IS NOT NULL THEN
    UPDATE auth.users 
    SET encrypted_password          = enc_pw,
        email_confirmed_at          = COALESCE(email_confirmed_at, now()),
        confirmation_token          = COALESCE(confirmation_token, ''),
        recovery_token              = COALESCE(recovery_token, ''),
        email_change_token_new      = COALESCE(email_change_token_new, ''),
        email_change                = COALESCE(email_change, ''),
        phone_change                = COALESCE(phone_change, ''),
        phone_change_token          = COALESCE(phone_change_token, ''),
        email_change_token_current  = COALESCE(email_change_token_current, ''),
        reauthentication_token      = COALESCE(reauthentication_token, ''),
        email_change_confirm_status = COALESCE(email_change_confirm_status, 0),
        raw_app_meta_data           = '{"provider":"email","providers":["email"]}'::jsonb,
        raw_user_meta_data          = jsonb_build_object(
                                        'full_name', login_name,
                                        'username',  login_user,
                                        'role',      'operator_satudata'
                                      ),
        aud                         = 'authenticated',
        role                        = 'authenticated',
        is_sso_user                 = COALESCE(is_sso_user, false),
        is_anonymous                = COALESCE(is_anonymous, false),
        updated_at                  = now()
    WHERE id = v_uid;

    UPDATE public.profiles 
    SET role = 'operator_satudata'::user_role,
        full_name = login_name,
        username = login_user,
        updated_at = now()
    WHERE id = v_uid;

    RAISE NOTICE '✅ Akun % berhasil diperbarui & token GoTrue dibersihkan!', login_email;
    RETURN;
  END IF;

  -- Buat user baru di auth.users dengan SEMUA kolom wajib Supabase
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
    '00000000-0000-0000-0000-000000000000',
    new_uid,
    'authenticated',
    'authenticated',
    login_email,
    enc_pw,
    now(),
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
      'role',      'operator_satudata'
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
