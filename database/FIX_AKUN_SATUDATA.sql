-- ======================================================================
-- SIPELOR BEDAS - SQL Script: Perbaikan Akun Operator Satu Data
-- ======================================================================
-- Skrip ini memperbaiki error "Database error querying schema" dengan
-- memastikan semua token dan status wajib GoTrue terisi nilai default ('')
-- bukan NULL.
-- ======================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  target_email TEXT := 'satudata@sipelor.go.id';
  target_user  TEXT := 'satudata';
  target_name  TEXT := 'Operator Ekosistem Satu Data';
  target_pw    TEXT := 'SatuDataBedas2026!';
  enc_pw       TEXT;
  v_uid        UUID;
BEGIN
  enc_pw := crypt(target_pw, gen_salt('bf'));

  -- 1. Cek apakah akun sudah ada di auth.users
  SELECT id INTO v_uid FROM auth.users WHERE email = target_email LIMIT 1;

  IF v_uid IS NOT NULL THEN
    -- Update akun yang ada dan bersihkan semua nilai NULL pada kolom token GoTrue
    UPDATE auth.users
    SET
      encrypted_password          = enc_pw,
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
                                      'full_name', target_name,
                                      'username',  target_user,
                                      'role',      'operator_satudata'
                                    ),
      aud                         = 'authenticated',
      role                        = 'authenticated',
      is_sso_user                 = COALESCE(is_sso_user, false),
      is_anonymous                = COALESCE(is_anonymous, false),
      updated_at                  = now()
    WHERE id = v_uid;
    
    RAISE NOTICE '✅ auth.users untuk % berhasil diperbaiki dari NULL tokens!', target_email;
  ELSE
    -- Jika belum ada, buat baru dengan struktur lengkap persis CREATE_OPERATOR.sql
    v_uid := gen_random_uuid();
    INSERT INTO auth.users (
      instance_id, id, aud, role, email, encrypted_password,
      email_confirmed_at, invited_at, confirmation_token, confirmation_sent_at,
      recovery_token, recovery_sent_at,
      email_change_token_new, email_change, email_change_sent_at,
      last_sign_in_at, raw_app_meta_data, raw_user_meta_data,
      is_super_admin, created_at, updated_at,
      phone, phone_confirmed_at, phone_change, phone_change_token, phone_change_sent_at,
      email_change_token_current, email_change_confirm_status,
      banned_until, reauthentication_token, reauthentication_sent_at,
      is_sso_user, deleted_at, is_anonymous
    ) VALUES (
      '00000000-0000-0000-0000-000000000000',
      v_uid,
      'authenticated', 'authenticated',
      target_email,
      enc_pw,
      now(), NULL, '', NULL, '', NULL, '', '', NULL, NULL,
      '{"provider":"email","providers":["email"]}'::jsonb,
      jsonb_build_object('full_name', target_name, 'username', target_user, 'role', 'operator_satudata'),
      false, now(), now(),
      NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false
    );
    RAISE NOTICE '✅ auth.users baru untuk % berhasil dibuat!', target_email;
  END IF;

  -- 2. Pastikan record di public.profiles sinkron
  INSERT INTO public.profiles (
    id, username, email, full_name, role, created_at, updated_at
  ) VALUES (
    v_uid,
    target_user,
    target_email,
    target_name,
    'operator_satudata'::user_role,
    now(),
    now()
  )
  ON CONFLICT (id) DO UPDATE
    SET role       = 'operator_satudata'::user_role,
        username   = EXCLUDED.username,
        full_name  = EXCLUDED.full_name,
        email      = EXCLUDED.email,
        updated_at = now();

  RAISE NOTICE '✅ public.profiles untuk % berhasil disinkronkan!', target_user;
  RAISE NOTICE '══════════════════════════════════════════════════════';
  RAISE NOTICE '👉 Login Username : %', target_user;
  RAISE NOTICE '👉 Login Email    : %', target_email;
  RAISE NOTICE '👉 Password       : %', target_pw;
  RAISE NOTICE '👉 Role           : operator_satudata';
  RAISE NOTICE '══════════════════════════════════════════════════════';
END $$;
