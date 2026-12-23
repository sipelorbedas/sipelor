-- =========================================================================
-- SQL Script: Direct User Password Reset (Without Email Verification)
-- For SIPELOR BEDAS
-- =========================================================================
--
-- Description:
-- This script creates a secure, definer-mode PostgreSQL function that enables
-- users to reset their passwords directly using their email or username.
-- It works by generating a salted bcrypt hash of the new password and directly
-- updating the auth.users table in Supabase.
--
-- How to apply:
-- 1. Go to your Supabase Dashboard (https://app.supabase.com)
-- 2. Select your project.
-- 3. Navigate to the SQL Editor from the left-hand sidebar.
-- 4. Click "New query", paste the entire contents of this file, and click "Run".
--

CREATE OR REPLACE FUNCTION public.reset_user_password_direct(
  input_identity text,
  new_password text
)
RETURNS jsonb AS $$
DECLARE
  target_user_id uuid;
  encrypted_pw text;
BEGIN
  -- 1. Search by email or username in public.profiles
  SELECT id INTO target_user_id 
  FROM public.profiles 
  WHERE email = input_identity OR username = input_identity 
  LIMIT 1;

  -- 2. If not found, try searching by username as OPD account (username@sipelor.go.id)
  IF target_user_id IS NULL THEN
    SELECT id INTO target_user_id 
    FROM public.profiles 
    WHERE email = input_identity || '@sipelor.go.id' 
    LIMIT 1;
  END IF;

  -- 3. If still not found, try searching in opd_organizations
  IF target_user_id IS NULL THEN
    SELECT id INTO target_user_id 
    FROM public.profiles 
    WHERE id IN (
      SELECT id FROM public.profiles WHERE id = (
        SELECT id FROM public.opd_organizations WHERE username = input_identity LIMIT 1
      )
    )
    LIMIT 1;
  END IF;

  -- 4. If target_user_id is still null, return error
  IF target_user_id IS NULL THEN
    RETURN jsonb_build_object(
      'success', false, 
      'message', 'Username atau Email tidak ditemukan'
    );
  END IF;

  -- 5. Encrypt new password using bcrypt (bf) via pgcrypto
  encrypted_pw := extensions.crypt(new_password, extensions.gen_salt('bf'));

  -- 6. Update auth.users password directly
  UPDATE auth.users 
  SET encrypted_password = encrypted_pw,
      updated_at = now()
  WHERE id = target_user_id;

  RETURN jsonb_build_object(
    'success', true, 
    'message', 'Password berhasil diubah secara langsung!'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execution permissions to public and authenticated users
GRANT EXECUTE ON FUNCTION public.reset_user_password_direct(text, text) TO anon;
GRANT EXECUTE ON FUNCTION public.reset_user_password_direct(text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reset_user_password_direct(text, text) TO service_role;
