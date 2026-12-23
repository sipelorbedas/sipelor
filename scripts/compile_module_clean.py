# -*- coding: utf-8 -*-
"""
Generator Master Dokumen Modul SIPELOR BEDAS (Edisi Bersih - Tanpa Soal Kuis)
Dinas Pemuda dan Olahraga Kabupaten Bandung
"""

import os
import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls

def create_clean_module():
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
        bg_color = "F8FAFC" if is_even else "FFFFFF"
        for cell in row.cells:
            set_cell_background(cell, bg_color)
            set_cell_margins(cell, top=100, bottom=100, left=130, right=130)
            for p in cell.paragraphs:
                for run in p.runs:
                    run.font.size = Pt(9.0)
                    run.font.color.rgb = RGBColor(30, 41, 59)

    def add_h1(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(20)
        p.paragraph_format.space_after = Pt(8)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(14)
        run.font.color.rgb = RGBColor(30, 58, 138)
        p.style = 'Heading 1'
        return p

    def add_h2(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(14)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(11.5)
        run.font.color.rgb = RGBColor(15, 23, 42)
        p.style = 'Heading 2'
        return p

    def add_h3(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(10)
        p.paragraph_format.space_after = Pt(2)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(10)
        run.font.color.rgb = RGBColor(51, 65, 85)
        p.style = 'Heading 3'
        return p

    def add_p(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(5)
        p.paragraph_format.line_spacing = 1.15
        run = p.add_run(text)
        run.font.size = Pt(10)
        run.font.color.rgb = RGBColor(30, 41, 59)
        return p

    def add_bullet(text, prefix=""):
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_before = Pt(1)
        p.paragraph_format.space_after = Pt(3)
        p.paragraph_format.line_spacing = 1.15
        if prefix:
            r_pre = p.add_run(prefix)
            r_pre.bold = True
            r_pre.font.size = Pt(10)
            r_pre.font.color.rgb = RGBColor(30, 58, 138)
        r_txt = p.add_run(text)
        r_txt.font.size = Pt(10)
        r_txt.font.color.rgb = RGBColor(30, 41, 59)
        return p

    # ══════════════════════════════════════════════════════════
    #  COVER PAGE
    # ══════════════════════════════════════════════════════════
    p_cov_space = doc.add_paragraph()
    p_cov_space.paragraph_format.space_before = Pt(36)

    p_inst = doc.add_paragraph()
    p_inst.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_inst = p_inst.add_run("PEMERINTAH KABUPATEN BANDUNG\nDINAS PEMUDA DAN OLAHRAGA")
    r_inst.bold = True
    r_inst.font.size = Pt(12)
    r_inst.font.color.rgb = RGBColor(100, 116, 139)

    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_title.paragraph_format.space_before = Pt(18)
    p_title.paragraph_format.space_after = Pt(12)
    r_title = p_title.add_run("MODUL PELATIHAN TEKNIS DAN ARSITEKTUR SISTEM\nSIPELOR BEDAS")
    r_title.bold = True
    r_title.font.size = Pt(20)
    r_title.font.color.rgb = RGBColor(30, 58, 138)

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(28)
    r_sub = p_sub.add_run(
        "Sistem Informasi Pelayanan Olahraga dan Kepemudaan Kabupaten Bandung\n"
        "Panduan Analisis Kebutuhan Diklat (DIF & Pohon Keputusan DOE-HDBK-1078-94),\n"
        "Analisis Tugas Terpilih (Form 5), Desain Instruksional, dan Arsitektur Teknologi"
    )
    r_sub.font.size = Pt(11)
    r_sub.font.color.rgb = RGBColor(71, 85, 105)

    # Box Pengesahan Cover
    tbl_cov = doc.add_table(rows=1, cols=1)
    tbl_cov.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell_cov = tbl_cov.rows[0].cells[0]
    set_cell_background(cell_cov, "F1F5F9")
    set_cell_margins(cell_cov, top=200, bottom=200, left=250, right=250)
    p_cbox = cell_cov.paragraphs[0]
    p_cbox.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_cb = p_cbox.add_run(
        "DISUSUN OLEH:\n"
        "RAMA AGIMULIA, S.Kom.\n"
        "Operator Layanan Operasional / Pranata Komputer\n"
        "Dinas Pemuda dan Olahraga Kabupaten Bandung\n\n"
        "NOMOR DOKUMEN: 800.1.2/MODUL-SIPELOR/DISPORA/2026\n"
        "TAHUN ANGGARAN 2026"
    )
    r_cb.font.size = Pt(9.5)
    r_cb.font.color.rgb = RGBColor(30, 41, 59)

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  KATA PENGANTAR
    # ══════════════════════════════════════════════════════════
    add_h1("KATA PENGANTAR")
    add_p(
        "Puji dan syukur kami panjatkan ke hadirat Allah SWT atas rahmat dan karunia-Nya sehingga "
        "Modul Pelatihan Teknis dan Arsitektur Sistem SIPELOR BEDAS (Sistem Informasi Pelayanan Olahraga "
        "dan Kepemudaan) Dinas Pemuda dan Olahraga Kabupaten Bandung ini dapat diselesaikan dengan baik."
    )
    add_p(
        "Modul komprehensif ini disusun sebagai rujukan utama dalam pengembangan kompetensi aparatur "
        "pengelola layanan keolahragaan dan sarana kepemudaan daerah. Melalui penerapan metodologi ilmiah "
        "analisis kebutuhan diklat Difficulty, Importance, and Frequency (DIF) yang merujuk pada standar "
        "Department of Energy Handbook (DOE-HDBK-1078-94), modul ini berfokus secara mendalam pada tugas "
        "paling kritis aparatur, yaitu Mitigasi dan Resolusi Bentrok Penjadwalan Fasilitas (Tugas T02)."
    )
    add_p(
        "Selain memuat analisis tugas, lembar kerja desain instruksional, dan skenario pembelajaran, "
        "modul ini juga dilengkapi dengan arsitektur teknologi perangkat lunak (Flutter, Supabase PostgreSQL, "
        "dan Panel Admin Desktop Leaflet GIS) guna memastikan interoperabilitas antara kapasitas aparatur "
        "dan keandalan infrastruktur teknologi informasi pemerintah daerah."
    )
    add_p(
        "Semoga modul ini memberikan kontribusi nyata dalam mewujudkan tata kelola pelayanan publik yang "
        "akuntabel, transparan, dan profesional demi tercapainya visi Kabupaten Bandung yang BEDAS "
        "(Bangkit, Edukatif, Dinamis, Agamis, dan Sejahtera)."
    )

    p_ttd = doc.add_paragraph()
    p_ttd.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p_ttd.paragraph_format.space_before = Pt(20)
    p_ttd.add_run("Soreang, November 2026\n\n\n\n").font.size = Pt(10)
    r_pny = p_ttd.add_run("Tim Penyusun & Pengembang Teknis\nDISPORA Kabupaten Bandung")
    r_pny.bold = True
    r_pny.font.size = Pt(10)

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  DAFTAR ISI
    # ══════════════════════════════════════════════════════════
    add_h1("DAFTAR ISI")
    daftar_isi = [
        ("KATA PENGANTAR", "ii"),
        ("DAFTAR ISI", "iii"),
        ("PETUNJUK PENGGUNAAN MODUL", "iv"),
        ("BAB I: PENDAHULUAN", "1"),
        ("  1.1 Latar Belakang Transformasi Layanan Keolahragaan & Kepemudaan", "1"),
        ("  1.2 Landasan Hukum dan Regulasi", "2"),
        ("  1.3 Maksud dan Tujuan Penyusunan Modul", "3"),
        ("  1.4 Ruang Lingkup dan Sasaran Peserta Pelatihan", "4"),
        ("BAB II: ANALISIS KEBUTUHAN DIKLAT (DIF & POHON KEPUTUSAN DOE-HDBK-1078-94)", "5"),
        ("  2.1 Konsep Dasar Analisis DIF", "5"),
        ("  2.2 Kriteria Skala Penilaian Difficulty, Importance, dan Frequency", "6"),
        ("  2.3 Matriks Penilaian 7 Tugas Jabatan Operator Layanan Operasional", "7"),
        ("  2.4 Logika Pohon Keputusan DOE-HDBK-1078-94", "9"),
        ("  2.5 Rekomendasi Bentuk Pembelajaran Hasil Analisis", "11"),
        ("BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02 - MITIGASI & RESOLUSI BENTROK JADWAL)", "13"),
        ("  3.1 Profil dan Justifikasi Pemilihan Tugas Kritis T02", "13"),
        ("  3.2 Analisis Tahapan Kinerja (Performance Steps & Sub-Tasks)", "14"),
        ("  3.3 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA Matrix)", "16"),
        ("  3.4 Sarana, Alat, Bahan, dan Regulasi Acuan Operasional", "18"),
        ("  3.5 Standar Kinerja dan Indikator Keberhasilan Tugas", "19"),
        ("BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA (LK 1 - LK 4)", "21"),
        ("  4.1 Lembar Kerja 1: Analisis Instruksional dan Pemetaan Hirarki", "21"),
        ("  4.2 Lembar Kerja 2: Perumusan TIU dan TIK/IHB Berbasis Kaidah ABCD", "23"),
        ("  4.3 Lembar Kerja 3: Pemetaan Materi Pokok (MP 1–5) dan Submateri Pokok (SMP)", "25"),
        ("  4.4 Lembar Kerja 4: Rencana Skenario Pembelajaran & Alokasi Waktu", "27"),
        ("  4.5 Rubrik Penilaian Observasi Unjuk Kerja (Performance Assessment Checklist)", "29"),
        ("BAB V: ARSITEKTUR TEKNOLOGI & PANDUAN KODE SUMBER SIPELOR BEDAS", "31"),
        ("  5.1 Arsitektur Sistem Tiga-Lapis (Three-Tier Enterprise Cloud)", "31"),
        ("  5.2 Aplikasi Mobile SIPELOR (Flutter, Clean Architecture & Offline Cache)", "33"),
        ("  5.3 Basis Data Cloud Supabase (PostgreSQL, RLS Policies & Atomic RPC)", "35"),
        ("  5.4 Panel Administrasi Desktop & Web (Role-Based Access Control & GIS Leaflet)", "38"),
        ("  5.5 Tata Kelola Keamanan Siber (Anti-Tampering, RASP & Audit Logging)", "41"),
        ("BAB VI: PENUTUP, RENCANA TINDAK LANJUT & LEMBAR PENGESAHAN RESMI", "44"),
        ("  6.1 Kesimpulan", "44"),
        ("  6.2 Rencana Aksi Pasca Diklat", "45"),
        ("  6.3 Lembar Pengesahan Pelatihan Resmi", "46"),
        ("DAFTAR PUSTAKA", "47")
    ]
    for judul, hal in daftar_isi:
        p_di = doc.add_paragraph()
        p_di.paragraph_format.space_before = Pt(1)
        p_di.paragraph_format.space_after = Pt(1)
        p_di.paragraph_format.line_spacing = 1.15
        p_di.add_run(judul).font.size = Pt(9.5)
        p_di.add_run(f" {'·' * max(5, 75 - len(judul))} ").font.size = Pt(8)
        p_di.add_run(hal).bold = True

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  PETUNJUK PENGGUNAAN MODUL
    # ══════════════════════════════════════════════════════════
    add_h1("PETUNJUK PENGGUNAAN MODUL")
    add_p(
        "Untuk mencapai penguasaan kompetensi operasional dan pemahaman arsitektur secara optimal, "
        "peserta pelatihan disarankan mengikuti langkah-langkah belajar sebagai berikut:"
    )
    add_bullet("Pelajari BAB I untuk memahami urgensi transformasi digital dan landasan regulasi retribusi sarana keolahragaan daerah.", "1. Pemahaman Konteks: ")
    add_bullet("Pelajari BAB II untuk mengetahui justifikasi ilmiah mengapa tugas resolusi bentrok jadwal dipilih sebagai prioritas pelatihan.", "2. Telaah Metodologi: ")
    add_bullet("Dalami BAB III untuk menguasai tahapan kerja operasional, batas kritis waktu resolusi, dan standar etika pelayanan aparatur.", "3. Penguasaan Tugas Form 5: ")
    add_bullet("Kerjakan Lembar Kerja Peserta (LK 1–4) pada BAB IV secara bertahap dalam simulasi kelompok dan latihan role-play.", "4. Praktik Instruksional: ")
    add_bullet("Gunakan Rubrik Observasi Kinerja pada akhir BAB IV untuk mengevaluasi kesiapan operasional di lapangan.", "5. Evaluasi Kinerja: ")
    add_bullet("Rujuk BAB V untuk memahami implementasi perangkat lunak Flutter, konfigurasi Row Level Security Supabase, dan pemetaan Leaflet GIS.", "6. Penerapan Teknologi: ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB I: PENDAHULUAN
    # ══════════════════════════════════════════════════════════
    add_h1("BAB I: PENDAHULUAN")
    
    add_h2("1.1 Latar Belakang Transformasi Layanan Keolahragaan & Kepemudaan")
    add_p(
        "Dinas Pemuda dan Olahraga (DISPORA) Kabupaten Bandung mengemban amanah strategis dalam mengelola "
        "berbagai gelanggang dan sarana keolahragaan berstandar nasional dan internasional, termasuk Stadion "
        "Si Jalak Harupat (SJH), Gedung Olahraga (GOR) Indoor Soreang, Lapangan Tenis, Lapangan Panahan, "
        "serta sarana prasarana olahraga di tingkat kecamatan dan desa se-Kabupaten Bandung."
    )
    add_p(
        "Tingginya antusiasme masyarakat, klub olahraga profesional, komunitas kepemudaan, serta agenda "
        "kedinasan Pemerintah Daerah sering kali menimbulkan gesekan penjadwalan pemakaian sarana. "
        "Pengelolaan secara manual atau semi-digital konvensional telah terbukti rentan menimbulkan "
        "tumpang tindih jadwal (double booking), keterlambatan verifikasi retribusi daerah, dan minimnya "
        "transparansi penerimaan Pendapatan Asli Daerah (PAD). Menjawab tantangan tersebut, DISPORA "
        "Kabupaten Bandung meluncurkan platform terintegrasi SIPELOR BEDAS (Sistem Informasi Pelayanan "
        "Olahraga dan Kepemudaan) yang mengintegrasikan aplikasi mobile publik, panel administrasi verifikasi, "
        "dan pemetaan spasial (GIS) Satu Data Kepemudaan."
    )

    add_h2("1.2 Landasan Hukum dan Regulasi")
    add_bullet("Undang-Undang Republik Indonesia Nomor 11 Tahun 2022 tentang Keolahragaan.", "a. ")
    add_bullet("Undang-Undang Republik Indonesia Nomor 40 Tahun 2009 tentang Kepemudaan.", "b. ")
    add_bullet("Peraturan Presiden Republik Indonesia Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik (SPBE).", "c. ")
    add_bullet("Peraturan Menteri Pemuda dan Olahraga Republik Indonesia tentang Standar Sarana dan Prasarana Olahraga.", "d. ")
    add_bullet("Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah (khususnya pemanfaatan sarana dan prasarana keolahragaan milik pemerintah daerah).", "e. ")
    add_bullet("Standar Operasional Prosedur DISPORA Kabupaten Bandung Nomor SOP-04/DISPORA/2026 tentang Penyesuaian dan Resolusi Jadwal Penggunaan Fasilitas Olahraga Daerah.", "f. ")

    add_h2("1.3 Maksud dan Tujuan Penyusunan Modul")
    add_p("Penyusunan modul ini dimaksudkan untuk memberikan pedoman terstruktur dan terstandar bagi penyelenggaraan diklat aparatur DISPORA Kabupaten Bandung. Adapun tujuannya adalah:")
    add_bullet("Membekali operator layanan operasional dengan pemahaman hukum dan SOP penanganan bentrok jadwal pemakaian lapangan.", "1. ")
    add_bullet("Meningkatkan keterampilan teknis navigasi dan manipulasi data pada sistem SIPELOR BEDAS (Supabase Backend & Admin Panel).", "2. ")
    add_bullet("Membangun sikap kerja aparatur yang solutif, transparan, beretika, dan bebas dari praktik gratifikasi dalam alokasi sarana publik.", "3. ")
    add_bullet("Menyediakan dokumentasi arsitektur sistem dan kode sumber bagi tim teknis IT DISPORA demi kesinambungan pemeliharaan aplikasi.", "4. ")

    add_h2("1.4 Ruang Lingkup dan Sasaran Peserta Pelatihan")
    add_p(
        "Modul ini mencakup analisis kebutuhan diklat berbasis metode DIF, analisis tugas terpilih Form 5 (T02), "
        "desain kurikulum instruksional (LK 1 s/d LK 4), instrumen observasi unjuk kerja, serta kajian arsitektur "
        "kode sumber perangkat lunak (Flutter, PostgreSQL Supabase, Electron Desktop, dan Leaflet GIS). "
        "Sasaran peserta adalah Pranata Komputer, Pengelola Sarana dan Prasarana, Petugas Loket/Verifikator, "
        "serta Staf Bidang Kepemudaan di lingkungan DISPORA Kabupaten Bandung."
    )

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB II: ANALISIS KEBUTUHAN DIKLAT (DIF & DOE-HDBK)
    # ══════════════════════════════════════════════════════════
    add_h1("BAB II: ANALISIS KEBUTUHAN DIKLAT (DIF & POHON KEPUTUSAN DOE-HDBK-1078-94)")
    
    add_h2("2.1 Konsep Dasar Analisis DIF")
    add_p(
        "Analisis DIF merupakan pendekatan kuantitatif terstandar internasional yang diperkenalkan oleh "
        "Departemen Energi Amerika Serikat (DOE-HDBK-1078-94: A Systematic Approach to Training) untuk "
        "menyaring dan menentukan tugas-tugas jabatan yang paling layak dan mendesak untuk diintervensi "
        "melalui program pelatihan terstruktur (Training Intervention). Analisis ini mengevaluasi setiap tugas "
        "berdasarkan tiga dimensi kritis:"
    )
    add_bullet("Tingkat kerumitan kognitif, psikomotorik, atau afektif dalam menyelesaikan tugas.", "1. Difficulty (Tingkat Kesulitan): ")
    add_bullet("Besarnya dampak atau konsekuensi fatalitas terhadap pelayanan, hukum, dan keuangan daerah jika tugas gagal dilaksanakan secara benar.", "2. Importance (Tingkat Kepentingan/Dampak): ")
    add_bullet("Tingkat keseringan tugas tersebut dihadapi atau dilaksanakan oleh aparatur dalam kurun waktu operasional kerja harian/mingguan.", "3. Frequency (Frekuensi Keterjadian): ")

    add_h2("2.2 Kriteria Skala Penilaian Standar")
    add_p("Setiap parameter dinilai menggunakan skala Likert 1 sampai 5 dengan deskriptor objektif:")

    tbl_dif_skala = doc.add_table(rows=6, cols=4)
    tbl_dif_skala.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_dif_skala.rows[0])
    tbl_dif_skala.rows[0].cells[0].paragraphs[0].text = "Skor"
    tbl_dif_skala.rows[0].cells[1].paragraphs[0].text = "Difficulty (Kesulitan)"
    tbl_dif_skala.rows[0].cells[2].paragraphs[0].text = "Importance (Kepentingan)"
    tbl_dif_skala.rows[0].cells[3].paragraphs[0].text = "Frequency (Frekuensi)"

    skala_rows = [
        ("1", "Sangat Mudah: Prosedur rutin tanpa variasi.", "Sangat Rendah: Tidak berdampak pada layanan.", "Jarang Sekali: < 1 kali per tahun."),
        ("2", "Mudah: Butuh sedikit panduan umum.", "Rendah: Dampak administratif kecil dapat diperbaiki.", "Jarang: 1–3 kali dalam 6 bulan."),
        ("3", "Sedang: Butuh pemahaman aturan kerja.", "Sedang: Berdampak pada keterlambatan minor layanan.", "Sedang: 1–3 kali per bulan."),
        ("4", "Sulit: Melibatkan negosiasi regulasi multi-pihak.", "Tinggi: Komplain publik & potensi sengketa hukum.", "Sering: 1–4 kali per minggu."),
        ("5", "Sangat Sulit: Tekanan tinggi, konflik jadwal & audit PAD.", "Sangat Kritis: Fatalitas PAD, gugatan hukum, citra dinas.", "Sangat Sering: Dilakukan setiap hari kerja.")
    ]
    for idx, r in enumerate(skala_rows):
        row = tbl_dif_skala.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[2].paragraphs[0].text = r[2]
        row.cells[3].paragraphs[0].text = r[3]

    add_h2("2.3 Matriks Penilaian 7 Tugas Jabatan Operator Layanan Operasional")
    add_p("Berdasarkan identifikasi tugas pokok aparatur pengelola SIPELOR BEDAS, diperoleh matriks DIF sebagai berikut:")

    tbl_matriks = doc.add_table(rows=8, cols=7)
    tbl_matriks.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_matriks.rows[0])
    tbl_matriks.rows[0].cells[0].paragraphs[0].text = "Kode"
    tbl_matriks.rows[0].cells[1].paragraphs[0].text = "Nama Tugas Jabatan"
    tbl_matriks.rows[0].cells[2].paragraphs[0].text = "D"
    tbl_matriks.rows[0].cells[3].paragraphs[0].text = "I"
    tbl_matriks.rows[0].cells[4].paragraphs[0].text = "F"
    tbl_matriks.rows[0].cells[5].paragraphs[0].text = "Total (D×I×F)"
    tbl_matriks.rows[0].cells[6].paragraphs[0].text = "Keputusan Diklat"

    matriks_rows = [
        ("T01", "Verifikasi Berkas Persyaratan Pemesanan Lapangan", "2", "4", "5", "40", "Job Aid (Alat Bantu)"),
        ("T02", "Mitigasi & Resolusi Bentrok Jadwal Pemakaian Lapangan", "5", "5", "4", "100", "PELATIHAN DIKLAT UTAMA"),
        ("T03", "Validasi Bukti Pembayaran & Penerbitan Billing Retribusi", "3", "5", "4", "60", "Job Aid / On the Job"),
        ("T04", "Pelayanan Check-in Pengguna via Pemindaian QR Code", "2", "3", "5", "30", "On the Job Training"),
        ("T05", "Rekonsiliasi Penerimaan Kas Retribusi Daerah Mingguan", "3", "4", "3", "36", "On the Job Training"),
        ("T06", "Penanganan Pengaduan dan Kendala Fasilitas Lapangan", "3", "4", "3", "36", "Job Aid / SOP"),
        ("T07", "Inventarisasi dan Pemutakhiran Kondisi Sarpras", "2", "4", "2", "16", "Job Aid / Formulir")
    ]
    for idx, r in enumerate(matriks_rows):
        row = tbl_matriks.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[2].paragraphs[0].text = r[2]
        row.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[3].paragraphs[0].text = r[3]
        row.cells[3].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[4].paragraphs[0].text = r[4]
        row.cells[4].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[5].paragraphs[0].text = r[5]
        row.cells[5].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[5].paragraphs[0].runs[0].bold = True
        row.cells[6].paragraphs[0].text = r[6]
        if "DIKLAT" in r[6]:
            set_cell_background(row.cells[6], "FEF3C7")
            row.cells[6].paragraphs[0].runs[0].bold = True

    add_h2("2.4 Logika Pohon Keputusan DOE-HDBK-1078-94")
    add_p(
        "Berdasarkan diagram alur pohon keputusan DOE-HDBK-1078-94, Tugas T02 dievaluasi melalui serangkaian "
        "gerbang logika penentu:"
    )
    add_bullet("Tugas T02 memiliki dampak langsung terhadap kepatuhan Perda No. 1/2024 dan potensi sengketa hukum publik. Konsekuensi kesalahan fatal.", "Gerbang 1 (Importance > 3?): YA. ")
    add_bullet("Tugas T02 membutuhkan analisis hak istimewa protokoler daerah vs penyewa umum, negosiasi persuasi, serta manipulasi data sistem. Tidak dapat diselesaikan hanya dengan membaca formulir sederhana.", "Gerbang 2 (Difficulty > 3?): YA. ")
    add_bullet("Terjadi 1–4 kali per minggu akibat padatnya permohonan sarana olahraga di Kabupaten Bandung.", "Gerbang 3 (Frequency > 2?): YA. ")
    add_bullet("T02 dialokasikan secara mutlak ke dalam Pelatihan Terstruktur Berbasis Kelas dan Praktik Simulasi Laboratorium Komputer.", "Keputusan Akhir Pohon DOE: ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02)
    # ══════════════════════════════════════════════════════════
    add_h1("BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02 - MITIGASI & RESOLUSI BENTROK JADWAL)")
    
    add_h2("3.1 Profil dan Justifikasi Pemilihan Tugas Kritis T02")
    add_p("FORM 5 - LEMBAR ANALISIS TUGAS TERPILIH (SELECTED TASK ANALYSIS)")
    add_bullet("Operator Layanan Operasional / Pranata Komputer / Pengelola Sarpras.", "Jabatan: ")
    add_bullet("T02 — Mitigasi, Negosiasi, dan Resolusi Bentrok Jadwal Pemakaian Lapangan Olahraga.", "Nama Tugas: ")
    add_bullet("Dinas Pemuda dan Olahraga Kabupaten Bandung.", "Unit Kerja: ")
    add_bullet("Tugas ini merupakan titik tumpu utama keberhasilan tata kelola sistem SIPELOR. Kesalahan dalam menangani bentrok jadwal berdampak pada sengketa keterbukaan informasi, potensi kerugian retribusi daerah, dan hilangnya kepercayaan publik terhadap profesionalitas aparatur DISPORA.", "Justifikasi Kritis: ")

    add_h2("3.2 Analisis Tahapan Kinerja (Performance Steps & Sub-Tasks)")
    add_p("Pelaksanaan Tugas T02 diuraikan ke dalam 5 langkah kerja operasional berurutan:")

    add_h3("Langkah 1: Deteksi Dini & Identifikasi Konflik Jadwal")
    add_bullet("Membuka menu 'Kalender Penggunaan' dan 'Notifikasi Konflik' pada Dashboard Admin SIPELOR.", "1.1 ")
    add_bullet("Mengidentifikasi kode booking yang saling tumpang tindih pada tanggal, jam, dan venue yang sama.", "1.2 ")
    add_bullet("Mencatat profil kedua pihak pemohon (kategori: agenda kedinasan Pemkab/KONI vs pemohon masyarakat umum).", "1.3 ")

    add_h3("Langkah 2: Analisis Hierarki Prioritas & Regulasi Acuan")
    add_bullet("Memeriksa status legalitas surat permohonan acara protokoler daerah sesuai SOP-04/DISPORA/2026.", "2.1 ")
    add_bullet("Menguji status pembayaran retribusi pihak penyewa umum berdasarkan bukti transfer Kas Daerah.", "2.2 ")
    add_bullet("Menetapkan pihak yang berhak mempertahankan jadwal dan pihak yang diajukan untuk penyesuaian (rescheduling) secara objektif tanpa diskriminasi.", "2.3 ")

    add_h3("Langkah 3: Komunikasi & Negosiasi Persuasif")
    add_bullet("Menghubungi kontak penanggung jawab pihak pemohon terdampak dalam waktu maksimal 2 jam sejak deteksi sistem.", "3.1 ")
    add_bullet("Menyampaikan permohonan maaf dinas dan penjelasan landasan regulasi kedinasan secara santun.", "3.2 ")
    add_bullet("Menawarkan minimal 2 alternatif solusi: (a) Penggeseran jam pada hari yang sama, (b) Pemindahan ke venue setara, atau (c) Pengalihan ke pekan berikutnya dengan fasilitas kompensasi gratis penerangan lampu.", "3.3 ")

    add_h3("Langkah 4: Eksekusi Penyesuaian Jadwal pada Sistem SIPELOR")
    add_bullet("Mengakses detail booking pada Admin Panel dan memilih opsi 'Reschedule / Pindah Jadwal'.", "4.1 ")
    add_bullet("Memilih slot tanggal dan jam pengganti yang telah disepakati bersama pemohon.", "4.2 ")
    add_bullet("Menyimpan perubahan sehingga sistem secara otomatis mengunci (lock) slot baru dan membebaskan slot lama.", "4.3 ")
    add_bullet("Mengirimkan pembaruan e-tiket dan kode QR valid ke akun mobile penyewa.", "4.4 ")

    add_h3("Langkah 5: Penerbitan Berita Acara & Pelaporan Audit Trail")
    add_bullet("Menyusun Berita Acara Penyesuaian Jadwal (Format BA-02) yang ditandatangani operator dan pemohon.", "5.1 ")
    add_bullet("Mengunggah berkas scan BA-02 ke repositori berkas booking pada sistem.", "5.2 ")
    add_bullet("Mencatat log audit mutasi jadwal untuk keperluan pemeriksaan BPK / Inspektorat Daerah.", "5.3 ")

    add_h2("3.3 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA Matrix)")
    
    tbl_ksa = doc.add_table(rows=6, cols=4)
    tbl_ksa.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ksa.rows[0])
    tbl_ksa.rows[0].cells[0].paragraphs[0].text = "Langkah"
    tbl_ksa.rows[0].cells[1].paragraphs[0].text = "Knowledge (Pengetahuan)"
    tbl_ksa.rows[0].cells[2].paragraphs[0].text = "Skill (Keterampilan)"
    tbl_ksa.rows[0].cells[3].paragraphs[0].text = "Attitude (Sikap Kerja)"

    ksa_rows = [
        ("Langkah 1", "Paham arsitektur kalender SIPELOR & basis data Supabase.", "Cepat memfilter data konflik dan memvalidasi ID booking.", "Cermat, waspada, dan teliti memeriksa rincian jam."),
        ("Langkah 2", "Kuasai Perda No. 1/2024 dan SOP-04 skala prioritas.", "Menganalisis urgensi acara dan status hukum pembayaran.", "Objektif, adil, tegas, dan berintegritas tinggi."),
        ("Langkah 3", "Teknik komunikasi persuasif dan manajemen komplain.", "Negosiasi win-win solution dan peredaman emosi pemohon.", "Empatik, santun, sabar, dan mengutamakan pelayanan prima."),
        ("Langkah 4", "Prosedur modul admin SIPELOR dan alur transaksi RLS.", "Cepat mengeksekusi mutasi jadwal tanpa error sistem.", "Disiplin, bertanggung jawab, dan tepat waktu."),
        ("Langkah 5", "Format baku Berita Acara dan prinsip audit trail SPBE.", "Menyusun dokumentasi yuridis dan mengunggah e-dokumen.", "Akuntabel, transparan, dan patuh tata kelola arsip.")
    ]
    for idx, r in enumerate(ksa_rows):
        row = tbl_ksa.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[2].paragraphs[0].text = r[2]
        row.cells[3].paragraphs[0].text = r[3]

    add_h2("3.4 Sarana, Alat, Bahan, dan Regulasi Acuan Operasional")
    add_bullet("Komputer Desktop / Laptop kerja terhubung internet dengan web browser modern dan SIPELOR Admin Desktop Client.", "1. Perangkat Keras: ")
    add_bullet("Platform SIPELOR BEDAS (Admin Dashboard, Database PostgreSQL Supabase, WhatsApp Gateway Notifikasi).", "2. Perangkat Lunak: ")
    add_bullet("Formulir Berita Acara Penyesuaian Jadwal (BA-02), lembar verifikasi pembayaran Kasda, stempel dinas.", "3. Dokumen & Formulir: ")
    add_bullet("Perda Kab. Bandung No. 1/2024, Keputusan Bupati tentang Penggunaan Si Jalak Harupat, SOP-04/DISPORA/2026.", "4. Regulasi Acuan: ")

    add_h2("3.5 Standar Kinerja dan Indikator Keberhasilan Tugas")
    add_bullet("Waktu tanggap (response time) deteksi bentrok jadwal maksimal 60 menit sejak terbitnya permohonan ganda.", "a. Kecepatan Respons: ")
    add_bullet("Tingkat penerimaan pemohon terhadap opsi solusi penyesuaian jadwal minimal 90% tanpa eskalasi sengketa.", "b. Efektivitas Negosiasi: ")
    add_bullet("100% mutasi jadwal tercatat pada log audit sistem dan memiliki arsip Berita Acara sah.", "c. Kepatuhan Administratif: ")
    add_bullet("Nol rupiah kerugian retribusi daerah (PAD) akibat kesalahan pemindahan jadwal atau pembatalan sepihak.", "d. Akuntabilitas Keuangan: ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA
    # ══════════════════════════════════════════════════════════
    add_h1("BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA (LK 1 - LK 4)")
    
    add_h2("4.1 Lembar Kerja 1: Analisis Instruksional dan Pemetaan Hirarki")
    add_p(
        "Tujuan Instruksional Umum (TIU): Peserta pelatihan mampu melaksanakan mitigasi, analisis regulasi, "
        "negosiasi persuasif, dan eksekusi teknis penyesuaian jadwal bentrok pada sistem SIPELOR BEDAS "
        "sesuai dengan SOP-04/DISPORA/2026 dan Perda No. 1/2024 secara tepat, cepat, dan akuntabel."
    )
    add_p("Struktur Hirarki Kompetensi Instruksional:")
    add_bullet("Sub-Kompetensi 1 (Mendasari): Mengidentifikasi hierarki prioritas penggunaan fasilitas dan dasar hukum Perda No. 1/2024.", "• ")
    add_bullet("Sub-Kompetensi 2 (Menganalisis): Mendeteksi potensi bentrok jadwal pada sistem SIPELOR dan memverifikasi validitas permohonan.", "• ")
    add_bullet("Sub-Kompetensi 3 (Menerapkan): Merumuskan opsi alternatif solusi (rescheduling / venue setara) dan menyusun Berita Acara.", "• ")
    add_bullet("Sub-Kompetensi 4 (Mendemonstrasikan): Melakukan komunikasi persuasif kepada pemohon dan mengeksekusi mutasi jadwal pada sistem.", "• ")

    add_h2("4.2 Lembar Kerja 2: Perumusan TIU dan TIK/IHB Berbasis Kaidah ABCD")
    add_p("Perumusan Indikator Hasil Belajar (IHB) dirumuskan berdasarkan format Audience, Behavior, Condition, and Degree (ABCD):")

    tbl_tik = doc.add_table(rows=6, cols=5)
    tbl_tik.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_tik.rows[0])
    tbl_tik.rows[0].cells[0].paragraphs[0].text = "No"
    tbl_tik.rows[0].cells[1].paragraphs[0].text = "Kode"
    tbl_tik.rows[0].cells[2].paragraphs[0].text = "Rumusan TIK / IHB (Kaidah ABCD)"
    tbl_tik.rows[0].cells[3].paragraphs[0].text = "Level Bloom"
    tbl_tik.rows[0].cells[4].paragraphs[0].text = "Keterkaitan Materi"

    tik_data = [
        ("1", "IHB 1", "Peserta dapat mengidentifikasi hierarki prioritas pemanfaatan fasilitas sarana olahraga sesuai regulasi Perda No. 1/2024 secara tepat tanpa kesalahan acuan.", "C1 (Mengingat)", "Struktur Regulasi Retribusi & Hak Pakai"),
        ("2", "IHB 2", "Diberikan data notifikasi tumpang tindih pesanan, peserta dapat menganalisis akar penyebab konflik jadwal pada kalender SIPELOR secara akurat.", "C2 (Memahami)", "Navigasi Kalender Admin & Supabase"),
        ("3", "IHB 3", "Diberikan kasus bentrok antara OPD Pemkab dan penyewa umum berbayar, peserta dapat menentukan opsi solusi resolusi jadwal sesuai SOP-04 dengan cepat.", "C3 (Menerapkan)", "Penyusunan Opsi Kompensasi & Rescheduling"),
        ("4", "IHB 4", "Melalui simulasi meja, peserta dapat mendemonstrasikan teknik komunikasi persuasif dan penyusunan Berita Acara Rekonsiliasi tanpa keluhan.", "C3 (Menerapkan)", "Komunikasi Pelayanan & Administrasi BA"),
        ("5", "IHB 5", "Diberikan skenario sengketa jadwal multi-pihak, peserta dapat mengevaluasi dan menetapkan keputusan alokasi lapangan terbaik secara objektif dan akuntabel.", "C4 (Menganalisis)", "Audit Trail & Pengesahan Mutasi Sistem")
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

    add_h2("4.3 Lembar Kerja 3: Pemetaan Materi Pokok (MP 1–5) dan Submateri Pokok (SMP)")
    add_p("Kurikulum diklat diturunkan ke dalam 5 Materi Pokok (MP) terpadu:")
    add_bullet("Regulasi Retribusi Daerah, Ketentuan Hak Pakai, Hak Istimewa Acara Kenegaraan/Protokoler Daerah, dan Klausul Force Majeure.", "MP 1: Kerangka Hukum & Kebijakan Hak Pakai Sarana Olahraga → ")
    add_bullet("Matriks Deteksi Dini Sistem, Alur Notifikasi Tumpang Tindih, dan Prosedur Validasi Surat Perintah Pimpinan.", "MP 2: Prosedur Operasional Standar (SOP) Penanganan Bentrok Jadwal → ")
    add_bullet("Teknik Penyesuaian Slot Waktu (Rescheduling), Penawaran Lapangan Setara, dan Mekanisme Penerbitan Voucher Kompensasi Retribusi.", "MP 3: Rekayasa Solusi Penjadwalan & Kompensasi Layanan → ")
    add_bullet("Psikologi Pelayanan Prima, Teknik De-eskalasi Ketegangan Penyewa, dan Format Baku Berita Acara Rekonsiliasi (BA-02).", "MP 4: Komunikasi Pelayanan & Administrasi Berita Acara → ")
    add_bullet("Pembaruan Status Jadwal Real-time, Pemutakhiran Database Supabase, dan Pengiriman E-tiket QR Code Pengganti.", "MP 5: Eksekusi Teknis Sistem SIPELOR & Audit Log Trail → ")

    add_h2("4.4 Lembar Kerja 4: Rencana Skenario Pembelajaran & Alokasi Waktu")
    add_p("Pelatihan dilaksanakan selama 2 hari kerja (Total 16 Jam Pelajaran / JP @ 45 menit):")
    add_bullet("Hari 1 (8 JP): Pembahasan Regulasi Perda No. 1/2024, Prosedur Baku SOP-04, Telaah Studi Kasus Nyata Si Jalak Harupat, dan Diskusi Kelompok Terarah.", "• ")
    add_bullet("Hari 2 (8 JP): Praktik Simulasi Komunikasi Persuasif (Role-Play), Eksekusi Sistem di Laboratorium Komputer Admin SIPELOR, Evaluasi Unjuk Kerja, dan Penyusunan Berita Acara.", "• ")

    add_h2("4.5 Rubrik Penilaian Observasi Unjuk Kerja (Performance Assessment Checklist)")
    add_p(
        "Penilaian unjuk kerja peserta dilakukan secara autentik oleh fasilitator/instruktur selama sesi "
        "simulasi praktik role-play dan manipulasi sistem admin laboratorium dengan rubrik berbobot:"
    )

    tbl_rubrik = doc.add_table(rows=6, cols=4)
    tbl_rubrik.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_rubrik.rows[0])
    tbl_rubrik.rows[0].cells[0].paragraphs[0].text = "No"
    tbl_rubrik.rows[0].cells[1].paragraphs[0].text = "Dimensi Unjuk Kerja (Kinerja Praktik)"
    tbl_rubrik.rows[0].cells[2].paragraphs[0].text = "Bobot"
    tbl_rubrik.rows[0].cells[3].paragraphs[0].text = "Indikator Penilaian Kinerja (Skor 1-100)"

    rubrik_data = [
        ("1", "Kecepatan & Akurasi Deteksi Jadwal", "20%", "Kemampuan memfilter slot bentrok di kalender admin dalam < 5 menit."),
        ("2", "Ketepatan Analisis Regulasi & Prioritas", "20%", "Mendasarkan urutan prioritas pada Perda 1/2024 dan instruksi kedinasan."),
        ("3", "Etika Komunikasi & Negosiasi Persuasif", "25%", "Penggunaan bahasa santun, empati, dan keberhasilan menawarkan solusi win-win."),
        ("4", "Keterampilan Operasional Sistem SIPELOR", "20%", "Kecepatan dan ketepatan melakukan mutasi jadwal, generate QR e-tiket baru."),
        ("5", "Kelengkapan Berita Acara & Audit Trail", "15%", "Kerapian dokumen BA-02, tanda tangan para pihak, dan catatan log mutasi.")
    ]
    for idx, r in enumerate(rubrik_data):
        row = tbl_rubrik.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = r[0]
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = r[1]
        row.cells[2].paragraphs[0].text = r[2]
        row.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[3].paragraphs[0].text = r[3]

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB V: ARSITEKTUR TEKNOLOGI & KODE SUMBER
    # ══════════════════════════════════════════════════════════
    add_h1("BAB V: ARSITEKTUR TEKNOLOGI & PANDUAN KODE SUMBER SIPELOR BEDAS")
    
    add_h2("5.1 Arsitektur Sistem Tiga-Lapis (Three-Tier Enterprise Cloud)")
    add_p("Platform SIPELOR BEDAS dibangun dengan arsitektur enterprise modern yang menjamin skalabilitas, integritas data, dan ketersediaan tinggi:")
    add_bullet("Aplikasi Mobile Android/iOS (Flutter) untuk penyewa umum dan wasit, serta Web Portal / Desktop Admin (Electron) untuk operator dinas.", "1. Presentation Tier (Frontend): ")
    add_bullet("RESTful API Supabase, Node.js Microservices, Engine Pengesahan QR Code, dan Background Workers sinkronisasi pembayaran.", "2. Application / Logic Tier: ")
    add_bullet("PostgreSQL Database berkinerja tinggi, Supabase Auth dengan GoTrue, Row Level Security (RLS) terisolasi per role, dan Object Storage terenkripsi.", "3. Data Tier (Cloud Database): ")

    add_h2("5.2 Aplikasi Mobile SIPELOR (Flutter, Clean Architecture & Offline Cache)")
    add_bullet("Struktur Folder: Mengikuti prinsip Clean Architecture (data layer, domain layer, presentation layer) yang memisahkan logika bisnis dari UI.", "• ")
    add_bullet("State Management: Menggunakan Provider / Riverpod untuk reaktivitas antarmuka yang cepat dan hemat memori.", "• ")
    add_bullet("Offline-First Caching: Memanfaatkan SharedPreferences terenkripsi dan SQLite lokal sehingga e-tiket tetap dapat ditampilkan meski tanpa koneksi internet di gerbang stadion.", "• ")

    add_h2("5.3 Basis Data Cloud Supabase (PostgreSQL, RLS Policies & Triggers)")
    add_p("Seluruh data tersimpan secara aman pada engine PostgreSQL dengan pengamanan Row Level Security (RLS) aktif:")
    add_bullet("Tabel bookings: Menyimpan data reservasi lapangan, kode booking unik, status pembayaran, dan relasi waktu sewa.", "• ")
    add_bullet("Tabel fields / sarpras_desa: Menyimpan metadata gelanggang olahraga, titik koordinat latitude/longitude, foto fasilitas, dan tarif retribusi.", "• ")
    add_bullet("Tabel youth_organizations / bedas_preneur: Menyimpan database Satu Data Kepemudaan (OKP, Pemuda Pelopor, dan Wirausaha Muda).", "• ")
    add_bullet("Pencegahan Double Booking Atomik: Menggunakan PostgreSQL Stored Procedure dengan mekanisme row-locking (SELECT ... FOR UPDATE) untuk mencegah race condition saat ribuan pemohon mengakses slot populer di waktu bersamaan.", "• ")

    add_h2("5.4 Panel Administrasi Desktop & Web (Role-Based Access Control & GIS Leaflet)")
    add_bullet("Teknologi: Dibangun dengan arsitektur SPA (Single Page Application) modern dan dibungkus menggunakan Electron untuk platform desktop Windows installer.", "• ")
    add_bullet("Role-Based Access: Pembagian hak akses berjenjang (Superadmin, Verifikator Sarpras, Pengelola Pemuda, Petugas Lapangan).", "• ")
    add_bullet("Integrasi GIS Interaktif: Memanfaatkan Leaflet.js dengan basemap CartoDB Voyager dan citra satelit Esri World Imagery untuk memetakan sebaran sarpras olahraga dan organisasi pemuda se-Kabupaten Bandung secara real-time.", "• ")

    add_h2("5.5 Tata Kelola Keamanan Siber (Anti-Tampering, RASP & Audit Logging)")
    add_bullet("Anti-Tampering & RASP: Perlindungan aplikasi mobile dari percobaan dekompilasi, reverse engineering, deteksi root/jailbreak, dan SSL Certificate Pinning.", "• ")
    add_bullet("Audit Trail Imutabel: Setiap tindakan verifikasi, mutasi jadwal, dan pembatalan pesanan terekam ke tabel audit_logs dengan informasi alamat IP, user ID operator, timestamp, dan payload perubahan data.", "• ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  BAB VI: PENUTUP DAN RENCANA TINDAK LANJUT
    # ══════════════════════════════════════════════════════════
    add_h1("BAB VI: PENUTUP, RENCANA TINDAK LANJUT & LEMBAR PENGESAHAN RESMI")
    
    add_h2("6.1 Kesimpulan")
    add_p(
        "Penyusunan Modul Pelatihan Teknis dan Panduan Arsitektur Sistem SIPELOR BEDAS ini membuktikan "
        "bahwa modernisasi tata kelola sarana olahraga dan kepemudaan daerah bertumpu pada keselarasan "
        "antara integritas infrastruktur perangkat lunak dan keunggulan kompetensi aparatur pemerintah daerah."
    )
    add_p(
        "Melalui penerapan metodologi DIF dan pohon keputusan DOE-HDBK-1078-94, tugas mitigasi bentrok jadwal (T02) "
        "telah berhasil dianalisis secara komprehensif ke dalam tahapan kinerja operasional terukur (Form 5), "
        "desain instruksional yang berfokus pada hasil (LK 1 s/d LK 4), instrumen rubrik penilaian unjuk kerja autentik, "
        "serta dokumentasi arsitektur teknologi yang kokoh dan berkelanjutan."
    )

    add_h2("6.2 Rencana Aksi Pasca Diklat")
    add_bullet("Penyelenggaraan pelatihan berkala bagi seluruh pengelola gelanggang olahraga dan operator loket se-Kabupaten Bandung minimal 2 kali dalam setahun.", "1. Diklat Berkelanjutan: ")
    add_bullet("Integrasi modul pemantauan real-time ke dalam Command Center Kabupaten Bandung untuk transparansi pelaporan pimpinan.", "2. Integrasi Satu Data: ")
    add_bullet("Pemeliharaan rutin sertifikat keamanan, backup basis data mingguan, dan audit kepatuhan SOP pelayanan secara konsisten.", "3. Pemeliharaan Sistem: ")

    add_h2("6.3 Lembar Pengesahan Pelatihan Resmi")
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
    out_path = os.path.abspath("docs/MODUL_PELATIHAN_DAN_ARSITEKTUR_SIPELOR_BEDAS_REVISI_TANPA_KUIS.docx")
    doc.save(out_path)
    print(f"✅ Dokumen Edisi Bersih Berhasil Disimpan: {out_path}")

if __name__ == '__main__':
    create_clean_module()
