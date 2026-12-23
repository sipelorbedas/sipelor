-- ============================================================
-- SIPELOR BEDAS — Setup Tabel App Config / Splash Screen
-- Jalankan di: Supabase Dashboard → SQL Editor
-- ============================================================

-- 1. Buat tabel app_configs untuk konfigurasi aplikasi yang bisa dibaca publik.
--    Baris ini digunakan oleh splas screen app untuk mengambil URL gambar.
-- ============================================================
CREATE TABLE IF NOT EXISTS app_configs (
  id           UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  config_key   TEXT        NOT NULL UNIQUE,
  config_value TEXT,
  description  TEXT,
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  updated_at   TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Auto-update kolom updated_at
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_app_configs_updated_at ON app_configs;
CREATE TRIGGER set_app_configs_updated_at
  BEFORE UPDATE ON app_configs
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 3. Row Level Security (RLS)
-- ============================================================
ALTER TABLE app_configs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public read app configs"
  ON app_configs FOR SELECT
  USING (true);

CREATE POLICY "Admin full access app configs"
  ON app_configs FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
        AND profiles.role IN ('admin', 'superadmin', 'manager', 'operator')
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
        AND profiles.role IN ('admin', 'superadmin', 'manager', 'operator')
    )
  );

-- 4. Create public storage bucket for splash assets if not already present
-- ============================================================
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'assets',
  'assets',
  TRUE,
  5242880,
  ARRAY['image/jpeg','image/png','image/webp','image/gif']
) ON CONFLICT (id) DO NOTHING;

-- 5. Storage policies for the assets bucket
-- ============================================================
DROP POLICY IF EXISTS "AppConfig: Admin upload assets" ON storage.objects;
DROP POLICY IF EXISTS "AppConfig: Admin delete assets" ON storage.objects;
DROP POLICY IF EXISTS "AppConfig: Public read assets" ON storage.objects;

CREATE POLICY "AppConfig: Admin upload assets"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'assets'
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
        AND profiles.role IN ('admin', 'superadmin', 'manager', 'operator')
    )
  );

CREATE POLICY "AppConfig: Admin delete assets"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'assets'
    AND EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
        AND profiles.role IN ('admin', 'superadmin', 'manager', 'operator')
    )
  );

CREATE POLICY "AppConfig: Public read assets"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'assets');

-- ============================================================
-- SELESAI ✅
-- Jika Supabase sudah berjalan, jalankan SQL ini di Supabase SQL Editor.
-- ============================================================
