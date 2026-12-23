-- ============================================================================
-- SIPELOR BEDAS — Public Reviews RPC & Realtime Publication
-- Mengatasi "Belum ada review" pada aplikasi user/guest karena RLS bookings
-- Jalankan di Supabase Dashboard -> SQL Editor
-- ============================================================================

-- 1. Pastikan tabel reviews mengizinkan SELECT publik (untuk realtime stream)
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public can read reviews" ON public.reviews;
CREATE POLICY "Public can read reviews"
  ON public.reviews FOR SELECT
  TO anon, authenticated
  USING (TRUE);

-- Pastikan Realtime aktif untuk tabel reviews
DO $$
BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.reviews;
EXCEPTION WHEN duplicate_object THEN
  NULL;
END $$;

-- 2. RPC SECURITY DEFINER untuk mengambil review publik per lapangan/venue
--    Aman karena hanya mengembalikan data review publik (tanpa data sensitif booking)
CREATE OR REPLACE FUNCTION public.get_public_reviews_for_venue(p_venue_id TEXT)
RETURNS TABLE (
  id UUID,
  user_id UUID,
  booking_id TEXT,
  rating INTEGER,
  comment TEXT,
  created_at TIMESTAMPTZ,
  user_name TEXT,
  user_avatar TEXT
)
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    r.id,
    r.user_id,
    r.booking_id::TEXT,
    r.rating,
    r.comment,
    r.created_at,
    COALESCE(NULLIF(p.full_name, ''), 'Pengguna') AS user_name,
    p.avatar_url AS user_avatar
  FROM public.reviews r
  INNER JOIN public.bookings b
    ON b.id::TEXT = r.booking_id::TEXT
    OR b.booking_id::TEXT = r.booking_id::TEXT
  LEFT JOIN public.profiles p
    ON p.id = r.user_id
  WHERE b.field_id::TEXT = p_venue_id
     OR b.venue_id::TEXT = p_venue_id
  ORDER BY r.created_at DESC;
$$;

GRANT EXECUTE ON FUNCTION public.get_public_reviews_for_venue(TEXT) TO anon, authenticated;
