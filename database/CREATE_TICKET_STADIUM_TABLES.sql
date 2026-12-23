-- ============================================================================
-- SIPELOR BEDAS — Tiket 3D Stadion Si Jalak Harupat (Pertandingan & Konser)
-- Jalankan di Supabase SQL Editor
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.ticket_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  mode TEXT NOT NULL CHECK (mode IN ('match', 'concert')),
  event_date TIMESTAMPTZ NOT NULL,
  venue_name TEXT NOT NULL DEFAULT 'Stadion Si Jalak Harupat',
  description TEXT DEFAULT '',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.ticket_zones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES public.ticket_events(id) ON DELETE CASCADE,
  zone_id TEXT NOT NULL, -- 'barat', 'timur', 'utara', 'selatan', 'fest1', 'fest2'
  label TEXT NOT NULL,
  price INTEGER NOT NULL DEFAULT 0,
  quota INTEGER NOT NULL DEFAULT 0,
  sold INTEGER NOT NULL DEFAULT 0,
  disability_quota INTEGER NOT NULL DEFAULT 0,
  has_blocks BOOLEAN NOT NULL DEFAULT FALSE,
  color_hex TEXT NOT NULL DEFAULT '#10b981',
  UNIQUE (event_id, zone_id)
);

CREATE TABLE IF NOT EXISTS public.ticket_orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticket_code TEXT NOT NULL UNIQUE,
  event_id UUID NOT NULL REFERENCES public.ticket_events(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  zone_id TEXT NOT NULL,
  zone_label TEXT NOT NULL,
  block_id TEXT,
  seat_id TEXT,
  is_disability BOOLEAN NOT NULL DEFAULT FALSE,
  quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
  unit_price INTEGER NOT NULL DEFAULT 0,
  total_price INTEGER NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'confirmed' CHECK (status IN ('pending', 'confirmed', 'cancelled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Cegah double booking kursi untuk mode Pertandingan
CREATE UNIQUE INDEX IF NOT EXISTS idx_ticket_orders_unique_seat
  ON public.ticket_orders (event_id, seat_id)
  WHERE seat_id IS NOT NULL AND status <> 'cancelled';

-- RLS
ALTER TABLE public.ticket_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ticket_zones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ticket_orders ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read active ticket events" ON public.ticket_events;
CREATE POLICY "Public read active ticket events"
  ON public.ticket_events FOR SELECT
  USING (is_active = TRUE OR auth.role() = 'authenticated');

DROP POLICY IF EXISTS "Admin manage ticket events" ON public.ticket_events;
CREATE POLICY "Admin manage ticket events"
  ON public.ticket_events FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id = auth.uid() AND p.role::text IN ('admin', 'superadmin', 'manager')
    )
  );

DROP POLICY IF EXISTS "Public read ticket zones" ON public.ticket_zones;
CREATE POLICY "Public read ticket zones"
  ON public.ticket_zones FOR SELECT
  USING (TRUE);

DROP POLICY IF EXISTS "Admin manage ticket zones" ON public.ticket_zones;
CREATE POLICY "Admin manage ticket zones"
  ON public.ticket_zones FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id = auth.uid() AND p.role::text IN ('admin', 'superadmin', 'manager')
    )
  );

DROP POLICY IF EXISTS "Users read own or booked seats" ON public.ticket_orders;
CREATE POLICY "Users read own or booked seats"
  ON public.ticket_orders FOR SELECT
  USING (TRUE);

DROP POLICY IF EXISTS "Authenticated users create ticket orders" ON public.ticket_orders;
CREATE POLICY "Authenticated users create ticket orders"
  ON public.ticket_orders FOR INSERT
  WITH CHECK (auth.uid() IS NULL OR auth.uid() = user_id);

-- Atomic booking RPC
CREATE OR REPLACE FUNCTION public.book_stadium_ticket(
  p_event_id UUID,
  p_user_id UUID,
  p_zone_id TEXT,
  p_zone_label TEXT,
  p_block_id TEXT,
  p_seat_id TEXT,
  p_is_disability BOOLEAN,
  p_quantity INTEGER,
  p_unit_price INTEGER,
  p_total_price INTEGER
) RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_quota INTEGER;
  v_sold INTEGER;
  v_code TEXT;
BEGIN
  SELECT quota, sold INTO v_quota, v_sold
  FROM public.ticket_zones
  WHERE event_id = p_event_id AND zone_id = p_zone_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Zona tiket tidak ditemukan';
  END IF;

  IF (v_sold + p_quantity) > v_quota THEN
    RAISE EXCEPTION 'Kuota tiket zona % sudah habis', p_zone_label;
  END IF;

  v_code := 'SJH-' || UPPER(SUBSTRING(gen_random_uuid()::TEXT, 1, 8));

  INSERT INTO public.ticket_orders (
    ticket_code, event_id, user_id, zone_id, zone_label,
    block_id, seat_id, is_disability, quantity, unit_price, total_price, status
  ) VALUES (
    v_code, p_event_id, p_user_id, p_zone_id, p_zone_label,
    p_block_id, p_seat_id, COALESCE(p_is_disability, FALSE), p_quantity, p_unit_price, p_total_price, 'confirmed'
  );

  UPDATE public.ticket_zones
  SET sold = sold + p_quantity
  WHERE event_id = p_event_id AND zone_id = p_zone_id;

  RETURN v_code;
END;
$$;
