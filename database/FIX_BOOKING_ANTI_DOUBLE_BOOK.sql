-- ============================================================================
-- SIPELOR BEDAS — Server-Side Atomic Slot Lock (Anti Double-Booking)
-- Mencegah 2 pengguna memesan lapangan & jam yang sama pada detik bersamaan
-- Jalankan di Supabase Dashboard -> SQL Editor
-- ============================================================================

CREATE OR REPLACE FUNCTION public.create_field_booking_atomic(
  p_booking_id TEXT,
  p_user_id UUID,
  p_field_id UUID,
  p_venue_id UUID,
  p_booking_date DATE,
  p_start_time TEXT,
  p_end_time TEXT,
  p_duration_hours INTEGER,
  p_total_amount INTEGER,
  p_notes TEXT DEFAULT ''
) RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_lock_key BIGINT;
  v_conflict_count INTEGER;
  v_new_id UUID;
BEGIN
  -- 1. Kunci transaksi per (field_id + tanggal) agar request bersamaan antre 1 per 1
  v_lock_key := hashtext(p_field_id::TEXT || '|' || p_booking_date::TEXT);
  PERFORM pg_advisory_xact_lock(v_lock_key);

  -- 2. Cek apakah ada booking aktif lain yang jamnya bertabrakan
  SELECT COUNT(*) INTO v_conflict_count
  FROM public.bookings b
  WHERE b.field_id = p_field_id
    AND b.booking_date = p_booking_date
    AND b.status <> 'cancelled'
    AND b.start_time < p_end_time
    AND b.end_time > p_start_time;

  IF v_conflict_count > 0 THEN
    RAISE EXCEPTION 'SLOT_TAKEN: Maaf, slot jam % - % pada tanggal tersebut baru saja dipesan pengguna lain.', p_start_time, p_end_time;
  END IF;

  -- 3. Aman, masukkan booking baru secara atomik
  INSERT INTO public.bookings (
    booking_id, user_id, field_id, venue_id,
    booking_date, start_time, end_time, duration_hours,
    total_amount, status, payment_status, notes
  ) VALUES (
    p_booking_id, p_user_id, p_field_id, p_venue_id,
    p_booking_date, p_start_time, p_end_time, p_duration_hours,
    p_total_amount, 'pending', 'pending', p_notes
  )
  RETURNING id INTO v_new_id;

  RETURN v_new_id;
END;
$$;

GRANT EXECUTE ON FUNCTION public.create_field_booking_atomic(
  TEXT, UUID, UUID, UUID, DATE, TEXT, TEXT, INTEGER, INTEGER, TEXT
) TO authenticated;
