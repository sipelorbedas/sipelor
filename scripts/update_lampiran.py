import os

target_file = 'scripts/compile_module_natural.py'
with open(target_file, 'r', encoding='utf-8') as f:
    content = f.read()

target_str = '''    h2("Lampiran 1. Format Berita Acara Rekonsiliasi Jadwal (BA-02)")
    par("[Tempatkan format Berita Acara Rekonsiliasi Jadwal di sini. Contoh format terlampir pada dokumen terpisah.]")

    h2("Lampiran 2. Lembar Kerja Peserta (LK 1–4)")
    par("[Tempatkan lembar kerja peserta pelatihan di sini.]")

    h2("Lampiran 3. Diagram Alur Prosedur Penyelesaian Bentrok Jadwal")
    par("[Tempatkan diagram alur SOP-04 di sini.]")'''

replacement_str = '''    h2("Lampiran 1. Format Berita Acara Rekonsiliasi Jadwal (BA-02)")
    par("Format berikut digunakan oleh operator dalam proses penyelesaian bentrok jadwal sesuai ketentuan SOP-04/DISPORA/2026:")
    
    p_ba_box = doc.add_paragraph()
    p_ba_box.paragraph_format.space_before = Pt(6)
    p_ba_box.paragraph_format.space_after = Pt(4)
    p_ba_box.add_run("PEMERINTAH KABUPATEN BANDUNG\\nDINAS PEMUDA DAN OLAHRAGA\\n").bold = True
    p_ba_box.add_run("Kompleks Pemkab Bandung, Jl. Raya Soreang Km. 17, Soreang\\n").font.size = Pt(9.5)
    p_ba_box.add_run("=========================================================================\\n").font.size = Pt(8.5)
    p_ba_box.add_run("BERITA ACARA REKONSILIASI PENYESUAIAN JADWAL FASILITAS OLAHRAGA\\n").bold = True
    p_ba_box.add_run("Nomor: ...... / BA-02 / DISPORA / 2026\\n").italic = True
    
    par("Pada hari ini, ................. Tanggal ...... Bulan .................... Tahun 2026, bertempat di Kantor Dinas Pemuda dan Olahraga Kabupaten Bandung, telah dilakukan kesepakatan penyesuaian jadwal penggunaan sarana olahraga antara pihak-pihak sebagai berikut:")
    
    tbl_ba_pihak = doc.add_table(rows=5, cols=3)
    tbl_ba_pihak.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_ba_pihak.rows[0])
    for i, h in enumerate(["No.", "Uraian Pihak", "Keterangan Data"]):
        tbl_ba_pihak.rows[0].cells[i].paragraphs[0].text = h
    
    ba_rows = [
        ("1", "Pihak Pertama (Pengelola SIPELOR)", "Nama: ....................................................\\nNIP / Jabatan: ..........................................\\nUnit Kerja: Dinas Pemuda dan Olahraga Kab. Bandung"),
        ("2", "Pihak Kedua (Pemohon / Penyewa)", "Nama Penanggung Jawab: .................................\\nNama Instansi / Komunitas: ............................\\nNomor Telepon / HP: ...................................."),
        ("3", "Fasilitas & Jadwal Semula", "Fasilitas: ...............................................\\nJadwal Terdaftar: Hari ............... Tgl ................. Pukul ............\\nKode Booking: ..........................................."),
        ("4", "Alasan Penyesuaian Jadwal", "[ ] Agenda Kedinasan / Protokoler Pemkab Bandung\\n[ ] Perawatan Darurat Sarpras Olahraga\\n[ ] Kejuaraan / Even Olahraga Resmi Daerah")
    ]
    for idx, (c1, c2, c3) in enumerate(ba_rows):
        r = tbl_ba_pihak.rows[idx + 1]
        dat_row(r, even=(idx % 2 == 1))
        r.cells[0].paragraphs[0].text = c1
        r.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        r.cells[1].paragraphs[0].text = c2
        r.cells[2].paragraphs[0].text = c3

    par("Setelah dilakukan musyawarah dan komunikasi persuasif, kedua belah pihak sepakat mengenai jadwal pengganti sebagai berikut:")

    tbl_ba_hsl = doc.add_table(rows=3, cols=2)
    tbl_ba_hsl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_ba_hsl.rows[0])
    tbl_ba_hsl.rows[0].cells[0].paragraphs[0].text = "Item Kesepakatan"
    tbl_ba_hsl.rows[0].cells[1].paragraphs[0].text = "Rincian Pengganti / Kompensasi"
    
    r1 = tbl_ba_hsl.rows[1]
    dat_row(r1, even=False)
    r1.cells[0].paragraphs[0].text = "Jadwal Pengganti (Reschedule)"
    r1.cells[1].paragraphs[0].text = "Hari: ......................... Tanggal: .........................\\nWaktu: Pukul ................ s.d. ................ WIB\\nFasilitas: ....................................................."
    
    r2 = tbl_ba_hsl.rows[2]
    dat_row(r2, even=True)
    r2.cells[0].paragraphs[0].text = "Kompensasi / Fasilitas Tambahan"
    r2.cells[1].paragraphs[0].text = "[ ] Penambahan durasi penggunaan 1 jam pada sesi berikutnya\\n[ ] Voucher penggunaan lapangan pendukung tanpa biaya tambahan\\n[ ] Penyesuaian tata usaha retribusi daerah sesuai ketentuan"

    par("Demikian Berita Acara ini dibuat dalam rangkap 2 (dua) bermeterai cukup dan memiliki kekuatan hukum yang sama untuk dipergunakan sebagaimana mestinya.")

    tbl_ttd_ba = doc.add_table(rows=2, cols=3)
    tbl_ttd_ba.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_ttd_ba.rows[0])
    tbl_ttd_ba.rows[0].cells[0].paragraphs[0].text = "PIHAK PERTAMA (Operator)"
    tbl_ttd_ba.rows[0].cells[1].paragraphs[0].text = "PIHAK KEDUA (Pemohon)"
    tbl_ttd_ba.rows[0].cells[2].paragraphs[0].text = "MENGETAHUI (Kabid Sarpras)"
    r_ba = tbl_ttd_ba.rows[1]
    dat_row(r_ba, even=False)
    r_ba.cells[0].paragraphs[0].text = "\\n\\n\\n\\n( Rama Agimulia, S.Kom. )\\nNIP. DISPORA Kab. Bandung"
    r_ba.cells[1].paragraphs[0].text = "\\n\\n\\n\\n( ............................................ )\\nPenanggung Jawab Kegiatan"
    r_ba.cells[2].paragraphs[0].text = "\\n\\n\\n\\n( ............................................ )\\nNIP."

    doc.add_page_break()

    h2("Lampiran 2. Lembar Kerja Peserta (LK 1–4)")
    par("Lembar kerja berikut dikerjakan oleh peserta pelatihan selama proses pembelajaran:")

    par("LK 1: Analisis Instruksional Hirarkis")
    par("Petunjuk: Gambarkan bagan alur hubungan kompetensi antara Tujuan Instruksional Umum (TIU) dengan 4 (empat) Tujuan Instruksional Khusus (TIK). Jelaskan keterkaitan logis penguasaan materi dari dasar regulasi hingga pengoperasian teknis sistem.")

    tbl_lk1 = doc.add_table(rows=5, cols=3)
    tbl_lk1.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_lk1.rows[0])
    for i, h in enumerate(["Kode TIK", "Kompetensi Khusus", "Prasyarat Pengetahuan Sebelumnya"]):
        tbl_lk1.rows[0].cells[i].paragraphs[0].text = h
    lk1_data = [
        ("TIK 1", "Mengenali dasar hukum, objek retribusi, dan ketentuan sarpras", "Pemahaman umum tata kelola aset pemerintah daerah"),
        ("TIK 2", "Memahami metode analisis kebutuhan diklat (DIF)", "Pengenalan tugas pokok dan fungsi operator layanan"),
        ("TIK 3", "Menerapkan prosedur penyelesaian bentrok jadwal (SOP-04)", "Penguasaan regulasi retribusi (TIK 1) & urgensi tugas (TIK 2)"),
        ("TIK 4", "Mengoperasikan fitur sistem admin SIPELOR BEDAS & GIS", "Penguasaan alur operasional dan tata kelola jadwal (TIK 3)")
    ]
    for idx, (c1, c2, c3) in enumerate(lk1_data):
        r = tbl_lk1.rows[idx + 1]
        dat_row(r, even=(idx % 2 == 1))
        r.cells[0].paragraphs[0].text = c1
        r.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        r.cells[1].paragraphs[0].text = c2
        r.cells[2].paragraphs[0].text = c3

    par("\\nLK 2: Perumusan Indikator Hasil Belajar (Format ABCD)")
    par("Petunjuk: Analisis perumusan Indikator Hasil Belajar pada masing-masing TIK menggunakan unsur Audience (A), Behavior (B), Condition (C), dan Degree (D).")

    tbl_lk2 = doc.add_table(rows=5, cols=5)
    tbl_lk2.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_lk2.rows[0])
    for i, h in enumerate(["Kode", "Audience (A)", "Behavior (B)", "Condition (C)", "Degree (D)"]):
        tbl_lk2.rows[0].cells[i].paragraphs[0].text = h
    lk2_data = [
        ("IHB 1", "Peserta pelatihan", "Menyebutkan dasar hukum retribusi sarpras", "Diberikan dokumen Perda No. 1/2024", "Minimal 3 regulasi tepat"),
        ("IHB 2", "Peserta pelatihan", "Menghitung skor DIF dan matriks DOE", "Disediakan data 7 tugas operator", "Skor dan kategori tepat 100%"),
        ("IHB 3", "Peserta pelatihan", "Menjalankan 5 tahapan negosiasi jadwal", "Dalam simulasi studi kasus bentrok", "Sesuai alur SOP-04 tanpa komplain"),
        ("IHB 4", "Peserta pelatihan", "Melakukan input reschedule & cetak BA-02", "Menggunakan aplikasi SIPELOR BEDAS", "Berhasil tersimpan dan terverifikasi")
    ]
    for idx, (c1, c2, c3, c4, c5) in enumerate(lk2_data):
        r = tbl_lk2.rows[idx + 1]
        dat_row(r, even=(idx % 2 == 1))
        r.cells[0].paragraphs[0].text = c1
        r.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        r.cells[1].paragraphs[0].text = c2
        r.cells[2].paragraphs[0].text = c3
        r.cells[3].paragraphs[0].text = c4
        r.cells[4].paragraphs[0].text = c5

    par("\\nLK 3: Matriks Kurikulum Materi Pokok dan Alokasi Jam Pelajaran (JP)")
    par("Petunjuk: Cermati pembagian bobot materi teori dan praktik laboratorium berikut:")

    tbl_lk3 = doc.add_table(rows=5, cols=4)
    tbl_lk3.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_lk3.rows[0])
    for i, h in enumerate(["Materi Pokok", "Fokus Pembahasan", "Teori (JP)", "Praktik (JP)"]):
        tbl_lk3.rows[0].cells[i].paragraphs[0].text = h
    lk3_data = [
        ("MP 1: Pembahasan Umum", "Regulasi retribusi sarpras & tata kelola aset", "2 JP", "1 JP"),
        ("MP 2: Analisis Kebutuhan Diklat", "Metode DIF & pohon keputusan DOE-HDBK-1078", "3 JP", "1 JP"),
        ("MP 3: Prosedur Bentrok Jadwal", "SOP-04, teknik komunikasi persuasif & BA-02", "2 JP", "3 JP"),
        ("MP 4: Sistem SIPELOR BEDAS", "Fitur reschedule, peta GIS Leaflet & Supabase", "1 JP", "3 JP")
    ]
    for idx, (c1, c2, c3, c4) in enumerate(lk3_data):
        r = tbl_lk3.rows[idx + 1]
        dat_row(r, even=(idx % 2 == 1))
        r.cells[0].paragraphs[0].text = c1
        r.cells[1].paragraphs[0].text = c2
        r.cells[2].paragraphs[0].text = c3
        r.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        r.cells[3].paragraphs[0].text = c4
        r.cells[3].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    par("\\nLK 4: Lembar Kerja Simulasi Studi Kasus Lapangan")
    par("Skenario: Pada hari Jumat pukul 14.00 WIB, terbit Surat Perintah Tugas dari Sekretaris Daerah untuk penggunaan Lapangan Utama Stadion Si Jalak Harupat pada hari Minggu pagi pukul 06.00–12.00 WIB untuk kegiatan Apel Siaga Bencana Daerah. Sementara itu, pada jadwal tersebut telah terdaftar dan terbayar lunas sewa pemakaian oleh Komunitas Sepak Bola Alumni SMA. Sebagai operator SIPELOR, lakukan langkah-langkah penanganan:")
    par("1. Identifikasi status hukum pemesanan dan skala prioritas kegiatan berdasarkan Perda No. 1/2024 dan SOP-04/DISPORA/2026.\\n2. Susun narasi komunikasi telepon/tatap muka yang santun dan solutif kepada perwakilan penyewa.\\n3. Siapkan opsi kompensasi (pemindahan jadwal ke slot berikutnya / lapangan latihan pendukung / voucher durasi tambahan).\\n4. Lengkapi draft formulir Berita Acara Rekonsiliasi Jadwal (BA-02) secara lengkap.")

    doc.add_page_break()

    h2("Lampiran 3. Diagram Alur Prosedur Penyelesaian Bentrok Jadwal (SOP-04)")
    par("Prosedur penyesuaian jadwal sarana olahraga daerah dilaksanakan melalui alur bertahap sebagai berikut:")

    tbl_sop = doc.add_table(rows=6, cols=4)
    tbl_sop.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_sop.rows[0])
    for i, h in enumerate(["Tahap", "Nama Langkah", "Pelaksana & Dokumen Input", "Output / Hasil Kerja"]):
        tbl_sop.rows[0].cells[i].paragraphs[0].text = h
    sop_data = [
        ("Tahap 1", "Deteksi Konflik Jadwal", "Operator SIPELOR (Notifikasi sistem / surat perintah kedinasan masuk)", "Tiket insiden jadwal aktif & identifikasi pemohon terdampak"),
        ("Tahap 2", "Analisis Prioritas & Regulasi", "Operator & Kasi Sarpras (Kriteria darurat Perda No. 1/2024)", "Lembar telaah urgensi penggunaan fasilitas daerah"),
        ("Tahap 3", "Komunikasi & Musyawarah Persuasif", "Operator Layanan & Pemohon (Daftar kontak pemesan)", "Kesepakatan jadwal pengganti & opsi kompensasi fasilitas"),
        ("Tahap 4", "Penjadwalan Ulang Sistem", "Operator SIPELOR (Menu Reschedule panel admin)", "Data booking baru terbit & QR code diperbarui pada akun pemohon"),
        ("Tahap 5", "Administrasi & Penandatanganan BA-02", "Operator, Pemohon & Kabid Sarpras (Formulir BA-02)", "Berita Acara ditandatangani 3 pihak & arsip audit trail sistem")
    ]
    for idx, (c1, c2, c3, c4) in enumerate(sop_data):
        r = tbl_sop.rows[idx + 1]
        dat_row(r, even=(idx % 2 == 1))
        r.cells[0].paragraphs[0].text = c1
        r.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        r.cells[1].paragraphs[0].text = c2
        r.cells[2].paragraphs[0].text = c3
        r.cells[3].paragraphs[0].text = c4'''

if target_str in content:
    content = content.replace(target_str, replacement_str)
    with open(target_file, 'w', encoding='utf-8') as f:
        f.write(content)
    print("Update successful!")
else:
    print("Target string not found!")
