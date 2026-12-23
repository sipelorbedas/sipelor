  -- ======================================================================
  -- SIPELOR BEDAS - SQL Migration: Tambah Role Staff
  -- ======================================================================
  -- Jalankan skrip ini di SQL Editor Supabase Anda untuk memperbarui
  -- constraint peran (role check constraint) dan trigger pembuat profile.
  -- ======================================================================

  -- 1. Tambah nilai ke enum user_role (jika ada)
  -- NOTE: ALTER TYPE ... ADD VALUE tidak bisa dijalankan di dalam blok DO $$ ... $$
  -- karena batasan transaksi PostgreSQL. Kita jalankan sebagai query terpisah di bawah:
  ALTER TYPE user_role ADD VALUE IF NOT EXISTS 'wasit';
  ALTER TYPE user_role ADD VALUE IF NOT EXISTS 'opd';
  ALTER TYPE user_role ADD VALUE IF NOT EXISTS 'staff';


  -- 2. Perbarui tabel public.profiles dan public.staff
  DO $$
  BEGIN
    -- A. Hapus CHECK constraint lama pada tabel profiles (jika ada)
    IF EXISTS (
      SELECT 1 FROM information_schema.table_constraints
      WHERE table_schema = 'public'
      AND table_name = 'profiles'
      AND constraint_name = 'profiles_role_check'
    ) THEN
      ALTER TABLE public.profiles DROP CONSTRAINT profiles_role_check;
    END IF;

    -- B. Jika profiles.role adalah tipe TEXT (bukan ENUM), tambahkan CHECK constraint baru
    IF NOT EXISTS (
      SELECT 1 FROM pg_type t 
      JOIN pg_attribute a ON a.atttypid = t.oid 
      JOIN pg_class c ON c.oid = a.attrelid
      WHERE c.relname = 'profiles' 
      AND a.attname = 'role' 
      AND t.typname = 'user_role'
    ) THEN
      ALTER TABLE public.profiles 
        ADD CONSTRAINT profiles_role_check 
        CHECK (role IN ('user', 'admin', 'superadmin', 'manager', 'operator', 'wasit', 'opd', 'staff'));
      RAISE NOTICE 'CHECK constraint profiles_role_check berhasil ditambahkan (kolom bertipe TEXT)';
    ELSE
      RAISE NOTICE 'Kolom profiles.role menggunakan tipe ENUM user_role - tidak memerlukan CHECK constraint tambahan';
    END IF;

    -- C. Perbarui CHECK constraint pada tabel public.staff untuk mendukung role 'staff'
    IF EXISTS (
      SELECT 1 FROM information_schema.table_constraints
      WHERE table_schema = 'public'
      AND table_name = 'staff'
      AND constraint_name = 'staff_role_check'
    ) THEN
      ALTER TABLE public.staff DROP CONSTRAINT staff_role_check;
    END IF;

    ALTER TABLE public.staff 
      ADD CONSTRAINT staff_role_check 
      CHECK (role IN ('admin', 'operator', 'manager', 'staff'));

    RAISE NOTICE 'CHECK constraint staff_role_check berhasil diperbarui';
  END $$;


  -- 3. Perbarui fungsi trigger handle_new_user agar membaca metadata role saat registrasi
  CREATE OR REPLACE FUNCTION public.handle_new_user()
  RETURNS trigger
  LANGUAGE plpgsql
  SECURITY DEFINER
  SET search_path = public
  AS $$
  DECLARE
    v_username TEXT;
    v_fullname TEXT;
    v_role TEXT;
  BEGIN
    v_username := COALESCE(
      NULLIF(TRIM(NEW.raw_user_meta_data->>'username'), ''),
      SPLIT_PART(NEW.email, '@', 1)
    );
    v_fullname := COALESCE(
      NULLIF(TRIM(NEW.raw_user_meta_data->>'full_name'), ''),
      SPLIT_PART(NEW.email, '@', 1)
    );
    
    -- Konversi role ke TEXT terlebih dahulu sebelum insert agar aman saat dimasukkan ke kolom ENUM
    v_role := COALESCE(
      NULLIF(TRIM(NEW.raw_user_meta_data->>'role'), ''),
      'user'
    );

    -- Coba INSERT dulu
    INSERT INTO public.profiles (id, email, username, full_name, role, created_at, updated_at)
    VALUES (
      NEW.id, 
      NEW.email, 
      v_username, 
      v_fullname, 
      v_role::user_role, -- Cast secara eksplisit ke user_role enum
      NOW(), 
      NOW()
    )
    ON CONFLICT (id) DO UPDATE
      SET email      = EXCLUDED.email,
          username   = COALESCE(EXCLUDED.username, profiles.username),
          full_name  = COALESCE(EXCLUDED.full_name, profiles.full_name),
          role       = COALESCE(EXCLUDED.role, profiles.role),
          updated_at = NOW();

    RETURN NEW;

  EXCEPTION WHEN OTHERS THEN
    -- Jangan pernah gagalkan pembuatan auth.user
    RAISE WARNING '[handle_new_user] Profile insert/update gagal untuk user % (%), error: %',
      NEW.id, NEW.email, SQLERRM;
    RETURN NEW;
  END;
  $$;

  -- Pastikan trigger sudah terpasang dengan benar pada tabel auth.users
  DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
  CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

  DO $$ BEGIN RAISE NOTICE '✅ Migrasi database untuk role staff berhasil diselesaikan!'; END $$;
