-- ==============================================================================
-- SIPELOR BEDAS — MIGRATION TAHAP 2, 3, & 4
-- SATU DATA PEMUDA, ATLET, DAN SARANA PRASARANA OLAHRAGA SE-KABUPATEN BANDUNG
-- DISPORA KABUPATEN BANDUNG — TAHUN ANGGARAN 2026
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- TAHAP 2: INVENTARISASI SARPRAS OLAHRAGA 270 DESA & 31 KECAMATAN
-- ------------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.sarpras_desa (
    id BIGSERIAL PRIMARY KEY,
    nama_sarpras VARCHAR(255) NOT NULL,
    kecamatan VARCHAR(100) NOT NULL,
    desa VARCHAR(100) NOT NULL,
    jenis_sarpras VARCHAR(100) NOT NULL, -- Sepak Bola, Bola Voli, Bulutangkis, Futsal, Basket, Tenis Meja, Atletik, GOR Desa, Senam
    kondisi VARCHAR(50) NOT NULL DEFAULT 'Baik', -- 'Baik' (Layak), 'Rusak Ringan' (Perlu Perawatan), 'Rusak Berat' (Prioritas Bantuan)
    luas_m2 VARCHAR(50),
    status_kepemilikan VARCHAR(100) DEFAULT 'Tanah Kas Desa (TKD)', -- Tanah Kas Desa (TKD), Fasum/Fasos, Milik Pemkab Bandung, Milik Pribadi
    pengelola VARCHAR(100) DEFAULT 'Pemerintah Desa', -- Pemerintah Desa, Karang Taruna, BUMDes, Klub Lokal
    kontak_pengelola VARCHAR(50),
    latitude NUMERIC(10, 7),
    longitude NUMERIC(10, 7),
    foto_url TEXT,
    kebutuhan_bantuan TEXT, -- Usulan renovasi/bantuan sarpras dari Dispora
    status_verifikasi VARCHAR(50) DEFAULT 'Terverifikasi', -- Menunggu Verifikasi, Terverifikasi, Ditolak
    catatan_dispora TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexing untuk akselerasi pencarian dan filter
CREATE INDEX IF NOT EXISTS idx_sarpras_kecamatan ON public.sarpras_desa(kecamatan);
CREATE INDEX IF NOT EXISTS idx_sarpras_desa ON public.sarpras_desa(desa);
CREATE INDEX IF NOT EXISTS idx_sarpras_kondisi ON public.sarpras_desa(kondisi);
CREATE INDEX IF NOT EXISTS idx_sarpras_jenis ON public.sarpras_desa(jenis_sarpras);

-- RLS Sarpras Desa
ALTER TABLE public.sarpras_desa ENABLE ROW LEVEL SECURITY;

DO $$ 
BEGIN
    DROP POLICY IF EXISTS "Public read sarpras_desa" ON public.sarpras_desa;
    DROP POLICY IF EXISTS "Admin manage sarpras_desa" ON public.sarpras_desa;
END $$;

CREATE POLICY "Public read sarpras_desa" ON public.sarpras_desa
    FOR SELECT TO public USING (true);

CREATE POLICY "Admin manage sarpras_desa" ON public.sarpras_desa
    FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ------------------------------------------------------------------------------
-- TAHAP 3: BASIS DATA ATLET, CABANG OLAHRAGA (CABOR) & PRESTASI (KONI & DISPORA)
-- ------------------------------------------------------------------------------

-- Tabel Cabang Olahraga
CREATE TABLE IF NOT EXISTS public.cabor (
    id BIGSERIAL PRIMARY KEY,
    nama_cabor VARCHAR(150) NOT NULL UNIQUE,
    kategori VARCHAR(50) DEFAULT 'Olahraga Prestasi', -- Olahraga Prestasi, Olahraga Rekreasi/Masyarakat, Olahraga Tradisional
    pengurus_cabang VARCHAR(200),
    nama_ketua VARCHAR(150),
    kontak_pengcab VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabel Atlet
CREATE TABLE IF NOT EXISTS public.atlet (
    id BIGSERIAL PRIMARY KEY,
    cabor_id BIGINT REFERENCES public.cabor(id) ON DELETE SET NULL,
    nama_cabor VARCHAR(150),
    nama_lengkap VARCHAR(200) NOT NULL,
    nik VARCHAR(20) UNIQUE,
    jenis_kelamin VARCHAR(10) DEFAULT 'L', -- L / P
    tempat_lahir VARCHAR(100),
    tanggal_lahir DATE,
    usia INT,
    alamat TEXT,
    kecamatan VARCHAR(100) NOT NULL,
    desa_kelurahan VARCHAR(100),
    no_hp VARCHAR(30),
    email VARCHAR(150),
    nama_klub VARCHAR(150),
    status_pembinaan VARCHAR(50) DEFAULT 'Pelatcab Kab. Bandung', -- Popda, Porprov, PON, Pelatcab, Binaan Dispora, Mandiri
    foto_url TEXT,
    status_aktif VARCHAR(20) DEFAULT 'Aktif', -- Aktif, Pensiun, Mutasi
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabel Prestasi Atlet
CREATE TABLE IF NOT EXISTS public.prestasi_atlet (
    id BIGSERIAL PRIMARY KEY,
    atlet_id BIGINT REFERENCES public.atlet(id) ON DELETE CASCADE,
    nama_kejuaraan VARCHAR(255) NOT NULL,
    nomor_pertandingan VARCHAR(150),
    tingkat VARCHAR(50) NOT NULL, -- Kabupaten, Wilayah/Karesidenan, Provinsi, Nasional, Internasional
    capaian VARCHAR(50) NOT NULL, -- Medali Emas, Medali Perak, Medali Perunggu, Juara 1, Juara 2, Juara 3, Finalis
    tahun INT NOT NULL,
    penyelenggara VARCHAR(200),
    bukti_piagam_url TEXT,
    keterangan TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS Atlet & Prestasi
ALTER TABLE public.cabor ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.atlet ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prestasi_atlet ENABLE ROW LEVEL SECURITY;

DO $$ 
BEGIN
    DROP POLICY IF EXISTS "Public read cabor" ON public.cabor;
    DROP POLICY IF EXISTS "Admin manage cabor" ON public.cabor;
    DROP POLICY IF EXISTS "Public read atlet" ON public.atlet;
    DROP POLICY IF EXISTS "Admin manage atlet" ON public.atlet;
    DROP POLICY IF EXISTS "Public read prestasi_atlet" ON public.prestasi_atlet;
    DROP POLICY IF EXISTS "Admin manage prestasi_atlet" ON public.prestasi_atlet;
END $$;

CREATE POLICY "Public read cabor" ON public.cabor FOR SELECT TO public USING (true);
CREATE POLICY "Admin manage cabor" ON public.cabor FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Public read atlet" ON public.atlet FOR SELECT TO public USING (true);
CREATE POLICY "Admin manage atlet" ON public.atlet FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Public read prestasi_atlet" ON public.prestasi_atlet FOR SELECT TO public USING (true);
CREATE POLICY "Admin manage prestasi_atlet" ON public.prestasi_atlet FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ------------------------------------------------------------------------------
-- TAHAP 4: BASIS DATA KEPEMUDAAN (OKP, WIRAUSAHA MUDA, PEMUDA PELOPOR)
-- ------------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.youth_okp (
    id BIGSERIAL PRIMARY KEY,
    nama_okp VARCHAR(255) NOT NULL,
    singkatan VARCHAR(50),
    kategori VARCHAR(100) DEFAULT 'Kepemudaan', -- Kepemudaan, Karang Taruna, Keagamaan, Kemahasiswaan
    tahun_berdiri INT,
    alamat_sekretariat TEXT,
    kecamatan VARCHAR(100) NOT NULL,
    kelurahan_desa VARCHAR(100),
    nama_ketua VARCHAR(150),
    nama_sekretaris VARCHAR(150),
    jumlah_anggota INT DEFAULT 0,
    status_aktif VARCHAR(20) DEFAULT 'Ya',
    nomor_sk VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.youth_entrepreneurs (
    id BIGSERIAL PRIMARY KEY,
    nama_usaha VARCHAR(200) NOT NULL,
    nama_pemilik VARCHAR(150) NOT NULL,
    nik_pemilik VARCHAR(20),
    usia_pemilik INT,
    bidang_usaha VARCHAR(100) NOT NULL, -- Kuliner, Fashion, Agribisnis, Industri Kreatif, Digital/Teknologi, Jasa
    alamat_usaha TEXT,
    kecamatan VARCHAR(100) NOT NULL,
    omzet_bulanan VARCHAR(100),
    kontak_wa VARCHAR(30),
    status_legalitas VARCHAR(50) DEFAULT 'NIB',
    status_binaan VARCHAR(50) DEFAULT 'Aktif',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.youth_activities (
    id BIGSERIAL PRIMARY KEY,
    judul_kegiatan VARCHAR(255) NOT NULL,
    kategori VARCHAR(100) DEFAULT 'Pelatihan',
    tanggal_mulai DATE NOT NULL,
    tanggal_selesai DATE,
    lokasi TEXT NOT NULL,
    kecamatan VARCHAR(100),
    kuota_peserta INT DEFAULT 50,
    penyelenggara VARCHAR(150) DEFAULT 'DISPORA Kabupaten Bandung',
    status_kegiatan VARCHAR(50) DEFAULT 'Buka Pendaftaran',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.youth_okp ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.youth_entrepreneurs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.youth_activities ENABLE ROW LEVEL SECURITY;

DO $$ 
BEGIN
    DROP POLICY IF EXISTS "Public read youth_okp" ON public.youth_okp;
    DROP POLICY IF EXISTS "Admin manage youth_okp" ON public.youth_okp;
    DROP POLICY IF EXISTS "Public read youth_entrepreneurs" ON public.youth_entrepreneurs;
    DROP POLICY IF EXISTS "Admin manage youth_entrepreneurs" ON public.youth_entrepreneurs;
    DROP POLICY IF EXISTS "Public read youth_activities" ON public.youth_activities;
    DROP POLICY IF EXISTS "Admin manage youth_activities" ON public.youth_activities;
END $$;

CREATE POLICY "Public read youth_okp" ON public.youth_okp FOR SELECT TO public USING (true);
CREATE POLICY "Admin manage youth_okp" ON public.youth_okp FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Public read youth_entrepreneurs" ON public.youth_entrepreneurs FOR SELECT TO public USING (true);
CREATE POLICY "Admin manage youth_entrepreneurs" ON public.youth_entrepreneurs FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY "Public read youth_activities" ON public.youth_activities FOR SELECT TO public USING (true);
CREATE POLICY "Admin manage youth_activities" ON public.youth_activities FOR ALL TO authenticated USING (true) WITH CHECK (true);


-- ------------------------------------------------------------------------------
-- SEED DATA REALISTIS KABUPATEN BANDUNG (LANGSUNG TERLIHAT OLEH PIMPINAN)
-- ------------------------------------------------------------------------------

-- 1. Seed Sarpras Desa (Perwakilan Berbagai Wilayah Kab. Bandung)
INSERT INTO public.sarpras_desa (nama_sarpras, kecamatan, desa, jenis_sarpras, kondisi, luas_m2, status_kepemilikan, pengelola, kontak_pengelola, latitude, longitude, kebutuhan_bantuan)
VALUES
('Lapangan Sepak Bola Gajah Mekar', 'Kutawaringin', 'Desa Gajahmekar', 'Sepak Bola', 'Baik', '105 x 68 m', 'Tanah Kas Desa (TKD)', 'Pemerintah Desa', '081223456789', -6.9935400, 107.5256700, 'Perawatan rutin rumput dan penambahan lampu penerangan malam'),
('Lapangan Bola Voli Sukamenak RW 07', 'Margahayu', 'Desa Sukamenak', 'Bola Voli', 'Baik', '18 x 9 m', 'Fasum/Fasos', 'Karang Taruna Unit 07', '082119876543', -6.9654300, 107.5689100, 'Pengecatan ulang garis lapangan dan pengadaan jaring net baru'),
('GOR Bulutangkis Desa Sadu', 'Soreang', 'Desa Sadu', 'Bulutangkis', 'Rusak Ringan', '25 x 15 m', 'Tanah Kas Desa (TKD)', 'BUMDes Sadu Mandiri', '085721112233', -7.0345100, 107.5143200, 'Perbaikan atap bocor di court 2 dan penggantian lampu LED 200W'),
('Lapangan Sepak Bola Pameungpeuk', 'Pameungpeuk', 'Desa Sukasari', 'Sepak Bola', 'Rusak Berat', '100 x 64 m', 'Tanah Kas Desa (TKD)', 'Pemerintah Desa', '081394556677', -7.0189200, 107.6012400, 'Prioritas Revitalisasi: Drainase tersumbat saat hujan lebat, butuh perataan tanah dan pagar keliling'),
('Lapangan Futsal Alamendah Bedas', 'Rancabali', 'Desa Alamendah', 'Futsal', 'Baik', '25 x 15 m', 'Tanah Kas Desa (TKD)', 'BUMDes Alamendah', '082218765432', -7.1354100, 107.4128900, 'Penggantian jaring gawang dan pengadaan bola futsal resmi'),
('Lapangan Bola Voli Ciburial', 'Cimenyan', 'Desa Ciburial', 'Bola Voli', 'Baik', '18 x 9 m', 'Tanah Kas Desa (TKD)', 'Karang Taruna Ciburial', '081987654321', -6.8643200, 107.6543200, 'Penerangan tiang solar cell untuk kegiatan pemuda malam hari'),
('Lapangan Sepak Bola Cicalengka Kulon', 'Cicalengka', 'Desa Cicalengka Kulon', 'Sepak Bola', 'Rusak Ringan', '100 x 65 m', 'Milik Pemkab Bandung', 'Pemerintah Desa & Karang Taruna', '087823456789', -6.9812300, 107.8345100, 'Perbaikan tribun penonton sederhana dan tiang gawang keropos'),
('GOR Serbaguna Banjaran Wetan', 'Banjaran', 'Desa Banjaran Wetan', 'GOR Desa', 'Baik', '30 x 20 m', 'Tanah Kas Desa (TKD)', 'Pemerintah Desa', '085223344556', -7.0456700, 107.5891200, 'Pemberian matras senam lansia dan karpet lapangan bulutangkis'),
('Lapangan Bola Voli Ciwidey Pasirhuni', 'Ciwidey', 'Desa Pasirhuni', 'Bola Voli', 'Rusak Berat', '18 x 9 m', 'Tanah Kas Desa (TKD)', 'Karang Taruna', '081321456789', -7.0987600, 107.4765400, 'Pengecoran ulang lantai semen yang retak parah dan tiang net patah'),
('Lapangan Futsal Ciparay Kidul', 'Ciparay', 'Desa Sarimahi', 'Futsal', 'Baik', '26 x 16 m', 'Fasum/Fasos', 'BUMDes Sarimahi', '081298765432', -7.0312400, 107.7123400, 'Pemasangan kawat harmonika pelindung bola di sisi jalan desa')
ON CONFLICT DO NOTHING;

-- 2. Seed Cabor (Cabang Olahraga Binaan)
INSERT INTO public.cabor (nama_cabor, kategori, pengurus_cabang, nama_ketua, kontak_pengcab)
VALUES
('Dayung (PODSI)', 'Olahraga Prestasi', 'Pengcab PODSI Kab. Bandung (Situ Cileunca)', 'H. Dedi Sutardi', '081221345678'),
('Angkat Besi (PABSI)', 'Olahraga Prestasi', 'Pengcab PABSI Kab. Bandung (Si Jalak Harupat)', 'H. Supriatna, M.Pd', '081394876543'),
('Bulutangkis (PBSI)', 'Olahraga Prestasi', 'Pengcab PBSI Kab. Bandung', 'Drs. H. Asep Mulyana', '085721345987'),
('Pencak Silat (IPSI)', 'Olahraga Tradisional & Prestasi', 'Pengcab IPSI Kabupaten Bandung', 'H. Agus Suryana', '082119874561'),
('Sepak Bola (PSSI / Askab)', 'Olahraga Prestasi', 'Asosiasi PSSI Kabupaten Bandung', 'H. Gun Gun Gunawan', '081122334455'),
('Taekwondo (TI)', 'Olahraga Prestasi', 'Pengcab Taekwondo Indonesia Kab. Bandung', 'Master Yudi Hendriana', '081809876543'),
('Panahan (PERPANI)', 'Olahraga Prestasi', 'Pengcab PERPANI Kab. Bandung', 'Ir. H. Budi Setiawan', '081322446688'),
('Atletik (PASI)', 'Olahraga Prestasi', 'Pengcab PASI Kab. Bandung (Lintasan SJH)', 'Dra. Hj. Euis Kartini', '085220304050')
ON CONFLICT (nama_cabor) DO NOTHING;

-- 3. Seed Atlet & Prestasi
INSERT INTO public.atlet (nama_lengkap, nik, jenis_kelamin, tempat_lahir, tanggal_lahir, usia, kecamatan, desa_kelurahan, nama_cabor, status_pembinaan, nama_klub, status_aktif)
VALUES
('Rizky Ramadhani Pratama', '3204051204020001', 'L', 'Bandung', '2002-04-12', 24, 'Pangalengan', 'Desa Margamukti', 'Dayung (PODSI)', 'Porprov & PON Jabar', 'Cileunca Rowing Club', 'Aktif'),
('Siti Nurhaliza Putri', '3204126508050003', 'P', 'Bandung', '2005-08-25', 21, 'Soreang', 'Desa Panyirapan', 'Angkat Besi (PABSI)', 'Pelatcab Kab. Bandung', 'SJH Weightlifting Club', 'Aktif'),
('Fajar Hendrawan', '3204191501040002', 'L', 'Bandung', '2004-01-15', 22, 'Baleendah', 'Kelurahan Baleendah', 'Bulutangkis (PBSI)', 'Porprov Kab. Bandung', 'PB Mutiara Bedas', 'Aktif'),
('Aura Cindy Lestari', '3204284507030004', 'P', 'Bandung', '2003-07-05', 23, 'Ciwidey', 'Desa Ciwidey', 'Pencak Silat (IPSI)', 'Porprov Kab. Bandung', 'Padepokan Silat Bedas', 'Aktif'),
('Dimas Wahyu Nugraha', '3204081011030005', 'L', 'Bandung', '2003-11-10', 23, 'Cileunyi', 'Desa Cimekar', 'Panahan (PERPANI)', 'Pelatcab Kab. Bandung', 'Bedas Archery Club', 'Aktif')
ON CONFLICT (nik) DO NOTHING;

-- 4. Seed Kepemudaan (OKP & Wirausaha Muda)
INSERT INTO public.youth_okp (nama_okp, singkatan, kategori, tahun_berdiri, alamat_sekretariat, kecamatan, kelurahan_desa, nama_ketua, nama_sekretaris, jumlah_anggota, status_aktif, nomor_sk)
VALUES
('Komite Nasional Pemuda Indonesia Kab. Bandung', 'KNPI', 'Kepemudaan', 1973, 'Gedung Pemuda KNPI, Jl. Al-Fathu Soreang', 'Soreang', 'Desa Pamekaran', 'Beni Permana, S.Pd', 'Rian Andriana', 3500, 'Ya', 'SK-KNPI/KB/2024/01'),
('Karang Taruna Kabupaten Bandung', 'KTKB', 'Karang Taruna', 1980, 'Kompleks Pemkab Bandung, Soreang', 'Soreang', 'Desa Soreang', 'Ruli Yuliana, S.IP', 'Agus Ramdani', 8500, 'Ya', 'SK-BUPATI/KT/2023/12'),
('Purna Paskibraka Indonesia Kab. Bandung', 'PPI', 'Kepemudaan', 1989, 'Jl. Raya Soreang Km. 16', 'Kutawaringin', 'Desa Kopo', 'M. Fadli Rahman', 'Dina Agustina', 1200, 'Ya', 'SK-PPI/JBR/KB/2023/05'),
('Forum Kewirausahaan Pemuda (FKP) Kab. Bandung', 'FKP', 'Kepemudaan', 2018, 'Sentra Bisnis Warung Lobak, Soreang', 'Katapang', 'Desa Gandasari', 'Hendra Gunawan, S.E.', 'Sandi Kurnia', 450, 'Ya', 'SK-FKP/DISPORA/2024/02')
ON CONFLICT DO NOTHING;

INSERT INTO public.youth_entrepreneurs (nama_usaha, nama_pemilik, usia_pemilik, bidang_usaha, alamat_usaha, kecamatan, omzet_bulanan, kontak_wa, status_legalitas, status_binaan)
VALUES
('Kopi Bedas Puntang Heritage', 'Asep Saepuloh', 27, 'Agribisnis', 'Jl. Gunung Puntang Km. 5', 'Cimaung', 'Rp 25.000.000 - Rp 50.000.000', '081220112233', 'NIB & PIRT, Halal', 'Aktif'),
('Sepatu Cibaduyut Bedas Handmade', 'Rian Hidayat', 28, 'Industri Kreatif', 'Kawasan Sentra Sepatu Cangkuang', 'Cangkuang', 'Rp 15.000.000 - Rp 30.000.000', '082119334455', 'NIB & Hak Merek', 'Aktif'),
('Snack Keripik Singkong Baraya', 'Fitri Handayani', 24, 'Kuliner', 'Jl. Raya Majalaya No. 45', 'Majalaya', 'Rp 10.000.000 - Rp 20.000.000', '085722446688', 'NIB & Halal', 'Aktif')
ON CONFLICT DO NOTHING;
