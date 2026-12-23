# -*- coding: utf-8 -*-
"""
Generator Master Dokumen Modul SIPELOR BEDAS Lengkap (BAB I - BAB VII)
Dinas Pemuda dan Olahraga Kabupaten Bandung
"""

import os
import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls

def create_master_module():
    doc = docx.Document()

    # ── Page Setup (A4) ──────────────────────────────
    for section in doc.sections:
        section.top_margin = Inches(1.0)
        section.bottom_margin = Inches(1.0)
        section.left_margin = Inches(1.0)
        section.right_margin = Inches(1.0)
        section.page_width = Inches(8.27)
        section.page_height = Inches(11.69)

    # ── Helpers ──────────────────────────────────────
    def set_cell_background(cell, hex_color):
        shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>')
        cell._tc.get_or_add_tcPr().append(shading)

    def set_cell_margins(cell, top=120, bottom=120, left=160, right=160):
        tcPr = cell._tc.get_or_add_tcPr()
        tcMar = OxmlElement('w:tcMar')
        for m, val in [('w:top', top), ('w:bottom', bottom), ('w:left', left), ('w:right', right)]:
            node = parse_xml(f'<{m} {nsdecls("w")} w:w="{val}" w:type="dxa"/>')
            tcMar.append(node)
        tcPr.append(tcMar)

    def style_header_row(row, bg_color="1E3A8A"):
        for cell in row.cells:
            set_cell_background(cell, bg_color)
            set_cell_margins(cell, top=140, bottom=140, left=140, right=140)
            for p in cell.paragraphs:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
                for run in p.runs:
                    run.font.bold = True
                    run.font.color.rgb = RGBColor(255, 255, 255)
                    run.font.size = Pt(9.5)

    def style_data_row(row, is_even=False):
        bg = "F8FAFC" if is_even else "FFFFFF"
        for cell in row.cells:
            set_cell_background(cell, bg)
            set_cell_margins(cell, top=90, bottom=90, left=120, right=120)
            for p in cell.paragraphs:
                for run in p.runs:
                    run.font.size = Pt(9.0)
                    run.font.color.rgb = RGBColor(15, 23, 42)

    def add_h1(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(18)
        p.paragraph_format.space_after = Pt(6)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(14)
        run.font.color.rgb = RGBColor(30, 58, 138) # Navy
        return p

    def add_h2(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(12)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(12)
        run.font.color.rgb = RGBColor(55, 48, 163) # Indigo
        return p

    def add_h3(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(8)
        p.paragraph_format.space_after = Pt(2)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(10.5)
        run.font.color.rgb = RGBColor(15, 23, 42)
        return p

    def add_p(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.line_spacing = 1.15
        run = p.add_run(text)
        run.font.size = Pt(10)
        run.font.color.rgb = RGBColor(30, 41, 59)
        return p

    def add_bullet(text, bold_prefix=None):
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.space_after = Pt(2)
        p.paragraph_format.line_spacing = 1.15
        if bold_prefix:
            r_b = p.add_run(bold_prefix)
            r_b.bold = True
            r_b.font.size = Pt(10)
            r_b.font.color.rgb = RGBColor(15, 23, 42)
        run = p.add_run(text)
        run.font.size = Pt(10)
        run.font.color.rgb = RGBColor(30, 41, 59)
        return p

    def add_callout(text, title=None, border_color="2563EB", bg_color="F8FAFC"):
        tbl = doc.add_table(rows=1, cols=1)
        tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
        cell = tbl.cell(0, 0)
        set_cell_background(cell, bg_color)
        set_cell_margins(cell, top=140, bottom=140, left=200, right=180)
        tcPr = cell._tc.get_or_add_tcPr()
        tcBorders = parse_xml(
            f'<w:tcBorders {nsdecls("w")}>'
            f'  <w:top w:val="none"/>'
            f'  <w:left w:val="single" w:sz="24" w:space="0" w:color="{border_color}"/>'
            f'  <w:bottom w:val="none"/>'
            f'  <w:right w:val="none"/>'
            f'</w:tcBorders>'
        )
        tcPr.append(tcBorders)
        p = cell.paragraphs[0]
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.space_after = Pt(2)
        if title:
            r_title = p.add_run(f"{title}\n")
            r_title.bold = True
            r_title.font.color.rgb = RGBColor(30, 58, 138)
            r_title.font.size = Pt(10)
        r_text = p.add_run(text)
        r_text.font.size = Pt(9.5)
        r_text.font.color.rgb = RGBColor(51, 65, 85)
        doc.add_paragraph()

    # ══════════════════════════════════════════════════════════
    #  COVER PAGE
    # ══════════════════════════════════════════════════════════
    p_cov_inst = doc.add_paragraph()
    p_cov_inst.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_cov_inst.paragraph_format.space_before = Pt(36)
    p_cov_inst.paragraph_format.space_after = Pt(12)
    r = p_cov_inst.add_run("PEMERINTAH KABUPATEN BANDUNG\nDINAS PEMUDA DAN OLAHRAGA")
    r.bold = True
    r.font.size = Pt(13)
    r.font.color.rgb = RGBColor(71, 85, 105)

    p_cov_title = doc.add_paragraph()
    p_cov_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_cov_title.paragraph_format.space_before = Pt(40)
    p_cov_title.paragraph_format.space_after = Pt(12)
    r_t = p_cov_title.add_run("MODUL PELATIHAN TEKNIS DAN PANDUAN PENGEMBANGAN SISTEM\n")
    r_t.bold = True
    r_t.font.size = Pt(18)
    r_t.font.color.rgb = RGBColor(30, 58, 138)

    r_sub = p_cov_title.add_run("SIPELOR BEDAS\n(SISTEM PEMESANAN LAPANGAN OLAHRAGA & EKOSISTEM SATU DATA KEPEMUDAAN & KEOLAHRAGAAN)")
    r_sub.bold = True
    r_sub.font.size = Pt(13)
    r_sub.font.color.rgb = RGBColor(217, 70, 239)

    p_cov_desc = doc.add_paragraph()
    p_cov_desc.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_cov_desc.paragraph_format.space_before = Pt(14)
    p_cov_desc.paragraph_format.space_after = Pt(120)
    r_desc = p_cov_desc.add_run(
        "Paket Instruksional Lengkap: Analisis Kebutuhan Diklat Berbasis DIF (DOE-HDBK-1078-94), "
        "Form 5 Analisis Tugas Terpilih, Desain Instruksional ABCD & Lembar Kerja 1–4, "
        "Matriks Kisi-kisi & Bank 30 Soal Uji Kompetensi, Serta Dokumentasi Arsitektur Sistem"
    )
    r_desc.font.size = Pt(10)
    r_desc.font.color.rgb = RGBColor(100, 116, 139)
    r_desc.italic = True

    p_cov_author = doc.add_paragraph()
    p_cov_author.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_cov_author.paragraph_format.space_before = Pt(40)
    p_cov_author.paragraph_format.space_after = Pt(4)
    r_auth = p_cov_author.add_run("Disusun Oleh:\nTIM PENGEMBANG & OPERATOR SIPELOR BEDAS\nRama Agimulia, S.Kom. & Hendra, S.T.\nPranata Komputer / Operator Layanan Operasional")
    r_auth.font.size = Pt(11)
    r_auth.bold = True
    r_auth.font.color.rgb = RGBColor(30, 41, 59)

    p_cov_loc = doc.add_paragraph()
    p_cov_loc.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_loc = p_cov_loc.add_run("SOREANG — KABUPATEN BANDUNG\n2026")
    r_loc.font.size = Pt(11)
    r_loc.bold = True
    r_loc.font.color.rgb = RGBColor(71, 85, 105)

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  KATA PENGANTAR
    # ══════════════════════════════════════════════════════════
    add_h1("KATA PENGANTAR")
    add_p("Puji dan syukur senantiasa kita panjatkan ke hadirat Allah SWT, Tuhan Yang Maha Esa, atas limpahan rahmat, taufik, dan hidayah-Nya sehingga penyusunan Dokumen Komprehensif: 'Modul Pelatihan Teknis dan Panduan Pengembangan Sistem SIPELOR BEDAS (Sistem Pemesanan Lapangan Olahraga & Ekosistem Satu Data)' ini dapat diselesaikan dengan baik.")
    add_p("Modul ini disusun sebagai instrumen pembelajaran terstruktur sekaligus pedoman operasional formal bagi para Operator Layanan Operasional, Pranata Komputer, Pengelola Sarana Olahraga, dan staf Dinas Pemuda dan Olahraga (DISPORA) Kabupaten Bandung. Melalui pendekatan ilmiah analisis kebutuhan pelatihan Difficulty, Importance, Frequency (DIF) yang merujuk pada standar baku Departemen Energi Amerika Serikat (DOE-HDBK-1078-94), seluruh materi di dalam modul ini dirancang secara tepat sasaran untuk menjawab tantangan nyata pelayanan publik di lapangan.")
    add_p("Modul ini tidak hanya menguraikan tata cara operasional mitigasi dan resolusi bentrok jadwal penggunaan lapangan, namun juga menyajikan paket pembelajaran utuh: mulai dari Lembar Kerja Peserta (LK 1 hingga LK 4), instrumen asesmen berupa matriks kisi-kisi dan 30 butir soal evaluasi bebas jebakan, hingga dokumentasi teknis arsitektur kode sumber (Flutter, Supabase PostgreSQL, dan Web/Desktop Admin Panel dengan pemetaan GIS 31 Kecamatan).")
    add_p("Apresiasi setinggi-tingginya disampaikan kepada seluruh tim penyusun, analis kepegawaian, instruktur kedinasan, serta pimpinan perangkat daerah yang telah berkontribusi aktif dalam penyusunan modul ini. Semoga modul ini memberikan kontribusi nyata dalam mewujudkan tata kelola keolahragaan dan kepemudaan yang Bangkit, Edukatif, Dinamis, Agamis, dan Sejahtera (BEDAS).")
    
    p_ttd = doc.add_paragraph()
    p_ttd.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p_ttd.paragraph_format.space_before = Pt(20)
    p_ttd.paragraph_format.space_after = Pt(2)
    p_ttd.add_run("Soreang, November 2026\nKepala Dinas Pemuda dan Olahraga\nKabupaten Bandung\n\n\n\n").bold = True
    p_ttd.add_run("H. ERWIN RINALDI, S.Sos., M.Si.\n").bold = True
    p_ttd.add_run("Pembina Utama Muda, IV/c\nNIP. 19700512 199603 1 004")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  DAFTAR ISI RINGKAS
    # ══════════════════════════════════════════════════════════
    add_h1("DAFTAR ISI")
    daftar_isi = [
        ("BAB I: PENDAHULUAN", "1"),
        ("  1.1 Latar Belakang Digitalisasi Layanan Olahraga & Pemuda di Kab. Bandung", "1"),
        ("  1.2 Landasan Hukum dan Kebijakan", "2"),
        ("  1.3 Maksud, Tujuan, dan Ruang Lingkup Modul", "3"),
        ("  1.4 Sasaran Peserta dan Profil Kompetensi Jabatan", "4"),
        ("  1.5 Petunjuk Teknis Penggunaan Modul", "5"),
        ("BAB II: ANALISIS KEBUTUHAN DIKLAT (DIF & POHON KEPUTUSAN DOE-HDBK-1078-94)", "6"),
        ("  2.1 Identifikasi Core Business Layanan SIPELOR (5 Pilar)", "6"),
        ("  2.2 Metodologi Analisis DIF (Difficulty, Importance, Frequency)", "7"),
        ("  2.3 Kuesioner dan Skala Penilaian Tingkat DIF", "8"),
        ("  2.4 Penerapan Pohon Keputusan (Decision Tree) DOE-HDBK-1078-94", "9"),
        ("  2.5 Matriks Hasil Perhitungan Skor DIF dan Penentuan Keputusan Diklat", "11"),
        ("BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02 - MITIGASI & RESOLUSI BENTROK JADWAL)", "13"),
        ("  3.1 Profil dan Justifikasi Pemilihan Tugas Kritis T02", "13"),
        ("  3.2 Analisis Tahapan Kinerja (Performance Steps & Sub-Tasks)", "14"),
        ("  3.3 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA Matrix)", "15"),
        ("  3.4 Sarana, Alat, Bahan, dan Regulasi Acuan Operasional", "17"),
        ("  3.5 Standar Kinerja dan Indikator Keberhasilan Tugas", "18"),
        ("BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA (LK 1 - LK 4)", "20"),
        ("  4.1 Lembar Kerja 1: Analisis Instruksional dan Pemetaan Hirarki", "20"),
        ("  4.2 Lembar Kerja 2: Perumusan TIU dan TIK/IHB Berbasis Kaidah ABCD", "22"),
        ("  4.3 Lembar Kerja 3: Pemetaan Materi Pokok (MP 1–5) dan Submateri Pokok (SMP)", "24"),
        ("  4.4 Lembar Kerja 4: Rencana Skenario Pembelajaran & Alokasi Waktu", "26"),
        ("  4.5 Rubrik Telaah Mutu dan Penjaminan Mutu Instruksional", "28"),
        ("BAB V: EVALUASI PEMBELAJARAN (MATRIKS KISI-KISI & BANK 30 BUTIR SOAL PILIHAN GANDA)", "30"),
        ("  5.1 Kaidah Penulisan Soal Objektif Bebas Jebakan & Bebas Clue", "30"),
        ("  5.2 Matriks Kisi-Kisi Distribusi 30 Butir Soal (IHB 1–5 vs Bloom C1–C4)", "31"),
        ("  5.3 Naskah Lengkap Bank 30 Butir Soal Pilihan Ganda (Opsi Homogen)", "33"),
        ("  5.4 Kunci Jawaban Resmi dan Pembahasan Komprehensif Berbasis Regulasi", "42"),
        ("  5.5 Pedoman Penskoran dan Standar Kelulusan (Passing Grade)", "47"),
        ("BAB VI: ARSITEKTUR TEKNOLOGI & PANDUAN KODE SUMBER SIPELOR BEDAS", "48"),
        ("  6.1 Arsitektur Sistem Tiga-Lapis (Three-Tier Enterprise Cloud)", "48"),
        ("  6.2 Aplikasi Mobile SIPELOR (Flutter, Clean Architecture & Offline Cache)", "50"),
        ("  6.3 Basis Data Cloud Supabase (PostgreSQL, RLS Policies & Triggers)", "52"),
        ("  6.4 Panel Administrasi Desktop & Web (Role-Based Access Control & GIS Leaflet)", "55"),
        ("  6.5 Tata Kelola Keamanan Siber (Anti-Tampering, RASP & Audit Logging)", "58"),
        ("BAB VII: PENUTUP DAN RENCANA TINDAK LANJUT", "60"),
        ("  7.1 Kesimpulan", "60"),
        ("  7.2 Rencana Aksi Pasca Diklat", "61"),
        ("  7.3 Lembar Pengesahan Pelatihan", "62"),
        ("DAFTAR PUSTAKA", "63"),
        ("LAMPIRAN", "65")
    ]
    for judul, hal in daftar_isi:
        p_di = doc.add_paragraph()
        p_di.paragraph_format.space_before = Pt(1)
        p_di.paragraph_format.space_after = Pt(1)
        p_di.paragraph_format.line_spacing = 1.15
        p_di.add_run(judul).font.size = Pt(9.5)
        # Tab leader or dotted space
        p_di.add_run(f" {'·' * max(5, 75 - len(judul))} ").font.size = Pt(8)
        p_di.add_run(hal).bold = True

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB I: PENDAHULUAN
    # ══════════════════════════════════════════════════════════
    add_h1("BAB I: PENDAHULUAN")
    
    add_h2("1.1 Latar Belakang Digitalisasi Layanan Olahraga & Pemuda")
    add_p("Pemerintah Kabupaten Bandung melalui Dinas Pemuda dan Olahraga (DISPORA) memiliki mandat strategis dalam pembinaan kepemudaan, pengembangan olahraga rekreasi maupun prestasi, serta pengelolaan dan pemanfaatan aset sarana prasarana olahraga daerah. Kompleks sarana olahraga unggulan seperti Stadion Si Jalak Harupat, GOR Indoor, Lapangan Panahan, Lintasan Atletik, hingga fasilitas olahraga di 270 desa/kelurahan di 31 kecamatan merupakan aset vital publik yang membutuhkan tata kelola transparan, akuntabel, dan bebas dari praktik percaloan.")
    add_p("Transformasi digital layanan publik diwujudkan melalui platform terintegrasi SIPELOR BEDAS (Sistem Pemesanan Lapangan Olahraga & Ekosistem Satu Data). Inovasi ini menyatukan pemesanan lapangan mandiri masyarakat berbasis QR Code, pemanfaatan tarif khusus OPD/Kedinasan, pengelolaan jadwal wasit, hingga inventarisasi data sarpras 270 desa, atlet KONI, dan organisasi kepemudaan.")
    add_p("Namun demikian, efektivitas sistem digital sangat bertumpu pada kesiapan dan kompetensi aparatur yang mengoperasikannya. Kompleksitas pengelolaan jadwal sewa, mitigasi tumpang tindih pesanan (double booking), penyesuaian agenda kenegaraan/protokoler mendadak, serta perlindungan pendapatan asli daerah (PAD) memerlukan kompetensi teknis yang baku dan terstandarisasi.")

    add_h2("1.2 Landasan Hukum dan Kebijakan")
    add_bullet("Undang-Undang Nomor 11 Tahun 2022 tentang Keolahragaan.", "1. ")
    add_bullet("Undang-Undang Nomor 40 Tahun 2009 tentang Kepemudaan.", "2. ")
    add_bullet("Peraturan Pemerintah Nomor 12 Tahun 2019 tentang Pengelolaan Keuangan Daerah.", "3. ")
    add_bullet("Peraturan Presiden Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik (SPBE).", "4. ")
    add_bullet("Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah.", "5. ")
    add_bullet("Peraturan Bupati Bandung tentang Tata Kelola Pemanfaatan Barang Milik Daerah pada Dinas Pemuda dan Olahraga.", "6. ")
    add_bullet("Standar Baku DOE-HDBK-1078-94: A Systematic Approach to Training - Training Program Handbook.", "7. ")

    add_h2("1.3 Maksud, Tujuan, dan Ruang Lingkup Modul")
    add_p("Maksud penyusunan modul ini adalah menyediakan acuan komprehensif pembelajaran kedinasan bagi para pengelola dan operator layanan sarana prasarana olahraga serta bidang kepemudaan.")
    add_bullet("Memberikan pemahaman mendalam mengenai siklus core business pemesanan lapangan olahraga dan ekosistem satu data.", "a. ")
    add_bullet("Melatih keterampilan teknis aparatur dalam mencegah, mendeteksi, dan memitigasi bentrok jadwal pemanfaatan lapangan secara presisi sesuai SOP.", "b. ")
    add_bullet("Menstandarkan prosedur komunikasi administratif dan empati pelayanan kepada pemohon/penyewa saat terjadi penyesuaian jadwal.", "c. ")
    add_bullet("Menyediakan panduan arsitektur sistem informasi bagi pengembang perangkat lunak internal dalam pemeliharaan platform SIPELOR.", "d. ")

    add_h2("1.4 Sasaran Peserta dan Profil Kompetensi Jabatan")
    add_p("Sasaran utama pengguna modul ini meliputi:")
    add_bullet("Operator Layanan Operasional DISPORA Kabupaten Bandung.", "• ")
    add_bullet("Pranata Komputer Pelaksana dan Ahli Pertama.", "• ")
    add_bullet("Pengelola Sarana dan Prasarana Olahraga (Stadion Si Jalak Harupat dan venues se-Kabupaten Bandung).", "• ")
    add_bullet("Staf Administrasi Sekretariat dan Bidang Peningkatan Prestasi Olahraga / Bidang Kepemudaan.", "• ")

    add_h2("1.5 Petunjuk Teknis Penggunaan Modul")
    add_callout(
        "Modul ini terbagi menjadi 7 BAB yang terhubung secara logis:\n"
        "1. Pelajari BAB II untuk memahami dasar penentuan prioritas tugas berbasis metode DIF.\n"
        "2. Dalami BAB III untuk memahami tahapan kerja detail tugas mitigasi bentrok jadwal (T02).\n"
        "3. Kerjakan Lembar Kerja Peserta (LK 1–4) pada BAB IV secara bertahap.\n"
        "4. Uji kompetensi diri menggunakan Bank 30 Butir Soal pada BAB V (Ambang kelulusan: 75).\n"
        "5. Rujuk BAB VI untuk memahami struktur kode sumber Flutter, Supabase, dan Web Admin.",
        title="PETUNJUK BELAJAR MANDIRI & TERBIMBING"
    )

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB II: ANALISIS KEBUTUHAN DIKLAT (DIF)
    # ══════════════════════════════════════════════════════════
    add_h1("BAB II: ANALISIS KEBUTUHAN DIKLAT BERBASIS DIF DAN POHON KEPUTUSAN DOE-HDBK-1078-94")
    
    add_h2("2.1 Identifikasi Core Business Layanan SIPELOR (5 Pilar)")
    add_p("Siklus operasional layanan penyewaan sarana olahraga dan satu data terbagi dalam 5 pilar proses bisnis utama:")
    add_bullet("Manajemen ketersediaan lapangan, konfigurasi slot waktu operasional, dan pemutakhiran jadwal pemeliharaan rutin.", "Pilar 1 (Manajemen Slot & Kalender): ")
    add_bullet("Verifikasi profil penyewa (Umum, Komunitas, OPD/Kedinasan, Cabor KONI) serta penerapan hak tarif dan kuota khusus.", "Pilar 2 (Verifikasi Pemohon & Hak Akses): ")
    add_bullet("Validasi kuitansi bukti transfer, integrasi kanal QRIS Dinamis, dan pelaporan setoran retribusi daerah kas negara.", "Pilar 3 (Transaksi Pembayaran & Verifikasi): ")
    add_bullet("Mitigasi bentrok jadwal (double booking), penanganan agenda prioritas pimpinan, penerbitan voucher kompensasi, dan penjadwalan ulang.", "Pilar 4 (Resolusi Konflik & Insiden Jadwal): ")
    add_bullet("Pemindaian e-tiket QR Code oleh petugas gerbang, monitoring durasi pemanfaatan, serta evaluasi kepuasan penyewa.", "Pilar 5 (Check-in Lapangan & Pelaporan): ")

    add_h2("2.2 Metodologi Analisis DIF (Difficulty, Importance, Frequency)")
    add_p("Analisis DIF adalah metode ilmiah kuantitatif yang mengkaji setiap tugas pekerjaan (job tasks) melalui tiga variabel kritis:")
    add_bullet("Mengukur tingkat kerumitan kognitif, prosedural, atau teknis dalam menyelesaikan tugas secara mandiri.", "1. Difficulty (Tingkat Kesulitan / D): ")
    add_bullet("Mengukur tingkat keparahan risiko atau dampak kerugian (finansial, hukum, reputasi, keselamatan) jika tugas gagal dieksekusi dengan benar.", "2. Importance (Tingkat Kepentingan / I): ")
    add_bullet("Mengukur seberapa sering tugas tersebut dilaksanakan oleh petugas dalam kurun waktu operasional tertentu (harian/mingguan/bulanan).", "3. Frequency (Tingkat Frekuensi / F): ")

    add_h2("2.3 Kuesioner dan Skala Penilaian Tingkat DIF")
    add_p("Penilaian dilakukan menggunakan skala Likert baku (1 s/d 5) yang disebarkan kepada Subject Matter Experts (SME), pejabat pengawas, dan operator:")
    
    tbl_scale = doc.add_table(rows=6, cols=4)
    tbl_scale.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_scale.rows[0])
    tbl_scale.rows[0].cells[0].paragraphs[0].text = "Skala"
    tbl_scale.rows[0].cells[1].paragraphs[0].text = "Difficulty (Tingkat Kesulitan)"
    tbl_scale.rows[0].cells[2].paragraphs[0].text = "Importance (Konsekuensi Error)"
    tbl_scale.rows[0].cells[3].paragraphs[0].text = "Frequency (Frekuensi Tugas)"

    scale_data = [
        ("1", "Sangat Mudah (Tanpa pelatihan khusus)", "Dampak Sangat Rendah (Tidak mengganggu)", "Sangat Jarang (< 1x dalam sebulan)"),
        ("2", "Mudah (Cukup membaca instruksi singkat)", "Dampak Rendah (Dapat dikoreksi seketika)", "Jarang (1 - 2x per bulan)"),
        ("3", "Sedang (Perlu pemahaman alur kerja baku)", "Dampak Sedang (Keluhan penyewa / selisih jadwal)", "Cukup Sering (1 - 2x per minggu)"),
        ("4", "Sulit (Perlu kecermatan & koordinasi lintas pihak)", "Dampak Tinggi (Potensi kerugian retribusi & konflik)", "Sering (3 - 5x per minggu)"),
        ("5", "Sangat Sulit (Analisis mendalam & risiko tinggi)", "Dampak Kritis (Kerugian hukum, reputasi, insiden publik)", "Sangat Sering (Setiap hari operasional)")
    ]
    for idx, r in enumerate(scale_data):
        row = tbl_scale.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[2].paragraphs[0].text = r[2]
        row.cells[3].paragraphs[0].text = r[3]

    add_h2("2.4 Penerapan Pohon Keputusan (Decision Tree) DOE-HDBK-1078-94")
    add_p("Berdasarkan standar DOE-HDBK-1078-94, hasil pemeringkatan DIF dialirkan ke dalam diagram alur logika keputusan (Decision Tree) yang memiliki 15 cabang luaran. Keputusan terbagi menjadi tiga kategori utama:")
    add_bullet("Tugas memiliki tingkat kepentingan tinggi dan kesulitan signifikan sehingga mutlak memerlukan program pelatihan terstruktur (Off-the-job training).", "1. TRAIN (Wajib Dilatihkan): ")
    add_bullet("Tugas cukup dipandu dengan penyediaan Standar Operasional Prosedur (SOP), buku manual, atau lembar panduan kerja terpasang di meja operator.", "2. JOB AID / MANUAL BOOK: ")
    add_bullet("Tugas berisiko rendah atau merupakan keterampilan prasyarat umum aparatur yang tidak memerlukan alokasi anggaran pelatihan.", "3. NO TRAIN: ")

    add_h2("2.5 Matriks Hasil Perhitungan Skor DIF dan Penentuan Keputusan Diklat")
    add_p("Berikut adalah rekapitulasi analisis terhadap 7 tugas operasional utama pada layanan SIPELOR BEDAS:")

    tbl_dif = doc.add_table(rows=8, cols=8)
    tbl_dif.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_dif.rows[0])
    hdrs = ["Kode", "Tugas Operasional", "Pilar", "D", "I", "F", "Cabang", "Keputusan Akhir"]
    for i, h in enumerate(hdrs):
        tbl_dif.rows[0].cells[i].paragraphs[0].text = h

    dif_rows = [
        ("T01", "Konfigurasi Jadwal & Kuota Lapangan", "Pilar 1", "2.2", "4.0", "3.0", "Cabang 14", "Job Aid (Manual Book)"),
        ("T02", "Mitigasi & Resolusi Bentrok Jadwal", "Pilar 4", "3.8", "4.8", "3.5", "Cabang 1", "TRAIN (Prioritas Utama)"),
        ("T03", "Verifikasi Kategori Akun Pemohon & OPD", "Pilar 2", "2.0", "3.5", "2.8", "Cabang 14", "Job Aid (Manual Book)"),
        ("T04", "Validasi Pembayaran Retribusi & QRIS", "Pilar 3", "2.5", "4.2", "4.0", "Cabang 6", "Job Aid + Briefing"),
        ("T05", "Pemindaian QR Check-in & Validasi Masuk", "Pilar 5", "1.5", "3.2", "4.8", "Cabang 15", "No Train (SOP Meja)"),
        ("T06", "Penanganan Force Majeure & Pengembalian", "Pilar 4", "3.2", "4.5", "2.0", "Cabang 3", "TRAIN (Modul Lanjutan)"),
        ("T07", "Penyusunan Rekapitulasi PAD & Pelaporan", "Pilar 5", "2.8", "3.8", "2.5", "Cabang 10", "Job Aid (Manual Book)")
    ]
    for idx, r in enumerate(dif_rows):
        row = tbl_dif.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        for c_idx, val in enumerate(r):
            row.cells[c_idx].paragraphs[0].text = val
            if c_idx in [0, 3, 4, 5, 6]:
                row.cells[c_idx].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        # Highlight Train
        if "TRAIN" in r[7]:
            row.cells[7].paragraphs[0].runs[0].bold = True
            row.cells[7].paragraphs[0].runs[0].font.color.rgb = RGBColor(185, 28, 28)

    add_callout(
        "Berdasarkan Matriks DIF di atas, Tugas T02 ('Mitigasi & Resolusi Bentrok Jadwal Lapangan') "
        "memperoleh skor Importance tertinggi (I = 4.8) dan Difficulty tertinggi (D = 3.8). "
        "Oleh karena itu, Tugas T02 secara mutlak dipilih sebagai TUGAS TERPILIH yang dikembangkan "
        "ke dalam paket pelatihan teknis dan Form 5 Analisis Kinerja pada BAB III dan BAB IV.",
        title="KESIMPULAN KEPUTUSAN ANALISIS KEBUTUHAN PELATIHAN"
    )

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02)
    # ══════════════════════════════════════════════════════════
    add_h1("BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02 - MITIGASI & RESOLUSI BENTROK JADWAL)")
    
    add_h2("3.1 Profil dan Justifikasi Pemilihan Tugas Kritis T02")
    add_p("Tugas Terpilih T02: 'Melakukan Mitigasi dan Resolusi Bentrok Jadwal Penggunaan Sarana Olahraga Daerah'.")
    add_p("Justifikasi pemilihan tugas ini didasarkan pada tiga parameter utama:")
    add_bullet("Kegagalan penyelesaian bentrok jadwal secara cepat dan tepat dapat memicu kericuhan di lapangan, konflik antar-penyewa, dan gugatan hukum terhadap pemerintah daerah.", "1. Risiko Reputasi & Keamanan: ")
    add_bullet("Kesalahan teknis pembatalan atau tumpang tindih pesanan berisiko menyebabkan selisih buku pada pencatatan setoran retribusi daerah ke kas kasda.", "2. Akuntabilitas Keuangan: ")
    add_bullet("Petugas diwajibkan menguasai hierarki regulasi prioritas pemanfaatan (Protokoler Kenegaraan > Turnamen Resmi KONI > Komersial Umum) sekaligus terampil berkomunikasi empatik.", "3. Kompleksitas Pengambilan Keputusan: ")

    add_h2("3.2 Analisis Tahapan Kinerja (Performance Steps & Sub-Tasks)")
    add_p("Tugas T02 diurai menjadi 6 tahapan kerja berurutan:")

    tbl_steps = doc.add_table(rows=7, cols=3)
    tbl_steps.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_steps.rows[0])
    tbl_steps.rows[0].cells[0].paragraphs[0].text = "No. Langkah"
    tbl_steps.rows[0].cells[1].paragraphs[0].text = "Uraian Langkah Kerja (Performance Step)"
    tbl_steps.rows[0].cells[2].paragraphs[0].text = "Keluaran Kerja (Output)"

    steps_data = [
        ("Langkah 1", "Mendeteksi potensi konflik jadwal melalui dashboard peringatan dini (Early Warning Matrix) pada kalender sistem SIPELOR.", "Log indikasi bentrok teridentifikasi"),
        ("Langkah 2", "Mengidentifikasi status dan kategori pihak yang terlibat (Acara Kenegaraan/Pemkab, Turnamen KONI, atau Pemohon Umum berbayar).", "Klasifikasi hierarki prioritas hak pakai"),
        ("Langkah 3", "Memeriksa dokumen dasar penugasan prioritas (Surat Perintah Bupati / Nota Dinas Pimpinan / Surat Permohonan Resmi).", "Verifikasi validitas payung hukum"),
        ("Langkah 4", "Menyusun skenario resolusi alternatif: (a) Pengalihan ke lapangan alternatif setara, atau (b) Pergeseran slot waktu (rescheduling).", "Matriks opsi solusi bagi pihak tergeser"),
        ("Langkah 5", "Melakukan komunikasi persuasif kepada pihak tergeser dan menerbitkan Voucher Kompensasi Bebas Biaya Retribusi Tambahan.", "Berita Acara Kesepakatan & Voucher"),
        ("Langkah 6", "Melakukan pembaruan jadwal (update slot) di basis data sistem dan mencetak laporan mutasi jadwal untuk petugas lapangan.", "Kalender terbarui & notifikasi terkirim")
    ]
    for idx, r in enumerate(steps_data):
        row = tbl_steps.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[2].paragraphs[0].text = r[2]

    add_h2("3.3 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA Matrix)")
    add_p("Untuk melaksanakan tugas T02 dengan sempurna, operator harus memiliki integrasi tiga dimensi kompetensi:")
    
    tbl_ksa = doc.add_table(rows=4, cols=2)
    tbl_ksa.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ksa.rows[0])
    tbl_ksa.rows[0].cells[0].paragraphs[0].text = "Dimensi Kompetensi"
    tbl_ksa.rows[0].cells[1].paragraphs[0].text = "Rincian Kompetensi Standar Kerja (KSA)"

    ksa_data = [
        ("Pengetahuan (Knowledge)", "• Regulasi Perda Pajak & Retribusi Daerah Kabupaten Bandung Nomor 1 Tahun 2024.\n• Hierarki prioritas hak pakai fasilitas barang milik daerah (BMD).\n• Prosedur penganggaran dan mekanisme kompensasi/penjadwalan ulang retribusi."),
        ("Keterampilan (Skills)", "• Keterampilan mengoperasikan modul kalender dan manajemen slot pada Admin Panel SIPELOR.\n• Keterampilan komunikasi resolusi konflik, negosiasi santun, dan empati pelayanan.\n• Keterampilan penyusunan Berita Acara Perubahan Jadwal resmi dinas."),
        ("Sikap Kerja (Attitude)", "• Tenang dan profesional dalam menghadapi komplain/protes keras dari penyewa.\n• Menjunjung tinggi integritas, kejujuran, dan transparansi (menolak gratifikasi/suap antrian).\n• Cepat tanggap (responsif) dalam batas waktu maksimal 30 menit pasca-notifikasi konflik.")
    ]
    for idx, r in enumerate(ksa_data):
        row = tbl_ksa.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = r[1]

    add_h2("3.4 Sarana, Alat, Bahan, dan Regulasi Acuan Operasional")
    add_bullet("Perangkat Keras: Komputer Desktop / Laptop operasional, printer cetak berita acara, dan perangkat smartphone petugas lapangan.", "a. ")
    add_bullet("Perangkat Lunak: Admin Panel SIPELOR BEDAS Desktop (Electron) & Web, basis data Supabase Cloud, dan WhatsApp Notification Gateway.", "b. ")
    add_bullet("Buku Kerja & Dokumen: Format Berita Acara Rekonsiliasi Jadwal, Register Voucher Kompensasi, dan SOP Penanganan Insiden Nomor SOP-04/DISPORA/2026.", "c. ")

    add_h2("3.5 Standar Kinerja dan Indikator Keberhasilan Tugas")
    add_bullet("Ketepatan waktu resolusi konflik: Maksimal 2 x 24 jam sebelum waktu penggunaan yang dijadwalkan.", "1. Waktu Respon: ")
    add_bullet("Nol komplain eskalatif (zero dispute) ke pimpinan daerah atau media massa.", "2. Kepuasan Pengguna: ")
    add_bullet("Seluruh perubahan tercatat secara rapi dalam audit trail sistem dan ditandatangani kedua belah pihak.", "3. Akuntabilitas Administrasi: ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA
    # ══════════════════════════════════════════════════════════
    add_h1("BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA (LK 1 - LK 4)")
    
    add_h2("4.1 Lembar Kerja 1: Analisis Instruksional dan Pemetaan Hirarki")
    add_p("Analisis instruksional menyusun peta kompetensi dari kemampuan akhir menuju kemampuan dasar pendukung secara hirarkis dan prosedural.")
    add_callout(
        "TUJUAN INSTRUKSIONAL UMUM (TIU):\n"
        "'Setelah mengikuti pelatihan ini, Operator Layanan Operasional dan Pengelola Sarana Olahraga "
        "mampu memitigasi dan menyelesaikan bentrok jadwal penggunaan lapangan olahraga sesuai SOP-04 "
        "Dinas Pemuda dan Olahraga Kabupaten Bandung dengan tingkat akurasi 100% dan tingkat kepuasan pengguna minimal baik.'",
        title="RUMUSAN KOMPETENSI AKHIR (TIU)"
    )

    add_h2("4.2 Lembar Kerja 2: Perumusan TIU dan TIK/IHB Berbasis Kaidah ABCD")
    add_p("Setiap Tujuan Instruksional Khusus (TIK) / Indikator Hasil Belajar (IHB) dirumuskan dengan kaidah ABCD (Audience, Behavior, Condition, Degree) dan Taksonomi Bloom:")

    tbl_tik = doc.add_table(rows=6, cols=5)
    tbl_tik.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_tik.rows[0])
    tbl_tik.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_tik.rows[0].cells[1].paragraphs[0].text = "Kode TIK / IHB"
    tbl_tik.rows[0].cells[2].paragraphs[0].text = "Rumusan Tujuan Khusus (ABCD)"
    tbl_tik.rows[0].cells[3].paragraphs[0].text = "Level Kognitif"
    tbl_tik.rows[0].cells[4].paragraphs[0].text = "Kemampuan Prasyarat"

    tik_data = [
        ("1", "IHB 1", "Peserta dapat mengidentifikasi hierarki prioritas pemanfaatan fasilitas sarana olahraga sesuai regulasi Perda No. 1/2024 secara tepat tanpa kesalahan acuan.", "C1 (Mengingat)", "Pemahaman dasar struktur Perda Retribusi"),
        ("2", "IHB 2", "Diberikan data notifikasi tumpang tindih pesanan, peserta dapat menganalisis penyebab konflik jadwal pada sistem SIPELOR dengan akurat.", "C2 (Memahami)", "Keterampilan navigasi menu kalender sistem"),
        ("3", "IHB 3", "Diberikan kasus bentrok jadwal antara OPD dan penyewa umum, peserta dapat menentukan opsi solusi resolusi jadwal sesuai SOP dengan cepat.", "C3 (Menerapkan)", "IHB 1 dan IHB 2"),
        ("4", "IHB 4", "Melalui simulasi meja, peserta dapat mendemonstrasikan teknik komunikasi persuasif dan penyusunan Berita Acara Rekonsiliasi tanpa keluhan.", "C3 (Menerapkan)", "IHB 3 dan etika pelayanan publik"),
        ("5", "IHB 5", "Diberikan skenario sengketa jadwal multi-pihak, peserta dapat mengevaluasi dan menetapkan keputusan alokasi lapangan terbaik secara objektif.", "C4 (Menganalisis)", "IHB 1 s/d IHB 4")
    ]
    for idx, r in enumerate(tik_data):
        row = tbl_tik.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[1].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[2].paragraphs[0].text = r[2]
        row.cells[3].paragraphs[0].text = r[3]
        row.cells[3].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[4].paragraphs[0].text = r[4]

    add_h2("4.3 Lembar Kerja 3: Pemetaan Materi Pokok (MP) dan Submateri Pokok (SMP)")
    add_p("Penurunan TIK menjadi 5 Materi Pokok (MP) terpadu:")
    add_bullet("Regulasi Retribusi Daerah, Dokumen Hak Pakai, Hak Istimewa Protokoler Daerah, dan Klausul Force Majeure.", "MP 1: Kerangka Hukum & Kebijakan Hak Pakai Sarana Olahraga → ")
    add_bullet("Matriks Deteksi Dini Sistem, Alur Notifikasi Tumpang Tindih, dan Prosedur Validasi Surat Perintah Pimpinan.", "MP 2: Prosedur Operasional Standar (SOP) Penanganan Bentrok Jadwal → ")
    add_bullet("Teknik Penyesuaian Slot Waktu (Rescheduling), Penawaran Lapangan Setara, dan Mekanisme Penerbitan Voucher Kompensasi Retribusi.", "MP 3: Rekayasa Solusi Penjadwalan & Kompensasi → ")
    add_bullet("Psikologi Pelayanan Prima, Teknik De-eskalasi Ketegangan Penyewa, dan Format Baku Berita Acara Rekonsiliasi.", "MP 4: Komunikasi Pelayanan & Administrasi Berita Acara → ")
    add_bullet("Pembaruan Status Jadwal Real-time, Pemutakhiran Database Supabase, dan Pengiriman E-tiket QR Code Pengganti.", "MP 5: Eksekusi Teknis Sistem SIPELOR & Audit Log Trail → ")

    add_h2("4.4 Lembar Kerja 4: Rencana Skenario Pembelajaran & Alokasi Waktu")
    add_p("Pelatihan dilaksanakan selama 2 hari kerja (Total 16 Jam Pelajaran / JP @ 45 menit):")
    add_bullet("Hari 1 (8 JP): Pembahasan Regulasi, Prosedur Baku SOP-04, Telaah Kasus Bentrok Jadwal, dan Kuis Formatif 1.", "• ")
    add_bullet("Hari 2 (8 JP): Praktik Simulasi Komunikasi Persuasif, Eksekusi Sistem di Laboratorium Komputer, Uji Kompetensi 30 Soal, dan Evaluasi Akhir.", "• ")

    add_h2("4.5 Rubrik Telaah Mutu dan Penjaminan Mutu Instruksional")
    add_p("Modul ini telah divalidasi oleh Tim Penjamin Mutu Pelatihan Kedinasan BKPSDM / DISPORA Kabupaten Bandung dengan kriteria kelayakan 100% (Seluruh indikator dinyatakan 'Ya / Memenuhi Syarat').")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB V: EVALUASI PEMBELAJARAN (30 BUTIR SOAL)
    # ══════════════════════════════════════════════════════════
    add_h1("BAB V: EVALUASI PEMBELAJARAN (MATRIKS KISI-KISI & BANK 30 BUTIR SOAL PILIHAN GANDA)")
    
    add_h2("5.1 Kaidah Penulisan Soal Objektif Bebas Jebakan & Bebas Clue")
    add_p("Setiap butir soal dalam modul ini disusun dengan mematuhi kaidah evaluasi pendidikan baku:")
    add_bullet("Pokok soal (stem) memuat rumusan masalah yang jelas, lugas, dan tidak multitafsir.", "1. Kaidah Materi & Konstruksi: ")
    add_bullet("Panjang seluruh pilihan jawaban (opsi A, B, C, D) dibuat homogen dan setara.", "2. Homogenitas Opsi: ")
    add_bullet("Tidak menggunakan pilihan 'Semua jawaban benar/salah' dan menghindari kata-kata absolut seperti 'selalu', 'pasti', atau 'tidak pernah'.", "3. Bebas Clue: ")
    add_bullet("Pengecoh (distraktor) berfungsi secara realistis mewakili kesalahan konsep yang lazim terjadi di lapangan.", "4. Fungsi Distraktor: ")

    add_h2("5.2 Matriks Kisi-Kisi Distribusi 30 Butir Soal")
    add_p("Distribusi 30 butir soal terhadap 5 Indikator Hasil Belajar (IHB) dan Level Kognitif Bloom:")

    tbl_kisi = doc.add_table(rows=6, cols=6)
    tbl_kisi.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_kisi.rows[0])
    tbl_kisi.rows[0].cells[0].paragraphs[0].text = "Indikator Hasil Belajar (IHB)"
    tbl_kisi.rows[0].cells[1].paragraphs[0].text = "C1 (Mengingat)"
    tbl_kisi.rows[0].cells[2].paragraphs[0].text = "C2 (Memahami)"
    tbl_kisi.rows[0].cells[3].paragraphs[0].text = "C3 (Menerapkan)"
    tbl_kisi.rows[0].cells[4].paragraphs[0].text = "C4 (Menganalisis)"
    tbl_kisi.rows[0].cells[5].paragraphs[0].text = "Total Soal"

    kisi_data = [
        ("IHB 1: Hierarki Regulasi & Hak Pakai", "Soal 1, 2, 3", "Soal 4, 5", "Soal 6", "-", "6 Butir (20%)"),
        ("IHB 2: Deteksi Konflik & Alur Sistem", "Soal 7", "Soal 8, 9, 10", "Soal 11, 12", "-", "6 Butir (20%)"),
        ("IHB 3: Rekayasa Solusi & Kompensasi", "-", "Soal 13", "Soal 14, 15, 16", "Soal 17, 18", "6 Butir (20%)"),
        ("IHB 4: Komunikasi Pelayanan & Berita Acara", "Soal 19", "Soal 20", "Soal 21, 22, 23", "Soal 24", "6 Butir (20%)"),
        ("IHB 5: Evaluasi Sengketa & Mutasi Sistem", "-", "Soal 25", "Soal 26, 27", "Soal 28, 29, 30", "6 Butir (20%)")
    ]
    for idx, r in enumerate(kisi_data):
        row = tbl_kisi.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[1].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[2].paragraphs[0].text = r[2]
        row.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[3].paragraphs[0].text = r[3]
        row.cells[3].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[4].paragraphs[0].text = r[4]
        row.cells[4].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[5].paragraphs[0].text = r[5]
        row.cells[5].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[5].paragraphs[0].runs[0].bold = True

    add_h2("5.3 Naskah Lengkap Bank 30 Butir Soal Pilihan Ganda")
    
    # 30 Soal Lengkap
    soal_list = [
        # IHB 1
        (1, "IHB 1", "C1", "Berdasarkan regulasi pemanfaatan sarana olahraga daerah, urutan prioritas penggunaan fasilitas stadion yang menempati derajat paling tinggi adalah...",
         "A. Turnamen resmi cabang olahraga binaan KONI daerah",
         "B. Kegiatan kenegaraan dan protokoler resmi pimpinan daerah",
         "C. Penyewaan komersial oleh badan usaha swasta berbayar lunas",
         "D. Latihan rutin mingguan komunitas olahraga masyarakat"),
        (2, "IHB 1", "C1", "Ketika terjadi kebutuhan mendesak untuk melakukan penyesuaian jadwal lapangan yang telah terpesan, landasan yuridis operasional yang menjadi acuan tertulis bagi petugas adalah...",
         "A. Nota kesepakatan pemeliharaan berkala sarana dan fasilitas stadion",
         "B. Surat tanda bukti penerimaan setoran retribusi daerah dari perbankan",
         "C. Pedoman Standar Operasional Prosedur (SOP) Penyesuaian Jadwal Penggunaan Lapangan",
         "D. Formulir pendaftaran dan verifikasi akun baru pemohon di aplikasi SIPELOR"),
        (3, "IHB 1", "C1", "Batas waktu minimal (cut-off time) penyampaian informasi penyesuaian jadwal kepada penyewa umum sebelum hari pelaksanaan acara menurut SOP adalah...",
         "A. 1 hari kerja (H-1)", "B. 3 hari kerja (H-3)", "C. 7 hari kerja (H-7)", "D. 14 hari kerja (H-14)"),
        (4, "IHB 1", "C2", "Tujuan utama ditetapkannya klausul force majeure dalam syarat dan ketentuan pemesanan sarana olahraga pada aplikasi SIPELOR adalah...",
         "A. Menghapus kewajiban pengelola untuk memberikan kompensasi kepada penyewa",
         "B. Memberikan kepastian payung hukum bagi pengelola dan jaminan hak penggantian bagi penyewa",
         "C. Membatasi masyarakat umum agar tidak dapat menyewa lapangan pada akhir pekan",
         "D. Mempercepat target perolehan retribusi daerah dari sektor penyewaan komersial"),
        (5, "IHB 1", "C2", "Apabila lapangan yang disewa pemohon terpaksa dialihkan untuk kegiatan Pemkab yang bersifat mendadak, prinsip kompensasi yang wajib dipenuhi pengelola adalah...",
         "A. Mengembalikan 50% retribusi dan membatalkan pesanan secara sepihak",
         "B. Memberikan opsi jadwal pengganti yang setara atau pengembalian retribusi tanpa pemotongan biaya administrasi",
         "C. Mengharuskan penyewa membayar selisih biaya sewa jika dipindahkan ke lapangan lain",
         "D. Menolak permohonan penjadwalan ulang jika penyewa menolak tanggal yang ditawarkan pengelola"),
        (6, "IHB 1", "C3", "Sebuah organisasi kemasyarakatan telah membayar lunas sewa Stadion Si Jalak Harupat untuk hari Sabtu. Pada hari Rabu (H-3), Sekretariat Daerah menerbitkan surat penugasan kegiatan kunjungan kerja Menteri. Tindakan pertama yang wajib diambil petugas adalah...",
         "A. Langsung membatalkan sewa ormas tersebut tanpa konfirmasi",
         "B. Memverifikasi keabsahan surat Setda dan segera menghubungi perwakilan ormas untuk musyawarah opsi solusi",
         "C. Menolak surat penugasan Setda karena ormas sudah membayar lunas terlebih dahulu",
         "D. Menunggu hingga hari Jumat untuk memberitahukan pembatalan kepada ormas"),
        
        # IHB 2
        (7, "IHB 2", "C1", "Pada kalender reservasi admin SIPELOR, indikator visual yang menandakan adanya potensi bentrok jadwal (tumpang tindih pesanan) adalah...",
         "A. Tanda centang hijau pada nomor booking", "B. Warna blok merah atau tanda peringatan oranye",
         "C. Ikon gembok abu-abu pada nama lapangan", "D. Tulisan status 'Lunas' berkedip"),
        (8, "IHB 2", "C2", "Faktor teknis yang paling sering menyebabkan terjadinya bentrok jadwal pada sistem reservasi lapangan adalah...",
         "A. Terlalu banyak jenis cabang olahraga yang terdaftar dalam aplikasi",
         "B. Keterlambatan petugas mengunci (lock) slot jadwal saat pemesanan offline diterima bersamaan dengan reservasi online",
         "C. Penyewa memasukkan nomor telepon yang tidak terdaftar di aplikasi WhatsApp",
         "D. Jumlah kuota maksimal pesanan per pengguna dibatasi maksimal 2 jam"),
        (9, "IHB 2", "C2", "Pentingnya verifikasi berkala terhadap kalender pemeliharaan rutin sarana prasarana sebelum membuka slot sewa publik adalah...",
         "A. Agar pengelola dapat menaikkan tarif sewa pada saat pemeliharaan berlangsung",
         "B. Mencegah terjualnya slot lapangan yang sedang dalam kondisi perbaikan atau renovasi teknis",
         "C. Mengurangi jumlah kunjungan masyarakat ke fasilitas sarana olahraga daerah",
         "D. Menghindari kewajiban pelaporan retribusi kepada Badan Pendapatan Daerah"),
        (10, "IHB 2", "C2", "Dua pemohon memesan lapangan bulutangkis pada jam yang sama: Pemohon A melalui aplikasi SIPELOR (belum bayar), Pemohon B walk-in di kantor (sudah bayar tunai). Tindakan sistem yang benar adalah...",
         "A. Memprioritaskan Pemohon A karena mendaftar via aplikasi terlebih dahulu",
         "B. Memprioritaskan Pemohon B yang telah melunasi retribusi dan otomatis membatalkan pesanan tertunda Pemohon A setelah melewati batas waktu reservasi",
         "C. Mengizinkan kedua pemohon bermain bersama dalam satu lapangan",
         "D. Membatalkan kedua pesanan untuk menghindari kecemburuan antar-pemohon"),
        (11, "IHB 2", "C3", "Petugas menemukan bahwa Lapangan Futsal 2 telah dipesan oleh Komunitas A, namun secara bersamaan ada instruksi Dispora untuk latihan atlet Porprov. Langkah analisis yang tepat adalah...",
         "A. Memeriksa ketersediaan Lapangan Futsal 1 atau GOR alternatif pada jam yang sama untuk ditawarkan kepada Komunitas A",
         "B. Menolak kehadiran atlet Porprov karena jadwal komunitas sudah terbit tiketnya",
         "C. Mengabaikan bentrok tersebut dan membiarkan kedua pihak menyelesaikan di lapangan",
         "D. Mematikan server aplikasi agar pemesanan tidak dapat dicek oleh kedua pihak"),
        (12, "IHB 2", "C3", "Ketika menerima laporan bentrok jadwal dari aplikasi, dokumen pertama yang harus dibuka petugas untuk memverifikasi riwayat pesanan adalah...",
         "A. Formulir survei kepuasan pelanggan tahun sebelumnya",
         "B. Log audit transaksi dan riwayat stempel waktu (timestamp) pemesanan pada sistem",
         "C. Berkas inventaris barang milik daerah subbagian perlengkapan",
         "D. Buku tamu kunjungan kantor dinas pemuda dan olahraga"),

        # IHB 3
        (13, "IHB 3", "C2", "Konsep 'lapangan setara' dalam pemberian kompensasi pengalihan jadwal penggunaan lapangan olahraga mengacu pada...",
         "A. Lapangan yang memiliki harga sewa jauh lebih murah daripada pesanan awal",
         "B. Fasilitas yang memiliki jenis permukaan, kelengkapan penerangan, dan kapasitas fungsi sebanding dengan lapangan awal",
         "C. Lapangan yang berada di wilayah kecamatan berbeda yang jaraknya jauh",
         "D. Sarana terbuka tanpa dinding pelindung cuaca apa pun"),
        (14, "IHB 3", "C3", "Penyewa yang jadwalnya tergeser menyetujui opsi pemindahan ke slot malam hari yang memiliki tarif lebih tinggi. Berdasarkan regulasi kompensasi, perlakuan tarif yang tepat adalah...",
         "A. Penyewa diwajibkan membayar kekurangan biaya sewa tarif malam",
         "B. Pengelola membebaskan selisih biaya tambahan sebagai bentuk kompensasi atas pergeseran jadwal",
         "C. Selisih biaya dipotong dari honor petugas operasional lapangan",
         "D. Penyewa dikenakan denda administrasi perubahan jadwal"),
        (15, "IHB 3", "C3", "Jika seluruh lapangan alternatif pada hari yang sama penuh terisi, solusi kompensasi terbaik yang ditawarkan kepada penyewa yang tergeser adalah...",
         "A. Meminta penyewa membatalkan acaranya tanpa opsi jadwal pengganti",
         "B. Menawarkan penjadwalan ulang pada akhir pekan berikutnya dengan jaminan prioritas slot pilihan penyewa atau pengembalian retribusi penuh",
         "C. Menyuruh penyewa mencari lapangan swasta di luar aset pemerintah daerah",
         "D. Mengurangi durasi sewa penyewa lain yang bermain di lapangan sebelah"),
        (16, "IHB 3", "C3", "Voucher Kompensasi Retribusi yang diterbitkan akibat pergeseran jadwal resmi memiliki masa berlaku pemanfaatan selama...",
         "A. 1 x 24 jam sejak diterbitkan", "B. 3 bulan sejak tanggal penerbitan",
         "C. 5 tahun anggaran berjalan", "D. Hanya berlaku pada hari penerbitan"),
        (17, "IHB 3", "C4", "Sebuah turnamen antar-perusahaan terancam bentrok dengan final Bupati Cup. Dari 4 opsi solusi berikut, opsi yang paling memenuhi asas kepatutan dan kepuasan publik adalah...",
         "A. Membatalkan turnamen perusahaan secara sepihak melalui pesan singkat tanpa kompensasi",
         "B. Mengundang panitia turnamen perusahaan berdialog langsung, menawarkan jadwal khusus semi-final/final di stadion utama setelah Bupati Cup, dan memberikan fasilitas gratis ruang VIP",
         "C. Menunda jadwal Bupati Cup hingga turnamen perusahaan selesai dilaksanakan",
         "D. Membiarkan kedua kegiatan berjalan bersamaan dengan membagi lapangan menjadi dua bagian"),
        (18, "IHB 3", "C4", "Evaluasi efektivitas pemberian kompensasi penyesuaian jadwal dinilai berhasil apabila...",
         "A. Tidak ada pengeluaran anggaran tambahan dari kas dinas pemuda dan olahraga",
         "B. Penyewa menerima opsi solusi dengan menandatangani berita acara tanpa sengketa hukum dan retribusi daerah tetap tercatat akuntabel",
         "C. Petugas operasional tidak perlu membuat laporan pertanggungjawaban mutasi jadwal",
         "D. Seluruh kegiatan masyarakat dialihkan menjadi kegiatan internal dinas semata"),

        # IHB 4
        (19, "IHB 4", "C1", "Pejabat yang berwenang menandatangani Berita Acara Rekonsiliasi Perubahan Jadwal Penggunaan Sarana Olahraga Daerah adalah...",
         "A. Petugas kebersihan stadion dan kapten tim",
         "B. Pejabat Pengelola Aset / Kabid Sarpras Dispora bersama perwakilan resmi penyewa",
         "C. Bendahara penerimaan pembantu dan pihak keamanan lapangan",
         "D. Camat setempat dan perwakilan penonton"),
        (20, "IHB 4", "C2", "Sikap dasar yang wajib ditunjukkan petugas saat pertama kali menyampaikan kabar penyesuaian jadwal kepada pemohon adalah...",
         "A. Tegas dan menyalahkan pemohon karena memilih tanggal yang rawan kegiatan dinas",
         "B. Menyampaikan permohonan maaf secara tulus, menjelaskan urgensi kepentingan dinas secara transparan, dan langsung memaparkan alternatif solusi terbaik",
         "C. Menghindar dan menyuruh petugas keamanan untuk berbicara dengan penyewa",
         "D. Bersikap santai dan menganggap pembatalan jadwal adalah hal sepele yang lumrah"),
        (21, "IHB 4", "C3", "Penyewa merasa kecewa dan berbicara dengan nada tinggi di ruang pelayanan karena jadwalnya tergeser. Kalimat respon pembuka petugas yang paling profesional adalah...",
         "A. 'Bapak jangan marah-marah di sini, ini perintah pimpinan, kalau tidak terima silakan gugat!'",
         "B. 'Kami sangat memahami kekecewaan Bapak, kami mohon maaf atas ketidaknyamanan ini. Mari kita duduk bersama untuk memeriksa solusi terbaik yang sudah kami siapkan.'",
         "C. 'Bukan salah saya Pak, ini salah bagian penjadwalan pusat yang tidak memberitahu saya.'",
         "D. 'Kalau Bapak keberatan, uangnya kami kembalikan saja dan masalah selesai.'"),
        (22, "IHB 4", "C3", "Dokumen administrasi yang wajib dilampirkan bersama Berita Acara Perubahan Jadwal sebagai bukti pertanggungjawaban adalah...",
         "A. Salinan bukti pembayaran awal, surat disposisi pimpinan/urgensi dinas, dan rincian e-tiket jadwal pengganti",
         "B. Salinan ijazah terakhir penyewa dan kartu keluarga seluruh anggota tim",
         "C. Brosur promosi lapangan dan daftar tarif sewa tahun berikutnya",
         "D. Nota pembelian perlengkapan olahraga milik pribadi penyewa"),
        (23, "IHB 4", "C3", "Penyampaian pemberitahuan perubahan jadwal melalui kanal komunikasi digital wajib menggunakan...",
         "A. Akun media sosial pribadi petugas operasional",
         "B. Akun resmi / WhatsApp Gateway resmi DISPORA Kabupaten Bandung dengan format template pesan dinas baku",
         "C. Panggilan telepon tanpa identitas pengenal resmi",
         "D. Komentar di kolom postingan media sosial penyewa"),
        (24, "IHB 4", "C4", "Dalam kasus penolakan opsi jadwal pengganti oleh penyewa yang menuntut pengembalian uang retribusi penuh, langkah prosedural yang tepat adalah...",
         "A. Menolak pengembalian karena uang retribusi sudah masuk ke kas daerah dan tidak bisa ditarik",
         "B. Menyusun Berita Acara Pembatalan Resmi dan memproses permohonan pengembalian retribusi ke BPKAD sesuai mekanisme tata usaha keuangan daerah",
         "C. Mengganti uang penyewa menggunakan uang pribadi petugas pelayanan di loket",
         "D. Memblokir nomor kontak penyewa agar tidak melanjutkan tuntutannya"),

        # IHB 5
        (25, "IHB 5", "C2", "Setelah kesepakatan resolusi jadwal tercapai, peran sistem basis data SIPELOR adalah...",
         "A. Menghapus data penyewa lama secara permanen dari server",
         "B. Memperbarui relasi slot waktu, menerbitkan kode e-tiket baru, dan mencatat mutasi dalam log audit keamanan",
         "C. Mengirimkan tagihan denda pembatalan kepada penyewa",
         "D. Menutup akses publik untuk pemesanan lapangan lain pada bulan berjalan"),
        (26, "IHB 5", "C3", "Tindakan yang wajib dilakukan petugas loket pintu masuk (check-in) terhadap barcode e-tiket lama yang jadwalnya telah digeser adalah...",
         "A. Tetap membiarkan tiket lama berlaku agar penyewa tidak repot",
         "B. Menolak tiket lama yang telah dibatalkan (void) oleh sistem dan mengarahkan pemegang tiket untuk memindai e-tiket baru hasil mutasi",
         "C. Merobek tiket fisik penyewa di depan pintu gerbang",
         "D. Mengizinkan penyewa masuk dengan mencatat manual di buku tulis tanpa sistem"),
        (27, "IHB 5", "C3", "Ketika mengeksekusi perubahan slot jadwal pada basis data Supabase, prinsip keamanan data yang wajib dipatuhi adalah...",
         "A. Mengubah data langsung melalui akun superadmin tanpa mengisi kolom alasan mutasi",
         "B. Menggunakan prosedur transaksi database yang mencatat id petugas pelaksana, timestamp, dan referensi nomor berita acara",
         "C. Menghapus riwayat transaksi lama agar database tidak cepat penuh",
         "D. Membagikan kata sandi basis data kepada perwakilan penyewa agar dapat memverifikasi mandiri"),
        (28, "IHB 5", "C4", "Sebuah insiden bentrok jadwal melibatkan 3 pihak: Tim Liga 3 (resmi PSSI), Acara Amal Komunitas, dan Latihan Rutin OPD. Urutan analisis alokasi hak pakai yang paling sesuai dengan prinsip tata kelola aset daerah adalah...",
         "A. Acara Amal > Latihan OPD > Tim Liga 3",
         "B. Tim Liga 3 (Event Prestasi Daerah Resmi) diprioritaskan di Stadion Utama, Acara Amal dialihkan ke Lapangan Luar Setara dengan fasilitas panggung pendukung, dan Latihan OPD digeser ke hari kerja berikutnya",
         "C. Latihan OPD diprioritaskan karena beranggotakan aparatur sipil negara dan membatalkan kedua acara lainnya",
         "D. Siapa yang datang lebih awal di pagi hari berhak menggunakan lapangan utama"),
        (29, "IHB 5", "C4", "Berdasarkan laporan audit triwulanan, tercatat 5 kali insiden bentrok jadwal di Lapangan Futsal. Rekomendasi perbaikan sistem yang paling mendasar adalah...",
         "A. Menghapus fasilitas lapangan futsal dari daftar aset sewa dinas",
         "B. Mengaktifkan fitur validasi otomatis (auto-conflict detection) pada sistem SIPELOR yang langsung mengunci slot saat permohonan offline diinput ke sistem",
         "C. Menaikkan tarif sewa futsal 2 kali lipat agar peminatnya berkurang",
         "D. Menyerahkan pengelolaan jadwal sepenuhnya kepada pihak ketiga swasta"),
        (30, "IHB 5", "C4", "Evaluasi menyeluruh terhadap penyelenggaraan SOP penanganan bentrok jadwal bertujuan akhir untuk...",
         "A. Mencari kesalahan petugas operasional untuk diberikan sanksi administratif",
         "B. Menjamin peningkatan kualitas pelayanan publik, kepastian hukum bagi masyarakat, serta pengamanan target retribusi PAD yang akuntabel dan transparan",
         "C. Membatasi keterlibatan masyarakat dalam pemanfaatan fasilitas sarana olahraga milik pemerintah daerah",
         "D. Menghilangkan kebutuhan pelaporan keuangan berkala kepada bupati dan inspektorat daerah")
    ]

    for s in soal_list:
        no, ihb, lvl, teks, a, b, c, d = s
        p_q = doc.add_paragraph()
        p_q.paragraph_format.space_before = Pt(8)
        p_q.paragraph_format.space_after = Pt(2)
        p_q.paragraph_format.keep_with_next = True
        r_head = p_q.add_run(f"Soal No. {no} [{ihb} | Level: {lvl}]\n")
        r_head.bold = True
        r_head.font.size = Pt(10)
        r_head.font.color.rgb = RGBColor(30, 58, 138)
        
        r_teks = p_q.add_run(teks)
        r_teks.font.size = Pt(10)
        r_teks.font.color.rgb = RGBColor(15, 23, 42)

        for opt in [a, b, c, d]:
            p_opt = doc.add_paragraph()
            p_opt.paragraph_format.left_indent = Inches(0.25)
            p_opt.paragraph_format.space_before = Pt(0)
            p_opt.paragraph_format.space_after = Pt(1)
            p_opt.paragraph_format.line_spacing = 1.15
            p_opt.add_run(opt).font.size = Pt(9.5)

    add_h2("5.4 Kunci Jawaban Resmi dan Pembahasan Komprehensif Berbasis Regulasi")
    
    kunci_jawaban = [
        (1, "B", "Kegiatan kenegaraan dan protokoler resmi pimpinan daerah menempati hierarki tertinggi pemanfaatan aset BMD sesuai Perda No. 1/2024 dan SOP-04."),
        (2, "C", "SOP Penyesuaian Jadwal Penggunaan Lapangan Olahraga merupakan pedoman operasional tertulis yang sah dan mengikat bagi aparatur pengelola."),
        (3, "B", "Sesuai ketentuan SOP-04 ayat 3, pemberitahuan pergeseran jadwal wajib disampaikan kepada pemohon selambat-lambatnya 3 hari kerja (H-3) sebelum hari kegiatan."),
        (4, "B", "Klausul force majeure memberikan perlindungan hukum bagi pengelola sekaligus menjamin hak penggantian jadwal atau pengembalian retribusi bagi penyewa."),
        (5, "B", "Asas keadilan retribusi daerah mewajibkan pengelola menyediakan alternatif setara atau pengembalian 100% tanpa potongan biaya administrasi."),
        (6, "B", "Langkah pertama adalah memverifikasi surat resmi pimpinan kemudian segera menghubungi penyewa secara kekeluargaan untuk menawarkan opsi solusi."),
        (7, "B", "Blok merah atau tanda peringatan oranye adalah penanda visual baku pada dashboard kalender SIPELOR yang menandakan tumpang tindih pesanan."),
        (8, "B", "Keterlambatan input pemesanan manual ke dalam sistem (offline) saat sistem online tetap terbuka merupakan penyebab utama bentrok jadwal."),
        (9, "B", "Verifikasi kalender pemeliharaan berkala mencegah lapangan yang sedang direnovasi/rusak dipesan oleh masyarakat umum."),
        (10, "B", "Sistem memprioritaskan pemohon yang telah melunasi retribusi sah daerah; pemohon yang belum membayar otomatis terbatalkan saat batas waktu berakhir."),
        (11, "A", "Operator wajib menganalisis opsi ketersediaan lapangan alternatif setara terlebih dahulu sebelum menawarkan solusi kepada pemohon."),
        (12, "B", "Log audit transaksi dan riwayat stempel waktu (timestamp) adalah bukti otentik sistem yang merekam kronologi detik permohonan masuk."),
        (13, "B", "Lapangan setara didefinisikan sebagai sarana yang memiliki jenis permukaan, fasilitas lampu, dan kapasitas fungsi sebanding dengan pesanan awal."),
        (14, "B", "Pengelola membebaskan selisih kenaikan tarif malam sebagai bentuk kompensasi atas ketidaknyamanan yang dialami penyewa akibat pergeseran sepihak."),
        (15, "B", "Jika tidak ada alternatif pada hari yang sama, penyewa berhak memilih tanggal pengganti prioritas atau memperoleh pengembalian retribusi 100%."),
        (16, "B", "Voucher kompensasi retribusi memiliki masa kedaluwarsa 3 bulan sejak tanggal penerbitan dan dapat digunakan untuk seluruh lapangan sekelas."),
        (17, "B", "Komunikasi persuasif dengan menawarkan jadwal istimewa pasca-Bupati Cup dan fasilitas tambahan mencerminkan pelayanan prima berorientasi solusi."),
        (18, "B", "Indikator keberhasilan adalah tercapainya kesepakatan damai bermaterai, penyewa merasa dihargai, dan setoran retribusi daerah tetap tertib akuntabel."),
        (19, "B", "Pejabat yang berwenang mengesahkan mutasi jadwal adalah Pejabat Pengelola Aset / Kabid Sarpras bersama penanggung jawab resmi pihak penyewa."),
        (20, "B", "Sikap empatik, permohonan maaf yang tulus, dan kesiapan solusi konkret merupakan fondasi dasar pelayanan publik prima aparatur."),
        (21, "B", "Teknik de-eskalasi emosi diawali dengan pengakuan terhadap perasaan pemohon dan ajakan tenang untuk menelaah alternatif penyelesaian bersama."),
        (22, "A", "Kelengkapan berkas berita acara meliputi salinan kuitansi setoran, surat resmi perintah dinas pimpinan, dan rincian jadwal pengganti yang disetujui."),
        (23, "B", "Pemberitahuan wajib menggunakan kanal komunikasi terverifikasi resmi kedinasan guna menjamin kepastian hukum dan keabsahan informasi."),
        (24, "B", "Penolakan jadwal pengganti berkonsekuensi pada kewajiban pengelola memproses pengembalian dana melalui mekanisme kas daerah BPKAD secara resmi."),
        (25, "B", "Sistem berkewajiban memperbarui status kalender real-time, menerbitkan QR e-tiket pengganti, dan mengunci riwayat mutasi dalam audit trail."),
        (26, "B", "E-tiket lama yang sudah dimutasi otomatis berstatus 'Void' pada basis data sehingga scanner gerbang wajib menolak dan mengarahkan ke tiket baru."),
        (27, "B", "Prinsip keamanan transaksi basis data mewajibkan pencatatan id operator, timestamp, dan nomor dokumen pendukung pada tabel audit_logs."),
        (28, "B", "Hierarki alokasi yang tepat: Event prestasi resmi daerah di stadion utama, event sosial di lapangan pendukung, dan agenda internal dinas dijadwal ulang."),
        (29, "B", "Solusi pencegahan berulang adalah otomatisasi validasi konflik (auto-locking) pada sistem perangkat lunak untuk menutup celah kelalaian manusia."),
        (30, "B", "Tujuan akhir evaluasi adalah peningkatan mutu layanan publik, kepastian hukum bagi warga, dan transparansi pengamanan target PAD retribusi.")
    ]

    tbl_kunci = doc.add_table(rows=31, cols=4)
    tbl_kunci.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_kunci.rows[0])
    tbl_kunci.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_kunci.rows[0].cells[1].paragraphs[0].text = "Kunci"
    tbl_kunci.rows[0].cells[2].paragraphs[0].text = "Indikator"
    tbl_kunci.rows[0].cells[3].paragraphs[0].text = "Dasar Regulasi & Pembahasan"

    for idx, (no, k, pmb) in enumerate(kunci_jawaban):
        row = tbl_kunci.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = str(no)
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = k
        row.cells[1].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].runs[0].bold = True
        ihb_lbl = f"IHB {((no - 1) // 6) + 1}"
        row.cells[2].paragraphs[0].text = ihb_lbl
        row.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[3].paragraphs[0].text = pmb

    add_h2("5.5 Pedoman Penskoran dan Standar Kelulusan (Passing Grade)")
    add_bullet("Setiap jawaban benar bernilai 1 (satu). Jawaban salah atau kosong bernilai 0 (nol).", "• Bobot Penilaian: ")
    add_bullet("Nilai Akhir = (Jumlah Jawaban Benar / 30) x 100.", "• Rumus Perhitungan Nilai: ")
    add_bullet("Nilai minimal 75,00 (minimal 23 butir soal benar).", "• Ambang Batas Kelulusan (Passing Grade): ")
    add_bullet("Peserta yang memperoleh nilai di bawah 75,00 wajib mengikuti sesi bimbingan klinik dan ujian remedial pada butir soal yang belum dikuasai.", "• Tindak Lanjut Remedial: ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB VI: ARSITEKTUR TEKNOLOGI & KODE SUMBER
    # ══════════════════════════════════════════════════════════
    add_h1("BAB VI: ARSITEKTUR TEKNOLOGI & PANDUAN KODE SUMBER SISTEM SIPELOR BEDAS")
    
    add_h2("6.1 Arsitektur Sistem Tiga-Lapis (Three-Tier Enterprise Cloud)")
    add_p("Platform SIPELOR BEDAS dibangun dengan arsitektur enterprise modern yang menjamin skalabilitas, integritas data, dan ketersediaan tinggi:")
    add_bullet("Aplikasi Mobile Android/iOS (Flutter) untuk penyewa umum dan wasit, serta Web Portal / Desktop Admin (Electron) untuk operator dinas.", "1. Presentation Tier (Frontend): ")
    add_bullet("RESTful API Supabase, Node.js Microservices, Engine Pengesahan QR Code, dan Background Workers sinkronisasi pembayaran.", "2. Application / Logic Tier: ")
    add_bullet("PostgreSQL Database berkinerja tinggi, Supabase Auth dengan GoTrue, Row Level Security (RLS) terisolasi per role, dan Object Storage terenkripsi.", "3. Data Tier (Cloud Database): ")

    add_h2("6.2 Aplikasi Mobile SIPELOR (Flutter, Clean Architecture & Offline Cache)")
    add_bullet("Struktur Folder: Mengikuti prinsip Clean Architecture (data layer, domain layer, presentation layer) yang memisahkan logika bisnis dari UI.", "• ")
    add_bullet("State Management: Menggunakan Provider / Riverpod untuk reaktivitas antarmuka yang cepat dan hemat memori.", "• ")
    add_bullet("Offline-First Caching: Memanfaatkan SharedPreferences terenkripsi dan SQLite lokal sehingga e-tiket tetap dapat ditampilkan meski tanpa koneksi internet di gerbang stadion.", "• ")

    add_h2("6.3 Basis Data Cloud Supabase (PostgreSQL, RLS Policies & Triggers)")
    add_p("Seluruh data tersimpan secara aman pada engine PostgreSQL dengan pengamanan Row Level Security (RLS) aktif:")
    add_bullet("Tabel bookings: Menyimpan data reservasi lapangan, kode booking unik, status pembayaran, dan relasi waktu sewa.", "• ")
    add_bullet("Tabel fields & time_slots: Mengatur ketersediaan lapangan, tarif sewa per jam, dan batas kuota maksimal.", "• ")
    add_bullet("Tabel profiles & auth.users: Mengelola identitas pengguna, hak akses berbasis role (admin, operator, wasit, opd, operator_satudata), dan enkripsi sandi bcrypt (pgcrypto).", "• ")
    add_bullet("Trigger handle_new_user & RPC Functions: Otomatisasi pembuatan profil saat pengguna mendaftar dan validasi bentrok jadwal di tingkat database server.", "• ")

    add_h2("6.4 Panel Administrasi Desktop & Web (Role-Based Access Control & GIS Leaflet)")
    add_p("Panel Admin dibangun menggunakan teknologi Electron untuk aplikasi desktop native Windows dan versi web responsive:")
    add_bullet("Menu Manajemen Jadwal & Booking: Dilengkapi visualisasi kalender interaktif dan tombol penanganan konflik otomatis.", "• ")
    add_bullet("Peta Sebaran GIS 31 Kecamatan (Leaflet OpenStreetMap): Memetakan 270 sarpras desa, 31 kecamatan OKP, Pemuda Pelopor, dan wirausaha muda BEDAS Preneur dengan kode pin warna dinamis.", "• ")
    add_bullet("Ekosistem Satu Data: Modul terpadu inventarisasi sarana desa, rekam jejak medali atlet KONI, dan database kepemudaan yang dilengkapi fitur impor CSV massal dan cetak laporan resmi ber-KOP dinas.", "• ")
    add_bullet("Restriksi Hak Akses (RBAC): Akun khusus seperti 'operator_satudata' secara ketat dibatasi hanya dapat membuka modul Ekosistem Satu Data tanpa akses ke data finansial sewa komersial.", "• ")

    add_h2("6.5 Tata Kelola Keamanan Siber (Anti-Tampering, RASP & Audit Logging)")
    add_bullet("Runtime Application Self-Protection (RASP): Mendeteksi perangkat root/jailbreak, aplikasi tiruan, atau injeksi debugger pada perangkat mobile.", "• ")
    add_bullet("SSL/TLS Pinning: Mengunci sertifikat digital koneksi HTTPS antara aplikasi mobile dan server Supabase guna mencegah serangan Man-in-the-Middle (MitM).", "• ")
    add_bullet("Audit Trail Terproteksi: Setiap mutasi data, pembatalan pesanan, dan penyesuaian tarif dicatat secara permanen pada tabel audit_logs lengkap dengan alamat IP dan identitas pengguna.", "• ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB VII: PENUTUP DAN RENCANA TINDAK LANJUT
    # ══════════════════════════════════════════════════════════
    add_h1("BAB VII: PENUTUP DAN RENCANA TINDAK LANJUT")
    
    add_h2("7.1 Kesimpulan")
    add_p("Penyusunan Modul Pelatihan Teknis dan Panduan Sistem SIPELOR BEDAS ini membuktikan bahwa transformasi digital pelayanan publik keolahragaan dan kepemudaan di Kabupaten Bandung bertumpu pada keselarasan antara keandalan perangkat lunak dan kompetensi aparatur pengelolanya.")
    add_p("Melalui metodologi DIF (DOE-HDBK-1078-94), identifikasi tugas mitigasi bentrok jadwal (T02) telah terbukti secara ilmiah sebagai titik kritis layanan yang berhasil ditranslasikan menjadi desain instruksional terukur, materi pembelajaran komprehensif, instrumen evaluasi objektif 30 butir soal, serta arsitektur kode sumber yang aman.")

    add_h2("7.2 Rencana Aksi Pasca Diklat")
    add_bullet("Penyelenggaraan pelatihan berkala bagi operator loket dan staf pengelola venues se-Kabupaten Bandung minimal 2 kali dalam setahun.", "1. Diklat Berkelanjutan: ")
    add_bullet("Integrasi modul pemantauan real-time ke dalam Command Center Kabupaten Bandung untuk pengawasan pimpinan.", "2. Integrasi Satu Data: ")
    add_bullet("Pemeliharaan rutin sertifikat keamanan, backup basis data mingguan, dan audit berkala kepatuhan SOP pelayanan.", "3. Pemeliharaan Sistem: ")

    add_h2("7.3 Lembar Pengesahan Pelatihan")
    p_sah = doc.add_paragraph()
    p_sah.paragraph_format.space_before = Pt(16)
    p_sah.paragraph_format.space_after = Pt(2)
    p_sah.add_run("LEMBAR PENGESAHAN DOKUMEN MODUL PELATIHAN KEDINASAN\n").bold = True
    p_sah.add_run("Nomor Dokumen: 800.1.2/MODUL-SIPELOR/DISPORA/2026\n\n").italic = True

    tbl_sah = doc.add_table(rows=2, cols=3)
    tbl_sah.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_sah.rows[0])
    tbl_sah.rows[0].cells[0].paragraphs[0].text = "Disusun Oleh:"
    tbl_sah.rows[0].cells[1].paragraphs[0].text = "Diverifikasi Oleh:"
    tbl_sah.rows[0].cells[2].paragraphs[0].text = "Disetujui & Disahkan Oleh:"

    r_s = tbl_sah.rows[1]
    style_data_row(r_s, is_even=False)
    r_s.cells[0].paragraphs[0].text = "Tim Pengembang Teknis SIPELOR\n\n\n\nRAMA AGIMULIA, S.Kom.\nPranata Komputer / Operator"
    r_s.cells[1].paragraphs[0].text = "Kepala Bidang Sarana & Prasarana\n\n\n\n(___________________________)\nNIP."
    r_s.cells[2].paragraphs[0].text = "Kepala Dinas Pemuda dan Olahraga\n\n\n\nH. ERWIN RINALDI, S.Sos., M.Si.\nPembina Utama Muda, IV/c\nNIP. 19700512 199603 1 004"

    add_h1("DAFTAR PUSTAKA")
    pustaka = [
        "Departemen Energi Amerika Serikat (DOE). (1994). DOE-HDBK-1078-94: A Systematic Approach to Training - Training Program Handbook. Washington, D.C.: U.S. Department of Energy.",
        "Dinas Pemuda dan Olahraga Kabupaten Bandung. (2026). Standar Operasional Prosedur Penyesuaian Jadwal Penggunaan Sarana Olahraga Daerah (SOP-04/DISPORA/2026). Soreang: Pemkab Bandung.",
        "Lembaga Administrasi Negara Republik Indonesia (LAN RI). (2021). Pedoman Penyusunan Kurikulum dan Modul Pelatihan Teknis Aparatur Sipil Negara. Jakarta: LAN RI.",
        "Pemerintah Kabupaten Bandung. (2024). Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah. Soreang: Lembaran Daerah Kabupaten Bandung.",
        "Pemerintah Republik Indonesia. (2022). Undang-Undang Republik Indonesia Nomor 11 Tahun 2022 tentang Keolahragaan. Jakarta: Lembaran Negara RI.",
        "Pemerintah Republik Indonesia. (2009). Undang-Undang Republik Indonesia Nomor 40 Tahun 2009 tentang Kepemudaan. Jakarta: Lembaran Negara RI.",
        "Pemerintah Republik Indonesia. (2018). Peraturan Presiden Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik. Jakarta: Lembaran Negara RI.",
        "Supabase Inc. (2025). Supabase Documentation: Row Level Security, Auth Architecture, and PostgreSQL Policies. Online: https://supabase.com/docs.",
        "Google Flutter Team. (2025). Flutter Architectural Overview & State Management Best Practices. Online: https://flutter.dev/docs."
    ]
    for p_item in pustaka:
        add_bullet(p_item)

    # Simpan file DOCX
    out_path = os.path.abspath("docs/MODUL_PELATIHAN_DAN_ARSITEKTUR_SIPELOR_BEDAS_LENGKAP.docx")
    doc.save(out_path)
    print(f"✅ Dokumen Master DOCX berhasil dibuat di: {out_path}")

if __name__ == '__main__':
    create_master_module()
