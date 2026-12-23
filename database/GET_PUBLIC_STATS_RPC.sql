-- =========================================================================
-- CREATE SECURE RPC FOR HOMEPAGE PUBLIC STATISTICS
-- =========================================================================
-- Jalankan skrip ini di Supabase Dashboard -> SQL Editor.
-- Skrip ini membuat fungsi SECURITY DEFINER yang dapat dipanggil oleh
-- pengguna anonim (belum login) untuk mendapatkan total pengguna terdaftar
-- dan total booking secara aman tanpa membuka akses RLS tabel profiles.
-- =========================================================================

CREATE OR REPLACE FUNCTION public.get_public_stats()
RETURNS TABLE (
  total_users bigint,
  total_bookings bigint
)
LANGUAGE plpgsql
SECURITY DEFINER -- Menjalankan fungsi dengan hak akses bypass RLS dari pemilik database
AS $$
BEGIN
  RETURN QUERY
  SELECT
    (SELECT COALESCE(count(*), 0) FROM public.profiles WHERE role = 'user') AS total_users,
    (SELECT COALESCE(count(*), 0) FROM public.bookings) AS total_bookings;
END;
$$;

-- Berikan izin akses ke role public (anon & authenticated)
GRANT EXECUTE ON FUNCTION public.get_public_stats() TO anon, authenticated;
