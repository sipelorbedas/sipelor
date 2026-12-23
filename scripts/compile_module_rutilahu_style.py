# -*- coding: utf-8 -*-
"""
Generator Master Modul Pelatihan SIPELOR BEDAS
Sesuai Format & Sistematika Standar: Modul Pelatihan - Rutilahu (BKPSDM & LAN RI)
Dinas Pemuda dan Olahraga Kabupaten Bandung
"""

import os
import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls

def create_module_rutilahu_style():
    doc = docx.Document()

    # ── Page Margins (Standard Kedinasan: Left 3cm, Top/Right/Bottom 2.5cm) ──
    for sec in doc.sections:
        sec.top_margin = Inches(0.984)      # 2.5 cm
        sec.bottom_margin = Inches(0.984)   # 2.5 cm
        sec.left_margin = Inches(1.181)     # 3.0 cm
        sec.right_margin = Inches(0.984)    # 2.5 cm
        sec.page_width = Inches(8.5)
        sec.page_height = Inches(11.0)

    # ── Color Palette (Matching Rutilahu Template) ──
    NAVY = RGBColor(0x1F, 0x4E, 0x79)       # #1F4E79 (Heading color)
    BLACK = RGBColor(0x1E, 0x29, 0x3B)      # Body text
    MUTED = RGBColor(0x64, 0x74, 0x8B)      # Subtitle
    FILL_HEADER = "D9EAF7"                  # Light blue header fill
    FILL_ZEBRA = "F8FAFC"                   # Soft zebra striping

    # ── Helper Styling Functions ──
    def set_cell_background(cell, hex_color):
        shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>')
        cell._tc.get_or_add_tcPr().append(shading)

    def set_cell_margins(cell, top=120, bottom=120, left=150, right=150):
        tcPr = cell._tc.get_or_add_tcPr()
        tcMar = OxmlElement('w:tcMar')
        for m, val in [('w:top', top), ('w:bottom', bottom), ('w:left', left), ('w:right', right)]:
            node = parse_xml(f'<{m} {nsdecls("w")} w:w="{val}" w:type="dxa"/>')
            tcMar.append(node)
        tcPr.append(tcMar)

    def style_header_row(row, bg_color=FILL_HEADER):
        for cell in row.cells:
            set_cell_background(cell, bg_color)
            set_cell_margins(cell, top=140, bottom=140, left=140, right=140)
            for p in cell.paragraphs:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
                for run in p.runs:
                    run.font.bold = True
                    run.font.size = Pt(10)
                    run.font.color.rgb = NAVY

    def style_data_row(row, is_even=False):
        bg_color = FILL_ZEBRA if is_even else "FFFFFF"
        for cell in row.cells:
            set_cell_background(cell, bg_color)
            set_cell_margins(cell, top=100, bottom=100, left=130, right=130)
            for p in cell.paragraphs:
                for run in p.runs:
                    run.font.size = Pt(9.5)
                    run.font.color.rgb = BLACK

    def add_h1(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(18)
        p.paragraph_format.space_after = Pt(6)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(15)
        run.font.color.rgb = NAVY
        p.style = 'Heading 1'
        return p

    def add_h2(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(12)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(12)
        run.font.color.rgb = NAVY
        p.style = 'Heading 2'
        return p

    def add_h3(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(9)
        p.paragraph_format.space_after = Pt(2)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True
        run.font.size = Pt(10.5)
        run.font.color.rgb = NAVY
        p.style = 'Heading 3'
        return p

    def add_p(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(5)
        p.paragraph_format.line_spacing = 1.15
        run = p.add_run(text)
        run.font.size = Pt(10)
        run.font.color.rgb = BLACK
        return p

    def add_bullet(text, prefix=""):
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_before = Pt(1)
        p.paragraph_format.space_after = Pt(2.5)
        p.paragraph_format.line_spacing = 1.15
        if prefix:
            r_pre = p.add_run(prefix)
            r_pre.bold = True
            r_pre.font.size = Pt(10)
            r_pre.font.color.rgb = NAVY
        r_txt = p.add_run(text)
        r_txt.font.size = Pt(10)
        r_txt.font.color.rgb = BLACK
        return p

    # ══════════════════════════════════════════════════════════
    #  COVER PAGE (HALAMAN JUDUL)
    # ══════════════════════════════════════════════════════════
    p_sp = doc.add_paragraph()
    p_sp.paragraph_format.space_before = Pt(36)

    p_mod = doc.add_paragraph()
    p_mod.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_mod = p_mod.add_run("MODUL PEMBELAJARAN / PELATIHAN")
    r_mod.bold = True
    r_mod.font.size = Pt(14)
    r_mod.font.color.rgb = NAVY

    p_judul = doc.add_paragraph()
    p_judul.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_judul.paragraph_format.space_before = Pt(14)
    p_judul.paragraph_format.space_after = Pt(16)
    r_j = p_judul.add_run(
        "PENGELOLAAN SISTEM INFORMASI PELAYANAN OLAHRAGA\n"
        "DAN KEPEMUDAAN (SIPELOR BEDAS)\n"
        "Mitigasi dan Resolusi Bentrok Jadwal Pemanfaatan Sarana Keolahragaan\n"
        "serta Tata Kelola Satu Data Kepemudaan Daerah"
    )
    r_j.bold = True
    r_j.font.size = Pt(16)
    r_j.font.color.rgb = NAVY

    p_meta = doc.add_paragraph()
    p_meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_meta.paragraph_format.space_before = Pt(18)
    p_meta.paragraph_format.line_spacing = 1.3
    r_m = p_meta.add_run(
        "Nama Diklat/Pelatihan: Pelatihan Pembuatan Modul / Diklat Teknis ASN\n"
        "Nama Penulis: RAMA AGIMULIA, S.Kom.\n"
        "Instansi: Dinas Pemuda dan Olahraga Kabupaten Bandung\n\n\n"
        "KABUPATEN BANDUNG\n"
        "2026"
    )
    r_m.font.size = Pt(11)
    r_m.font.color.rgb = BLACK

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  A. IDENTITAS DAN PENGENDALIAN DOKUMEN
    # ══════════════════════════════════════════════════════════
    add_h1("A. IDENTITAS DAN PENGENDALIAN DOKUMEN")
    
    tbl_id = doc.add_table(rows=7, cols=2)
    tbl_id.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_id.rows[0])
    tbl_id.rows[0].cells[0].paragraphs[0].text = "Unsur"
    tbl_id.rows[0].cells[1].paragraphs[0].text = "Keterangan"

    id_data = [
        ("Judul Modul", "Pengelolaan Sistem Informasi Pelayanan Olahraga dan Kepemudaan (SIPELOR BEDAS)"),
        ("Nama Diklat/Pelatihan", "Pelatihan Pembuatan Modul / Diklat Teknis Pelayanan Publik"),
        ("Instansi Penyelenggara", "Badan Kepegawaian dan Pengembangan Sumber Daya Manusia (BKPSDM) dan LAN RI"),
        ("Penulis / Penyusun", "Rama Agimulia, S.Kom. (Operator Layanan Operasional / Pranata Komputer)"),
        ("Instansi Asal", "Dinas Pemuda dan Olahraga Kabupaten Bandung"),
        ("Tahun Penyusunan", "2026"),
    ]
    for idx, (u, k) in enumerate(id_data):
        row = tbl_id.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = u
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = k

    add_h2("RIWAYAT PERUBAHAN DOKUMEN")
    tbl_ver = doc.add_table(rows=3, cols=5)
    tbl_ver.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ver.rows[0])
    tbl_ver.rows[0].cells[0].paragraphs[0].text = "Versi"
    tbl_ver.rows[0].cells[1].paragraphs[0].text = "Tanggal"
    tbl_ver.rows[0].cells[2].paragraphs[0].text = "Bagian yang Diubah"
    tbl_ver.rows[0].cells[3].paragraphs[0].text = "Uraian Perubahan"
    tbl_ver.rows[0].cells[4].paragraphs[0].text = "Penyusun"

    ver_data = [
        ("0.1", "06-11-2026", "Draft Awal", "Pengumpulan instrumen DIF dan analisis tugas terpilih (T02)", "Rama Agimulia, S.Kom."),
        ("1.0", "13-11-2026", "Seluruh Dokumen", "Penyusunan modul terpadu sesuai sistematika standar pelatihan kedinasan (Rutilahu format)", "Rama Agimulia, S.Kom.")
    ]
    for idx, r in enumerate(ver_data):
        row = tbl_ver.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        for c_idx, val in enumerate(r):
            row.cells[c_idx].paragraphs[0].text = val
            if c_idx == 0:
                row.cells[c_idx].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  B. KATA PENGANTAR
    # ══════════════════════════════════════════════════════════
    add_h1("B. KATA PENGANTAR")
    add_p(
        "Puji dan syukur kami panjatkan ke hadirat Allah SWT atas limpahan rahmat dan hidayah-Nya, sehingga "
        "Modul Pembelajaran / Pelatihan 'Pengelolaan Sistem Informasi Pelayanan Olahraga dan Kepemudaan (SIPELOR BEDAS)' "
        "dapat diselesaikan dengan baik."
    )
    add_p(
        "Modul ini disusun sebagai bahan ajar dan panduan operasional terstandar bagi aparatur sipil negara di lingkungan "
        "Dinas Pemuda dan Olahraga Kabupaten Bandung. Penyusunan modul dilandasi oleh kebutuhan nyata di lapangan, "
        "khususnya dalam menangani tantangan tumpang tindih (bentrok) jadwal penggunaan fasilitas olahraga daerah serta "
        "pengelolaan basis data organisasi kepemudaan secara terpadu dan akuntabel."
    )
    add_p(
        "Melalui penerapan metodologi ilmiah Analisis Kebutuhan Diklat Difficulty, Importance, and Frequency (DIF) "
        "dan Pohon Keputusan DOE-HDBK-1078-94, materi pembelajaran difokuskan secara mendalam pada tugas-tugas kritis "
        "aparatur, mulai dari penguasaan regulasi retribusi daerah, analisis skala prioritas, teknik komunikasi persuasif, "
        "hingga eksekusi teknis pada sistem SIPELOR BEDAS."
    )
    add_p(
        "Diharapkan modul ini mampu memberikan bekal pengetahuan, keterampilan teknis, dan sikap kerja profesional bagi "
        "peserta diklat, sehingga pelayanan publik bidang keolahragaan dan kepemudaan di Kabupaten Bandung semakin "
        "akuntabel, transparan, dan bebas dari praktik maladministrasi demi mewujudkan tata kelola yang BEDAS."
    )

    p_ttd = doc.add_paragraph()
    p_ttd.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p_ttd.paragraph_format.space_before = Pt(20)
    p_ttd.add_run("Soreang, 13 November 2026\n\n\n\n").font.size = Pt(10)
    r_ttd = p_ttd.add_run("RAMA AGIMULIA, S.Kom.\nOperator Layanan Operasional / Pranata Komputer\nNIP. DISPORA Kabupaten Bandung")
    r_ttd.bold = True
    r_ttd.font.size = Pt(10)

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  C. DAFTAR ISI
    # ══════════════════════════════════════════════════════════
    add_h1("C. DAFTAR ISI")
    daftar_isi = [
        ("A. IDENTITAS DAN PENGENDALIAN DOKUMEN", "i"),
        ("B. KATA PENGANTAR", "ii"),
        ("C. DAFTAR ISI", "iii"),
        ("D. DAFTAR INFORMASI VISUAL", "iv"),
        ("E. DAFTAR LAMPIRAN", "v"),
        ("F. PETUNJUK PENGGUNAAN MODUL", "1"),
        ("  1. Tujuan Penggunaan Modul", "1"),
        ("  2. Sasaran Pengguna", "1"),
        ("  3. Petunjuk Mempelajari Materi", "2"),
        ("  4. Urutan Pembelajaran", "2"),
        ("  5. Aktivitas dan Evaluasi", "3"),
        ("G. PENDAHULUAN", "4"),
        ("  1. Latar Belakang", "4"),
        ("  2. Deskripsi Singkat", "5"),
        ("  3. Tujuan Pembelajaran (TIU & TIK)", "6"),
        ("  4. Materi Pokok dan Submateri Pokok", "7"),
        ("H. MATERI PEMBELAJARAN", "9"),
        ("  BAB I. MATERI POKOK 1 – DASAR HUKUM DAN KEBIJAKAN PENGELOLAAN SARPRAS OLAHRAGA", "9"),
        ("    1.1 Latar Belakang Kebijakan Retribusi Sarpras", "9"),
        ("    1.2 Dasar Hukum dan Regulasi Acuan", "10"),
        ("    1.3 Maksud dan Tujuan", "11"),
        ("    1.4 Objek Retribusi, Tarif, Hak Pakai, dan Klausul Hak Istimewa Protokoler", "12"),
        ("    1.5 Kelembagaan Penyelenggara Layanan DISPORA", "14"),
        ("    Rangkuman Materi", "15"),
        ("    Latihan / Aktivitas Pembelajaran", "16"),
        ("    Evaluasi Materi BAB I", "17"),
        ("  BAB II. MATERI POKOK 2 – ANALISIS KEBUTUHAN DIKLAT (DIF & POHON KEPUTUSAN DOE)", "18"),
        ("    2.1 Konsep Dasar Analisis DIF", "18"),
        ("    2.2 Kriteria Skala Penilaian Standar Likert 1–5", "19"),
        ("    2.3 Matriks Penilaian DIF 7 Tugas Pokok Operator", "20"),
        ("    2.4 Penerapan Logika Pohon Keputusan DOE-HDBK-1078-94", "22"),
        ("    2.5 Justifikasi Ilmiah Penetapan Tugas Kritis T02", "23"),
        ("    Rangkuman Materi", "24"),
        ("    Latihan / Aktivitas Pembelajaran", "25"),
        ("    Evaluasi Materi BAB II", "26"),
        ("  BAB III. MATERI POKOK 3 – TATA CARA MITIGASI DAN RESOLUSI BENTROK JADWAL (FORM 5: T02)", "27"),
        ("    3.1 Profil dan Karakteristik Kritis Tugas T02", "27"),
        ("    3.2 Lima Tahapan Kerja Operasional (SOP-04)", "28"),
        ("    3.3 Standar Kinerja, Bahaya Fatalitas, dan Tindakan Mitigasi", "30"),
        ("    3.4 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA)", "32"),
        ("    3.5 Prosedur Penerbitan Berita Acara Rekonsiliasi (BA-02)", "34"),
        ("    Rangkuman Materi", "35"),
        ("    Latihan / Aktivitas Pembelajaran", "36"),
        ("    Evaluasi Materi BAB III", "37"),
        ("  BAB IV. MATERI POKOK 4 – ARSITEKTUR TEKNOLOGI SIPELOR BEDAS & SATU DATA KEPEMUDAAN", "38"),
        ("    4.1 Topologi Sistem Tiga Lapis (Flutter, Supabase, Electron)", "38"),
        ("    4.2 Prosedur Eksekusi Reschedule & Pencegahan Double Booking Atomik", "40"),
        ("    4.3 Panel Administrasi Desktop dan Integrasi Peta Spasial GIS Leaflet", "42"),
        ("    4.4 Pengelolaan Satu Data Bidang Kepemudaan Daerah", "44"),
        ("    4.5 Tata Kelola Keamanan Siber, RASP, dan Audit Trail", "46"),
        ("    Rangkuman Materi", "48"),
        ("    Latihan / Aktivitas Pembelajaran", "49"),
        ("    Evaluasi Materi BAB IV", "50"),
        ("I. EVALUASI PEMBELAJARAN", "51"),
        ("  Instrumen Evaluasi", "51"),
        ("  Kriteria Ketuntasan", "52"),
        ("J. PENUTUP", "53"),
        ("K. DAFTAR PUSTAKA", "54"),
        ("L. LAMPIRAN", "55")
    ]
    for judul, hal in daftar_isi:
        p_di = doc.add_paragraph()
        p_di.paragraph_format.space_before = Pt(1)
        p_di.paragraph_format.space_after = Pt(1)
        p_di.paragraph_format.line_spacing = 1.15
        p_di.add_run(judul).font.size = Pt(9.5)
        p_di.add_run(f" {'·' * max(4, 75 - len(judul))} ").font.size = Pt(8)
        p_di.add_run(hal).bold = True

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  D. DAFTAR INFORMASI VISUAL
    # ══════════════════════════════════════════════════════════
    add_h1("D. DAFTAR INFORMASI VISUAL")
    
    add_h2("Daftar Tabel")
    tbl_dt = doc.add_table(rows=6, cols=3)
    tbl_dt.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_dt.rows[0])
    tbl_dt.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_dt.rows[0].cells[1].paragraphs[0].text = "Judul Tabel"
    tbl_dt.rows[0].cells[2].paragraphs[0].text = "Halaman"

    d_tabel = [
        ("1", "Tabel 1. Identitas dan Pengendalian Dokumen", "i"),
        ("2", "Tabel 2. Alur Urutan Pembelajaran Modul", "2"),
        ("3", "Tabel 3. Matriks Tujuan Instruksional Khusus (TIK) dan Indikator Pencapaian", "6"),
        ("4", "Tabel 4. Matriks Keselarasan Materi Pokok dan Submateri Pokok", "7"),
        ("5", "Tabel 5. Matriks Penilaian DIF 7 Tugas Pokok Operator SIPELOR", "20")
    ]
    for idx, (no, j, h) in enumerate(d_tabel):
        row = tbl_dt.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = j
        row.cells[2].paragraphs[0].text = h
        row.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    add_h2("Daftar Gambar")
    tbl_dg = doc.add_table(rows=4, cols=3)
    tbl_dg.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_dg.rows[0])
    tbl_dg.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_dg.rows[0].cells[1].paragraphs[0].text = "Judul Gambar"
    tbl_dg.rows[0].cells[2].paragraphs[0].text = "Halaman"

    d_gambar = [
        ("1", "Gambar 1. Topologi Arsitektur Tiga-Lapis SIPELOR BEDAS", "39"),
        ("2", "Gambar 2. Antarmuka Panel Administrasi Desktop (Electron SPA)", "43"),
        ("3", "Gambar 3. Peta Sebaran GIS Sarpras & Kepemudaan (Leaflet CartoDB)", "44")
    ]
    for idx, (no, j, h) in enumerate(d_gambar):
        row = tbl_dg.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = j
        row.cells[2].paragraphs[0].text = h
        row.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    add_h2("Daftar Grafik")
    tbl_gf = doc.add_table(rows=2, cols=3)
    tbl_gf.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_gf.rows[0])
    tbl_gf.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_gf.rows[0].cells[1].paragraphs[0].text = "Judul Grafik"
    tbl_gf.rows[0].cells[2].paragraphs[0].text = "Halaman"
    r_gf = tbl_gf.rows[1]
    style_data_row(r_gf, is_even=False)
    r_gf.cells[0].paragraphs[0].text = "1"
    r_gf.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_gf.cells[1].paragraphs[0].text = "Grafik 1. Distribusi Skor DIF Tugas Jabatan Operator SIPELOR"
    r_gf.cells[2].paragraphs[0].text = "21"
    r_gf.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    add_h2("Daftar Diagram")
    tbl_dia = doc.add_table(rows=3, cols=3)
    tbl_dia.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_dia.rows[0])
    tbl_dia.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_dia.rows[0].cells[1].paragraphs[0].text = "Judul Diagram"
    tbl_dia.rows[0].cells[2].paragraphs[0].text = "Halaman"

    d_diagram = [
        ("1", "Diagram 1. Pohon Keputusan DOE-HDBK-1078-94 Seleksi Pelatihan", "22"),
        ("2", "Diagram 2. Alur Standar Operasional Prosedur Resolusi Bentrok Jadwal (SOP-04)", "29")
    ]
    for idx, (no, j, h) in enumerate(d_diagram):
        row = tbl_dia.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = j
        row.cells[2].paragraphs[0].text = h
        row.cells[2].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    add_h1("E. DAFTAR LAMPIRAN")
    tbl_lamp = doc.add_table(rows=5, cols=4)
    tbl_lamp.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_lamp.rows[0])
    tbl_lamp.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_lamp.rows[0].cells[1].paragraphs[0].text = "Nama / Judul Lampiran"
    tbl_lamp.rows[0].cells[2].paragraphs[0].text = "Keterangan"
    tbl_lamp.rows[0].cells[3].paragraphs[0].text = "Halaman"

    d_lamp = [
        ("1", "Lampiran 1. Form 5 Analisis Tugas Terpilih (T02)", "Format Baku DOE-HDBK", "55"),
        ("2", "Lampiran 2. Format Baku Berita Acara Rekonsiliasi (BA-02)", "Format Administrasi Dinas", "58"),
        ("3", "Lampiran 3. Desain Instruksional & Lembar Kerja Peserta (LK 1–4)", "Perangkat Pembelajaran ASN", "60"),
        ("4", "Lampiran 4. Lembar Pengesahan Pelatihan Resmi DISPORA", "Pengesahan Kepala Dinas", "64")
    ]
    for idx, (no, j, k, h) in enumerate(d_lamp):
        row = tbl_lamp.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = j
        row.cells[2].paragraphs[0].text = k
        row.cells[3].paragraphs[0].text = h
        row.cells[3].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  F. PETUNJUK PENGGUNAAN MODUL
    # ══════════════════════════════════════════════════════════
    add_h1("F. PETUNJUK PENGGUNAAN MODUL")
    
    add_h2("1. Tujuan Penggunaan Modul")
    add_p(
        "Modul ini disusun sebagai panduan belajar mandiri dan rujukan praktis pelatihan kedinasan bagi aparatur "
        "pengelola sarana keolahragaan dan pembinaan kepemudaan. Melalui modul ini, peserta dibimbing untuk "
        "menguasai kerangka regulasi retribusi daerah, metodologi analisis tugas, teknik komunikasi mediasi, "
        "serta kecakapan teknis operasional perangkat lunak SIPELOR BEDAS."
    )

    add_h2("2. Sasaran Pengguna")
    add_bullet("Pranata Komputer dan Operator Layanan Operasional SIPELOR BEDAS.", "a. ")
    add_bullet("Pengelola Sarana dan Prasarana Olahraga (Stadion Si Jalak Harupat, GOR Soreang, Lapangan Tenis, Panahan, dll).", "b. ")
    add_bullet("Petugas Verifikasi Lapangan dan Loket Pembayaran Retribusi Daerah.", "c. ")
    add_bullet("Staf dan Fungsional Analis Kebijakan Bidang Kepemudaan DISPORA Kabupaten Bandung.", "d. ")

    add_h2("3. Petunjuk Mempelajari Materi")
    add_bullet("Pelajari bagian Pendahuluan untuk memahami visi, landasan regulasi, dan peta kompetensi yang harus dicapai.", "1. ")
    add_bullet("Pelajari materi pokok secara berurutan mulai dari MP 1 hingga MP 4 tanpa melompati bab.", "2. ")
    add_bullet("Perhatikan secara saksama tabel analisis DIF, diagram pohon keputusan DOE, dan prosedur 5 langkah Form 5.", "3. ")
    add_bullet("Kerjakan seluruh Latihan / Aktivitas Pembelajaran dan lembar Evaluasi Materi pada setiap akhir bab.", "4. ")
    add_bullet("Praktikkan simulasi navigasi sistem SIPELOR dan penyusunan Berita Acara Rekonsiliasi (BA-02).", "5. ")

    add_h2("4. Urutan Pembelajaran")
    add_p("Proses pembelajaran dirancang mengikuti 4 tahapan andragogi terstruktur:")

    tbl_ur = doc.add_table(rows=5, cols=3)
    tbl_ur.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ur.rows[0])
    tbl_ur.rows[0].cells[0].paragraphs[0].text = "Tahap"
    tbl_ur.rows[0].cells[1].paragraphs[0].text = "Kegiatan Peserta"
    tbl_ur.rows[0].cells[2].paragraphs[0].text = "Hasil yang Diharapkan"

    urutan_data = [
        ("1. Orientasi & Regulasi", "Mempelajari latar belakang, regulasi Perda No. 1/2024, dan arsitektur layanan DISPORA.", "Pemahaman utuh terhadap aturan retribusi dan hak pakai sarpras."),
        ("2. Analisis & Metodologi", "Membedah metodologi DIF, pohon keputusan DOE, dan tahapan kerja kritis Form 5 T02.", "Kemampuan mendeteksi bentrok jadwal dan memetakan prioritas."),
        ("3. Praktik & Simulasi", "Melakukan role-play komunikasi persuasif dan eksekusi reschedule pada sistem SIPELOR.", "Keterampilan operasional admin dan penyusunan BA-02 yang sah."),
        ("4. Evaluasi & Rencana Aksi", "Menyelesaikan evaluasi unjuk kerja dan menyusun rencana aksi pemeliharaan sistem.", "Sertifikasi kompetensi aparatur yang akuntabel dan berintegritas.")
    ]
    for idx, (t, k, h) in enumerate(urutan_data):
        row = tbl_ur.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = t
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = k
        row.cells[2].paragraphs[0].text = h

    add_h2("5. Aktivitas dan Evaluasi")
    add_p(
        "Aktivitas pembelajaran mencakup telaah kasus nyata sengketa jadwal di Stadion Si Jalak Harupat, "
        "latihan negosiasi persuasif dengan pemohon, serta praktik laboratorium komputer verifikasi data Supabase. "
        "Evaluasi dilakukan melalui penilaian kinerja unjuk kerja autentik dan portofolio Berita Acara."
    )

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  G. PENDAHULUAN
    # ══════════════════════════════════════════════════════════
    add_h1("G. PENDAHULUAN")
    
    add_h2("1. Latar Belakang")
    add_p(
        "Sarana dan prasarana keolahragaan merupakan aset strategis daerah yang memegang peranan krusial "
        "dalam memfasilitasi pembinaan prestasi atlet, rekreasi kebugaran masyarakat, serta peningkatan "
        "Pendapatan Asli Daerah (PAD) Kabupaten Bandung. Pengelolaan gelanggang olahraga berstandar internasional "
        "seperti Stadion Si Jalak Harupat (SJH), GOR Indoor Soreang, Lapangan Panahan, Lapangan Menembak, "
        "serta sarpras olahraga pedesaan menghadapi dinamika permintaan pemakaian yang sangat tinggi."
    )
    add_p(
        "Tingginya permintaan tersebut sering kali memicu bentrok atau tumpang tindih jadwal penggunaan "
        "antara permohonan kegiatan protokoler Pemerintah Daerah/KONI dengan jadwal komunitas olahraga umum "
        "yang telah membayar retribusi. Pengelolaan manual masa lalu kerap memicu ketidakpuasan publik, "
        "potensi pungutan liar, dan risiko ketidakpatuhan terhadap Peraturan Daerah Nomor 1 Tahun 2024 tentang "
        "Pajak Daerah dan Retribusi Daerah."
    )
    add_p(
        "Menjawab tantangan tersebut, DISPORA Kabupaten Bandung menghadirkan ekosistem digital SIPELOR BEDAS "
        "(Sistem Informasi Pelayanan Olahraga dan Kepemudaan). Namun demikian, keandalan aplikasi digital "
        "harus didukung oleh kompetensi aparatur operator yang cakap, berintegritas, dan memahami prosedur baku "
        "dalam memitigasi konflik jadwal. Oleh sebab itu, modul pelatihan ini disusun sebagai instrumen transfer "
        "pengetahuan dan standarisasi keterampilan kerja aparatur DISPORA."
    )

    add_h2("2. Deskripsi Singkat")
    add_p(
        "Modul Pengelolaan Sistem Informasi Pelayanan Olahraga dan Kepemudaan (SIPELOR BEDAS) mencakup empat "
        "pokok bahasan komprehensif, yaitu: (1) Dasar Hukum dan Kebijakan Pengelolaan Sarpras Daerah, (2) Analisis "
        "Kebutuhan Diklat Metode DIF dan Pohon Keputusan DOE-HDBK-1078-94, (3) Tata Cara Mitigasi dan Resolusi "
        "Bentrok Jadwal (Form 5: T02), serta (4) Arsitektur Teknologi SIPELOR BEDAS dan Tata Kelola Satu Data Kepemudaan."
    )
    add_p(
        "Pembelajaran memadukan pendekatan yuridis, metodologis, praktis, dan teknologi informasi sehingga "
        "peserta diklat tidak hanya menguasai teori regulasi, tetapi juga mampu mengeksekusi penyelesaian bentrok "
        "secara nyata di sistem aplikasi dengan akuntabel dan tanpa keluhan publik."
    )

    add_h2("3. Tujuan Pembelajaran")
    add_h3("3.1 Tujuan Instruksional Umum (TIU)")
    add_p(
        "Dengan mengacu pada modul pembelajaran ini, peserta pelatihan mampu mengelola pelayanan sarana olahraga, "
        "melaksanakan mitigasi dan resolusi bentrok jadwal secara solutif sesuai SOP-04/DISPORA/2026 dan Perda No. 1/2024, "
        "serta mengoperasikan sistem SIPELOR BEDAS secara efektif, efisien, transparan, dan akuntabel."
    )

    add_h3("3.2 Tujuan Instruksional Khusus (TIK)")
    add_p("Tujuan Instruksional Khusus dirumuskan ke dalam 4 kompetensi terukur:")

    tbl_tik = doc.add_table(rows=5, cols=3)
    tbl_tik.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_tik.rows[0])
    tbl_tik.rows[0].cells[0].paragraphs[0].text = "Kode"
    tbl_tik.rows[0].cells[1].paragraphs[0].text = "Tujuan Instruksional Khusus (TIK)"
    tbl_tik.rows[0].cells[2].paragraphs[0].text = "Indikator Pencapaian"

    tik_rows = [
        ("TIK 1", "Mengenali kerangka hukum, objek retribusi, dan hierarki hak pakai sarpras olahraga daerah.", "Mampu menjelaskan minimal 4 dasar hukum dan mengurutkan prioritas hak pakai tanpa kesalahan."),
        ("TIK 2", "Menganalisis kebutuhan diklat berbasis metode DIF dan pohon keputusan DOE-HDBK-1078-94.", "Mampu menghitung skor DIF 7 tugas jabatan dan membuktikan alasan penetapan tugas kritis T02."),
        ("TIK 3", "Menerapkan prosedur mitigasi, negosiasi persuasif, dan administrasi Berita Acara resolusi bentrok jadwal (Form 5: T02).", "Mampu mendemonstrasikan 5 langkah SOP-04 dan menyusun berkas BA-02 secara lengkap dalam waktu < 60 menit."),
        ("TIK 4", "Mengoperasikan fitur reschedule, verifikasi basis data Supabase, peta GIS spasial, dan Satu Data Kepemudaan pada platform SIPELOR BEDAS.", "Mampu mengeksekusi mutasi jadwal di sistem admin tanpa error double booking dan memvalidasi log audit sistem.")
    ]
    for idx, (k, t, i) in enumerate(tik_rows):
        row = tbl_tik.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = k
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = i

    add_h2("4. Materi Pokok dan Submateri Pokok")
    add_p("Matriks keselarasan kurikulum antara TIK, Materi Pokok, dan Submateri Pokok:")

    tbl_mp = doc.add_table(rows=5, cols=3)
    tbl_mp.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_mp.rows[0])
    tbl_mp.rows[0].cells[0].paragraphs[0].text = "TIK Terkait"
    tbl_mp.rows[0].cells[1].paragraphs[0].text = "Materi Pokok (MP)"
    tbl_mp.rows[0].cells[2].paragraphs[0].text = "Submateri Pokok (SMP)"

    mp_rows = [
        ("TIK 1", "MP 1: Pembahasan Umum & Regulasi Sarpras", "1.1 Latar Belakang Kebijakan Retribusi\n1.2 Dasar Hukum dan Regulasi Acuan\n1.3 Maksud dan Tujuan Pengelolaan Sarpras\n1.4 Objek Retribusi, Tarif, Hak Pakai & Hak Protokoler\n1.5 Penyelenggara Layanan DISPORA Kab. Bandung"),
        ("TIK 2", "MP 2: Analisis Kebutuhan Diklat (DIF & DOE)", "2.1 Konsep Dasar Analisis DIF\n2.2 Kriteria Skala Penilaian Standar 1–5\n2.3 Matriks Penilaian DIF 7 Tugas Pokok Operator\n2.4 Logika Pohon Keputusan DOE-HDBK-1078-94\n2.5 Justifikasi Ilmiah Pemilihan Tugas Kritis T02"),
        ("TIK 3", "MP 3: Prosedur Resolusi Bentrok (Form 5: T02)", "3.1 Profil dan Karakteristik Kritis Tugas T02\n3.2 Lima Tahapan Kerja Operasional (SOP-04)\n3.3 Standar Kinerja, Bahaya Fatalitas & Mitigasi\n3.4 Matriks Pengetahuan, Keterampilan, Sikap (KSA)\n3.5 Prosedur Penerbitan Berita Acara (BA-02)"),
        ("TIK 4", "MP 4: Arsitektur SIPELOR & Satu Data Pemuda", "4.1 Topologi Tiga Lapis (Flutter, Supabase, Electron)\n4.2 Eksekusi Reschedule & Row Locking Transaksional\n4.3 Panel Admin Desktop & Peta Spasial GIS Leaflet\n4.4 Pengelolaan Satu Data Bidang Kepemudaan\n4.5 Keamanan Siber, RASP, dan Audit Trail Imutabel")
    ]
    for idx, (tk, mp, smp) in enumerate(mp_rows):
        row = tbl_mp.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = tk
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = mp
        row.cells[1].paragraphs[0].runs[0].bold = True
        row.cells[2].paragraphs[0].text = smp

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  H. MATERI PEMBELAJARAN
    # ══════════════════════════════════════════════════════════
    add_h1("H. MATERI PEMBELAJARAN")

    # ──────────────────────────────────────────────────────────
    #  BAB I. MATERI POKOK 1
    # ──────────────────────────────────────────────────────────
    add_h1("BAB I. MATERI POKOK 1 – PEMBAHASAN UMUM DAN KERANGKA REGULASI SARPRAS DAERAH")
    
    add_h2("1.1 Latar Belakang")
    add_p(
        "Penyelenggaraan pelayanan sarana dan prasarana olahraga di Kabupaten Bandung merupakan bagian dari "
        "fungsi pelayanan publik urusan pemerintahan wajib non-pelayanan dasar di bidang kepemudaan dan olahraga. "
        "Dengan aset gelanggang olahraga kelas dunia seperti Stadion Si Jalak Harupat, tuntutan pemanfaatan "
        "tidak hanya datang dari agenda pembinaan olahraga prestasi (Porda/PON/KONI) dan klub profesional, "
        "tetapi juga dari masyarakat umum dan korporasi swasta. Pemanfaatan fasilitas milik daerah tersebut "
        "wajib dipungut retribusi jasa usaha sebagai sumber pendapatan daerah yang sah."
    )

    add_h2("1.2 Dasar Hukum")
    add_bullet("Undang-Undang RI Nomor 11 Tahun 2022 tentang Keolahragaan.", "a. ")
    add_bullet("Undang-Undang RI Nomor 40 Tahun 2009 tentang Kepemudaan.", "b. ")
    add_bullet("Peraturan Presiden RI Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik (SPBE).", "c. ")
    add_bullet("Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah.", "d. ")
    add_bullet("Standar Operasional Prosedur DISPORA Kabupaten Bandung Nomor SOP-04/DISPORA/2026 tentang Tata Cara Penyesuaian Jadwal Penggunaan Fasilitas Olahraga Daerah.", "e. ")

    add_h2("1.3 Maksud dan Tujuan")
    add_h3("1.3.1 Maksud")
    add_p("Memberikan landasan operasional dan kepastian hukum bagi aparatur dalam mengelola jadwal pemanfaatan fasilitas dan retribusi daerah.")
    add_h3("1.3.2 Tujuan")
    add_bullet("Mencegah terjadinya bentrok jadwal ganda antar pemohon.", "1. ")
    add_bullet("Menjamin transparansi setoran retribusi daerah ke Kasda Pemkab Bandung.", "2. ")
    add_bullet("Mewujudkan pelayanan prima yang responsif, berkeadilan, dan bebas korupsi/gratifikasi.", "3. ")

    add_h2("1.4 Objek Retribusi, Bentuk Belanja, Hak Pakai dan Besaran Tarif")
    add_p(
        "Berdasarkan Perda Kabupaten Bandung No. 1 Tahun 2024, objek retribusi pemakaian kekayaan daerah "
        "meliputi Stadion Utama Si Jalak Harupat, Lapangan Latih A/B/C, GOR Indoor Soreang, Lapangan Tenis, "
        "Lapangan Panahan, serta gedung olahraga kecamatan. Seluruh pembayaran wajib menggunakan kanal non-tunai "
        "(QRIS Dinamis, Virtual Account Bank BJB, atau Transfer Kasda)."
    )
    add_p(
        "Hak Pakai Acara Kedinasan Protokoler (Bupati/Forkopimda/KONI) memiliki status prioritas diskresi "
        "pemerintah daerah, namun wajib diimbangi dengan kewajiban memberikan fasilitas pengganti (rescheduling "
        "atau upgrade venue) bagi penyewa umum yang telah memegang e-tiket resmi."
    )

    add_h2("1.5 Penyelenggara Bantuan dan Pelayanan")
    add_p(
        "Penyelenggara layanan adalah Dinas Pemuda dan Olahraga Kabupaten Bandung yang dikoordinasikan oleh "
        "Bidang Sarana dan Prasarana Olahraga serta didukung oleh Operator Layanan Operasional dan Pranata Komputer "
        "yang bertugas memverifikasi pesanan di panel administrasi SIPELOR BEDAS."
    )

    add_h2("Rangkuman Materi")
    add_p(
        "Pengelolaan sarana olahraga daerah berlandaskan pada Perda Kab. Bandung No. 1/2024 dan SOP-04. "
        "Aparatur wajib menegakkan kepatuhan hukum dan transparansi retribusi. Apabila terjadi jadwal mendesak "
        "kedinasan, penyewa umum berhak mendapatkan solusi win-win dan perlakuan yang adil tanpa kerugian finansial."
    )

    add_h2("Latihan / Aktivitas Pembelajaran")
    add_p(
        "Diskusikan dalam kelompok: Mengapa surat permohonan dinas tanpa tanda tangan pimpinan tidak dapat dijadikan "
        "alasan membatalkan booking masyarakat yang telah membayar lunas via QRIS SIPELOR?"
    )

    add_h2("Evaluasi Materi")
    tbl_ev1 = doc.add_table(rows=3, cols=3)
    tbl_ev1.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ev1.rows[0])
    tbl_ev1.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_ev1.rows[0].cells[1].paragraphs[0].text = "Pertanyaan / Tugas"
    tbl_ev1.rows[0].cells[2].paragraphs[0].text = "Kriteria Jawaban / Indikator"

    ev1_data = [
        ("1", "Sebutkan minimal 3 regulasi utama yang mendasari penarikan retribusi dan tata kelola sarpras olahraga di Kabupaten Bandung!", "Mampu menyebutkan UU No. 11/2022, Perda No. 1/2024, dan SOP-04/DISPORA/2026 secara tepat."),
        ("2", "Bagaimana hierarki perlakuan terhadap pemohon umum berbayar jika lapangan Si Jalak Harupat mendadak digunakan acara protokoler Bupati?", "Mampu menguraikan prosedur notifikasi segera, tawaran slot setara/kompensasi lampu gratis, dan penerbitan BA-02 tanpa pungutan tambahan.")
    ]
    for idx, (no, t, k) in enumerate(ev1_data):
        row = tbl_ev1.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ──────────────────────────────────────────────────────────
    #  BAB II. MATERI POKOK 2
    # ──────────────────────────────────────────────────────────
    add_h1("BAB II. MATERI POKOK 2 – ANALISIS KEBUTUHAN DIKLAT (DIF & POHON KEPUTUSAN DOE-HDBK-1078-94)")
    
    add_h2("2.1 Konsep Dasar Analisis DIF")
    add_p(
        "Analisis Kebutuhan Diklat merupakan tahapan awal yang menentukan efektivitas penganggaran pelatihan aparatur. "
        "Metode DIF (Difficulty, Importance, Frequency) yang diadopsi dari DOE-HDBK-1078-94 menjamin objektivitas "
        "pemilihan materi diklat dengan menguji tiga indikator:"
    )
    add_bullet("Difficulty (D): Tingkat kesulitan pelaksanaan tugas (kognitif, afektif, dan teknis).", "1. ")
    add_bullet("Importance (I): Dampak fatalitas terhadap layanan, citra dinas, hukum, dan PAD jika tugas gagal.", "2. ")
    add_bullet("Frequency (F): Seberapa sering tugas tersebut dihadapi dalam periode kerja operasional.", "3. ")

    add_h2("2.2 Kriteria Skala Penilaian Standar Likert 1–5")
    add_p("Penilaian menggunakan skala 1 (sangat rendah) sampai dengan 5 (sangat tinggi) dengan rubrik definitif.")

    add_h2("2.3 Matriks Penilaian DIF 7 Tugas Pokok Operator")
    add_p("Hasil skoring komprehensif terhadap 7 tugas operasional pengelola SIPELOR BEDAS:")

    tbl_dif_m = doc.add_table(rows=8, cols=7)
    tbl_dif_m.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_dif_m.rows[0])
    tbl_dif_m.rows[0].cells[0].paragraphs[0].text = "Kode"
    tbl_dif_m.rows[0].cells[1].paragraphs[0].text = "Nama Tugas Jabatan"
    tbl_dif_m.rows[0].cells[2].paragraphs[0].text = "D"
    tbl_dif_m.rows[0].cells[3].paragraphs[0].text = "I"
    tbl_dif_m.rows[0].cells[4].paragraphs[0].text = "F"
    tbl_dif_m.rows[0].cells[5].paragraphs[0].text = "Skor (D×I×F)"
    tbl_dif_m.rows[0].cells[6].paragraphs[0].text = "Bentuk Intervensi"

    m_dif = [
        ("T01", "Verifikasi Berkas Pemesanan Lapangan", "2", "4", "5", "40", "Job Aid / Formulir"),
        ("T02", "Mitigasi & Resolusi Bentrok Jadwal Lapangan", "5", "5", "4", "100", "DIKLAT TEKNIS UTAMA"),
        ("T03", "Validasi Pembayaran Retribusi & Billing", "3", "5", "4", "60", "Job Aid / OJT"),
        ("T04", "Pelayanan Check-in Pengguna via QR Code", "2", "3", "5", "30", "On the Job Training"),
        ("T05", "Rekonsiliasi Kas Retribusi Mingguan", "3", "4", "3", "36", "On the Job Training"),
        ("T06", "Penanganan Pengaduan Kerusakan Fasilitas", "3", "4", "3", "36", "Job Aid / SOP"),
        ("T07", "Pemutakhiran Kondisi Sarpras Olahraga", "2", "4", "2", "16", "Job Aid / Petunjuk")
    ]
    for idx, r in enumerate(m_dif):
        row = tbl_dif_m.rows[idx + 1]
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

    add_h2("2.4 Penerapan Logika Pohon Keputusan DOE-HDBK-1078-94")
    add_p(
        "Tugas T02 dievaluasi melalui diagram pohon keputusan: Apakah konsekuensi kesalahan tinggi? (Ya, I=5). "
        "Apakah tugas sulit dipelajari hanya dari buku petunjuk? (Ya, D=5 membutuhkan negosiasi dan simulasi). "
        "Apakah sering terjadi? (Ya, F=4 terjadi mingguan). Maka kesimpulannya: WAJIB DIKLAT FORMAL."
    )

    add_h2("2.5 Justifikasi Ilmiah Penetapan Tugas Kritis T02")
    add_p(
        "Skor DIF Tugas T02 mencapai nilai 100 (tertinggi mutlak). Hal ini membuktikan secara ilmiah bahwa "
        "pelatihan penanganan bentrok jadwal merupakan kebutuhan paling mendesak dan berdampak paling nyata "
        "terhadap keberhasilan transformasi digital DISPORA Kabupaten Bandung."
    )

    add_h2("Rangkuman Materi")
    add_p(
        "Metode DIF dan Pohon Keputusan DOE-HDBK-1078-94 membuktikan bahwa tugas T02 (mitigasi bentrok jadwal) "
        "adalah tugas kritis prioritas nomor satu yang wajib diintervensi melalui diklat terstruktur."
    )

    add_h2("Latihan / Aktivitas Pembelajaran")
    add_p(
        "Lakukan telaah skoring: Mengapa tugas T04 (Check-in QR Code) dengan frekuensi sangat tinggi (F=5) tidak "
        "direkomendasikan sebagai materi diklat utama, melainkan cukup On the Job Training (OJT)?"
    )

    add_h2("Evaluasi Materi")
    tbl_ev2 = doc.add_table(rows=3, cols=3)
    tbl_ev2.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ev2.rows[0])
    tbl_ev2.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_ev2.rows[0].cells[1].paragraphs[0].text = "Pertanyaan / Tugas"
    tbl_ev2.rows[0].cells[2].paragraphs[0].text = "Kriteria Jawaban / Indikator"

    ev2_data = [
        ("1", "Jelaskan rumus perhitungan skor total DIF dan arti dari masing-masing variabelnya!", "Menjelaskan formula Total = D x I x F serta definisi Difficulty, Importance, dan Frequency secara akurat."),
        ("2", "Uraikan alur logika pohon keputusan DOE-HDBK-1078-94 hingga menghasilkan keputusan 'Formal Training' untuk tugas T02!", "Mampu memetakan 3 gerbang keputusan (Importance, Difficulty, Frequency) yang seluruhnya bernilai 'YA'.")
    ]
    for idx, (no, t, k) in enumerate(ev2_data):
        row = tbl_ev2.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ──────────────────────────────────────────────────────────
    #  BAB III. MATERI POKOK 3
    # ──────────────────────────────────────────────────────────
    add_h1("BAB III. MATERI POKOK 3 – TATA CARA MITIGASI DAN RESOLUSI BENTROK JADWAL (FORM 5: T02)")
    
    add_h2("3.1 Profil dan Karakteristik Kritis Tugas T02")
    add_p(
        "Form 5 merupakan instrumen analisis tugas terpilih (Selected Task Analysis) yang menguraikan prosedur "
        "tindakan operator saat menghadapi bentrok jadwal agar memiliki standar mutu dan durasi yang jelas."
    )

    add_h2("3.2 Lima Tahapan Kerja Operasional (SOP-04)")
    add_bullet("Memantau kalender booking harian di dashboard admin, mengidentifikasi slot overlap, dan mengelompokkan jenis pemohon.", "Tahap 1: Deteksi Dini & Identifikasi Konflik → ")
    add_bullet("Menguji keabsahan surat perintah kedinasan dan status pembayaran retribusi pihak penyewa umum.", "Tahap 2: Analisis Hierarki & Regulasi Acuan → ")
    add_bullet("Menghubungi penanggung jawab dalam waktu < 2 jam, menyampaikan permohonan maaf resmi, dan menawarkan minimal 2 opsi solusi.", "Tahap 3: Komunikasi & Negosiasi Persuasif → ")
    add_bullet("Mengeksekusi menu 'Reschedule' di SIPELOR Admin, memindahkan slot tanggal/jam, dan mengirimkan QR code baru.", "Tahap 4: Eksekusi Penyesuaian Jadwal Sistem → ")
    add_bullet("Menandatangani Berita Acara Rekonsiliasi (BA-02), mengunggah ke arsip sistem, dan mencatat audit log.", "Tahap 5: Administrasi Berita Acara & Pelaporan → ")

    add_h2("3.3 Standar Kinerja, Bahaya Fatalitas, dan Tindakan Mitigasi")
    add_bullet("Waktu resolusi maksimal 60 menit sejak bentrok teridentifikasi.", "• Standar Waktu: ")
    add_bullet("Tingkat kepuasan dan kesepakatan pemohon minimal 90% tanpa komplain publik ke media sosial.", "• Standar Kualitas: ")
    add_bullet("Pembatalan sepihak tanpa musyawarah yang berpotensi memicu gugatan hukum dan pencemaran nama baik Pemkab Bandung.", "• Bahaya Fatalitas: ")
    add_bullet("Selalu mengedepankan etika pelayanan prima, musyawarah santun, dan kompensasi fasilitas setara.", "• Tindakan Mitigasi: ")

    add_h2("3.4 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA)")
    add_bullet("Perda No. 1/2024, klausul force majeure, hierarki protokoler, struktur basis data Supabase.", "a. Knowledge (Pengetahuan): ")
    add_bullet("Teknik negosiasi de-eskalasi emosi, komunikasi persuasif, navigasi panel admin, pembuatan berita acara.", "b. Skill (Keterampilan): ")
    add_bullet("Empatik, sabar, solutif, adil, tegas, tidak memihak, dan anti-gratifikasi.", "c. Attitude (Sikap Kerja): ")

    add_h2("3.5 Prosedur Penerbitan Berita Acara Rekonsiliasi (BA-02)")
    add_p(
        "Setiap pergeseran jadwal wajib dituangkan ke dalam Berita Acara Rekonsiliasi Jadwal (Format BA-02). "
        "Dokumen ini memuat nomor berkas, identitas kedua pihak, kompensasi yang disepakati, tanda tangan operator, "
        "penyewa, dan diketahui oleh Kepala Bidang Sarana dan Prasarana Olahraga."
    )

    add_h2("Rangkuman Materi")
    add_p(
        "Pelaksanaan Tugas T02 menuntut ketelitian dalam 5 langkah berurutan (Deteksi, Analisis, Negosiasi, Eksekusi, "
        "dan Berita Acara). Keberhasilan diukur dari kecepatan respons (< 60 menit) dan kepatuhan administrasi BA-02."
    )

    add_h2("Latihan / Aktivitas Pembelajaran")
    add_p(
        "Praktik Role-Play Berpasangan: Satu peserta berperan sebagai Operator SIPELOR dan satu peserta berperan sebagai "
        "Ketua Komunitas Futsal yang memprotes jadwalnya digeser akibat pertandingan uji coba Persikab. Lakukan negosiasi "
        "hingga tercapai kesepakatan win-win!"
    )

    add_h2("Evaluasi Materi")
    tbl_ev3 = doc.add_table(rows=3, cols=3)
    tbl_ev3.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ev3.rows[0])
    tbl_ev3.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_ev3.rows[0].cells[1].paragraphs[0].text = "Pertanyaan / Tugas"
    tbl_ev3.rows[0].cells[2].paragraphs[0].text = "Kriteria Jawaban / Indikator"

    ev3_data = [
        ("1", "Uraikan 5 tahapan operasional SOP-04 dalam menyelesaikan bentrok jadwal pemakaian sarana!", "Mampu mengurutkan: (1) Deteksi dini, (2) Analisis regulasi, (3) Negosiasi persuasif, (4) Eksekusi sistem, (5) Administrasi BA-02."),
        ("2", "Informasi apa saja yang wajib tercantum dalam Berita Acara Rekonsiliasi Jadwal (Format BA-02)?", "Mampu menyebutkan identitas para pihak, tanggal/jam lama dan baru, bentuk kompensasi, tanda tangan operator, penyewa, dan persetujuan Kabid Sarpras.")
    ]
    for idx, (no, t, k) in enumerate(ev3_data):
        row = tbl_ev3.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ──────────────────────────────────────────────────────────
    #  BAB IV. MATERI POKOK 4
    # ──────────────────────────────────────────────────────────
    add_h1("BAB IV. MATERI POKOK 4 – ARSITEKTUR TEKNOLOGI SIPELOR BEDAS DAN SATU DATA KEPEMUDAAN")
    
    add_h2("4.1 Topologi Sistem Tiga Lapis (Flutter, Supabase, Electron)")
    add_p(
        "Platform SIPELOR BEDAS dibangun di atas arsitektur Tiga Lapis (Three-Tier Enterprise Cloud):"
    )
    add_bullet("Aplikasi Mobile (Flutter Android/iOS) untuk penyewa umum, atlet, dan wasit; serta Panel Admin Desktop/Web (Electron SPA) untuk aparatur dinas.", "1. Presentation Tier (Frontend): ")
    add_bullet("Supabase API, Microservices Node.js, WhatsApp Notification Gateway, dan QR Verification Engine.", "2. Application / Logic Tier: ")
    add_bullet("PostgreSQL Database berkinerja tinggi, Supabase Auth dengan GoTrue, dan Row Level Security (RLS) terisolasi per role.", "3. Data Tier (Cloud Database): ")

    add_h2("4.2 Prosedur Eksekusi Reschedule & Pencegahan Double Booking Atomik")
    add_p(
        "Untuk mencegah race condition saat ribuan pemohon mengakses sistem, SIPELOR BEDAS menerapkan "
        "PostgreSQL Stored Procedure dengan mekanisme row-locking transaksional (SELECT ... FOR UPDATE). "
        "Prosedur ini mengunci slot jadwal secara atomik sehingga mustahil terjadi pesanan ganda pada detik yang sama."
    )

    add_h2("4.3 Panel Administrasi Desktop dan Integrasi Peta Spasial GIS Leaflet")
    add_p(
        "Panel Admin Desktop dibangun dengan Electron dan mengintegrasikan perpustakaan GIS Leaflet.js. "
        "Untuk menjamin keandalan dan kecepatan tinggi, basemap menggunakan CartoDB Voyager sebagai peta jalan "
        "utama bebas blokir, CartoDB Positron untuk peta terang rekapitulasi, dan Esri World Imagery untuk citra "
        "satelit gelanggang olahraga."
    )

    add_h2("4.4 Pengelolaan Satu Data Bidang Kepemudaan Daerah")
    add_p(
        "Selain sarana olahraga, sistem mengintegrasikan modul Satu Data Kepemudaan yang memetakan:"
    )
    add_bullet("Organisasi Kemasyarakatan Pemuda (OKP) dan Karang Taruna se-Kabupaten Bandung.", "• ")
    add_bullet("Database Pemuda Pelopor dan Inovator Muda penerima penghargaan.", "• ")
    add_bullet("Wirausaha Muda Binaan (BEDAS Preneur) lengkap dengan sebaran spasial koordinat usaha.", "• ")

    add_h2("4.5 Tata Kelola Keamanan Siber, RASP, dan Audit Trail")
    add_bullet("Perlindungan anti-dekompilasi, deteksi root/jailbreak, dan SSL Certificate Pinning.", "• RASP & Anti-Tampering: ")
    add_bullet("Setiap mutasi jadwal, pembatalan, dan verifikasi billing tercatat secara permanen di tabel audit_logs dengan identitas operator, alamat IP, timestamp, dan payload data.", "• Audit Trail Imutabel: ")

    add_h2("Rangkuman Materi")
    add_p(
        "Keandalan SIPELOR BEDAS ditopang oleh teknologi modern (Flutter, Supabase PostgreSQL, Electron, Leaflet GIS). "
        "Sistem menjamin integritas data transaksi melalui row-locking dan keamanan audit trail imutabel."
    )

    add_h2("Latihan / Aktivitas Pembelajaran")
    add_p(
        "Buka menu GIS Peta Sebaran pada Admin SIPELOR. Lakukan filter sebaran sarpras olahraga dan wirausaha muda "
        "(BEDAS Preneur) di wilayah Kecamatan Soreang dan Banjaran, kemudian switch layer ke citra satelit Esri!"
    )

    add_h2("Evaluasi Materi")
    tbl_ev4 = doc.add_table(rows=3, cols=3)
    tbl_ev4.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ev4.rows[0])
    tbl_ev4.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_ev4.rows[0].cells[1].paragraphs[0].text = "Pertanyaan / Tugas"
    tbl_ev4.rows[0].cells[2].paragraphs[0].text = "Kriteria Jawaban / Indikator"

    ev4_data = [
        ("1", "Bagaimana basis data PostgreSQL Supabase pada SIPELOR mencegah terjadinya double booking?", "Mampu menjelaskan fungsi Stored Procedure transaksi atomik dan mekanisme row locking SELECT FOR UPDATE."),
        ("2", "Sebutkan 3 jenis peta yang disediakan pada layer switcher Leaflet GIS SIPELOR beserta fungsinya!", "Menyebutkan CartoDB Voyager (peta jalan berwarna), CartoDB Positron (peta terang minimalis), dan Esri World Imagery (citra satelit resolusi tinggi).")
    ]
    for idx, (no, t, k) in enumerate(ev4_data):
        row = tbl_ev4.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  I. EVALUASI PEMBELAJARAN
    # ══════════════════════════════════════════════════════════
    add_h1("I. EVALUASI PEMBELAJARAN")
    add_p(
        "Evaluasi pembelajaran dirancang untuk mengukur ketercapaian kompetensi peserta (TIK 1 sampai TIK 4) "
        "secara autentik. Evaluasi tidak menggunakan kuis pilihan ganda hafalan, melainkan kombinasi penilaian "
        "pemahaman regulasi, simulasi studi kasus resolusi bentrok, unjuk kerja sistem di laboratorium, dan "
        "kualitas penyusunan Berita Acara Rekonsiliasi (BA-02)."
    )

    add_h2("Instrumen Evaluasi")
    tbl_ev_p = doc.add_table(rows=5, cols=4)
    tbl_ev_p.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ev_p.rows[0])
    tbl_ev_p.rows[0].cells[0].paragraphs[0].text = "Kompetensi / TIK"
    tbl_ev_p.rows[0].cells[1].paragraphs[0].text = "Bentuk Evaluasi"
    tbl_ev_p.rows[0].cells[2].paragraphs[0].text = "Indikator Keberhasilan"
    tbl_ev_p.rows[0].cells[3].paragraphs[0].text = "Bobot"

    ev_p_data = [
        ("TIK 1: Regulasi Sarpras", "Studi Kasus Tertulis", "Ketepatan mengidentifikasi klausul Perda No. 1/2024 dan hak pakai sarana.", "20%"),
        ("TIK 2: Analisis DIF & DOE", "Tugas Analisis Metodologi", "Ketepatan menghitung skoring DIF dan memetakan pohon keputusan.", "20%"),
        ("TIK 3: Prosedur Form 5 T02", "Simulasi Praktik (Role-Play)", "Keterampilan komunikasi persuasif dan penyusunan berkas BA-02 valid.", "30%"),
        ("TIK 4: Operasional SIPELOR", "Praktik Laboratorium Komputer", "Kecepatan eksekusi reschedule di admin panel dan validasi audit log.", "30%")
    ]
    for idx, (tk, b, i, w) in enumerate(ev_p_data):
        row = tbl_ev_p.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = tk
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = b
        row.cells[2].paragraphs[0].text = i
        row.cells[3].paragraphs[0].text = w
        row.cells[3].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[3].paragraphs[0].runs[0].bold = True

    add_h2("Kriteria Ketuntasan")
    add_bullet("Nilai Akhir = (Skor TIK 1 x 20%) + (Skor TIK 2 x 20%) + (Skor TIK 3 x 30%) + (Skor TIK 4 x 30%).", "• Rumus Penilaian: ")
    add_bullet("Nilai minimal 75,00 (Kategori 'Memenuhi Standar Kompetensi / Kompeten').", "• Standar Kelulusan (Passing Grade): ")
    add_bullet("Peserta yang memperoleh nilai di bawah 75,00 wajib mengikuti bimbingan klinik praktik simulasi ulang hingga dinyatakan kompeten.", "• Remedial: ")

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  J. PENUTUP
    # ══════════════════════════════════════════════════════════
    add_h1("J. PENUTUP")
    add_p(
        "Penyusunan Modul Pembelajaran / Pelatihan 'Pengelolaan Sistem Informasi Pelayanan Olahraga dan Kepemudaan "
        "(SIPELOR BEDAS)' ini merupakan langkah nyata dalam mewujudkan transformasi birokrasi berkelas dunia "
        "di lingkungan Pemerintah Kabupaten Bandung. Melalui keterpaduan antara regulasi yang kuat, analisis ilmiah "
        "kebutuhan diklat (DIF & DOE-HDBK), prosedur mitigasi sengketa jadwal (Form 5), serta arsitektur teknologi informasi "
        "yang aman dan handal, aparatur DISPORA diharapkan mampu memberikan pelayanan publik terbaik bagi masyarakat."
    )
    add_p(
        "Modul ini diharapkan tidak hanya berhenti sebagai bahan bacaan dalam pelatihan, namun menjadi pedoman "
        "operasional harian di loket pelayanan, gelanggang olahraga, dan ruang kendali data demi terwujudnya Kabupaten "
        "Bandung yang Bangkit, Edukatif, Dinamis, Agamis, dan Sejahtera (BEDAS)."
    )

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  K. DAFTAR PUSTAKA
    # ══════════════════════════════════════════════════════════
    add_h1("K. DAFTAR PUSTAKA")
    
    tbl_dp = doc.add_table(rows=8, cols=3)
    tbl_dp.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_dp.rows[0])
    tbl_dp.rows[0].cells[0].paragraphs[0].text = "No."
    tbl_dp.rows[0].cells[1].paragraphs[0].text = "Jenis Sumber"
    tbl_dp.rows[0].cells[2].paragraphs[0].text = "Identitas Referensi"

    dp_data = [
        ("1", "Peraturan Perundang-undangan", "Pemerintah Republik Indonesia. (2022). Undang-Undang RI Nomor 11 Tahun 2022 tentang Keolahragaan. Jakarta: Lembaran Negara RI."),
        ("2", "Peraturan Perundang-undangan", "Pemerintah Republik Indonesia. (2009). Undang-Undang RI Nomor 40 Tahun 2009 tentang Kepemudaan. Jakarta: Lembaran Negara RI."),
        ("3", "Peraturan Perundang-undangan", "Pemerintah Republik Indonesia. (2018). Peraturan Presiden Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik. Jakarta: Lembaran Negara RI."),
        ("4", "Peraturan Daerah", "Pemerintah Kabupaten Bandung. (2024). Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah. Soreang: Lembaran Daerah Kab. Bandung."),
        ("5", "Pedoman Teknis Kedinasan", "Dinas Pemuda dan Olahraga Kabupaten Bandung. (2026). Standar Operasional Prosedur Penyesuaian Jadwal Penggunaan Sarana Olahraga Daerah (SOP-04/DISPORA/2026). Soreang: Pemkab Bandung."),
        ("6", "Pedoman Teknis Internasional", "Departemen Energi Amerika Serikat (DOE). (1994). DOE-HDBK-1078-94: A Systematic Approach to Training - Training Program Handbook. Washington, D.C.: U.S. Department of Energy."),
        ("7", "Buku / Pedoman Pelatihan ASN", "Lembaga Administrasi Negara Republik Indonesia (LAN RI). (2021). Pedoman Penyusunan Kurikulum dan Modul Pelatihan Teknis Aparatur Sipil Negara. Jakarta: LAN RI.")
    ]
    for idx, (no, js, idr) in enumerate(dp_data):
        row = tbl_dp.rows[idx + 1]
        style_data_row(row, is_even=(idx % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = js
        row.cells[1].paragraphs[0].runs[0].bold = True
        row.cells[2].paragraphs[0].text = idr

    doc.add_page_break()

    # ══════════════════════════════════════════════════════════
    #  L. LAMPIRAN
    # ══════════════════════════════════════════════════════════
    add_h1("L. LAMPIRAN")
    
    add_h2("Lampiran 1. Form 5 Analisis Tugas Terpilih (T02)")
    add_p("LEMBAR ANALISIS TUGAS TERPILIH (SELECTED TASK ANALYSIS - FORM 5)")
    add_bullet("T02 — Mitigasi, Negosiasi, dan Resolusi Bentrok Jadwal Pemanfaatan Fasilitas Olahraga Daerah.", "Nama Tugas: ")
    add_bullet("Operator Layanan Operasional / Pranata Komputer / Pengelola Sarpras.", "Jabatan: ")
    add_bullet("Dinas Pemuda dan Olahraga Kabupaten Bandung.", "Unit Kerja: ")
    add_bullet("Mengatasi tumpang tindih jadwal penggunaan gelanggang olahraga antara agenda kedinasan Pemkab/KONI dengan penyewa umum berbayar secara adil, cepat, dan sesuai SOP-04/DISPORA/2026.", "Tujuan Pelaksanaan Tugas: ")
    add_bullet("Komputer desktop/laptop, koneksi internet, akun Admin SIPELOR BEDAS, printer, stempel dinas, lembar verifikasi transfer Kasda.", "Sarana & Prasarana: ")
    add_bullet("Waktu resolusi maksimal 60 menit sejak terdeteksi; tingkat kepuasan pemohon minimal 90%; 100% mutasi terdokumentasi dalam Berita Acara (BA-02) dan log audit sistem.", "Standar Mutu & Waktu: ")

    add_h2("Lampiran 2. Format Baku Berita Acara Rekonsiliasi Jadwal (Format BA-02)")
    add_p("PEMERINTAH KABUPATEN BANDUNG\nDINAS PEMUDA DAN OLAHRAGA\nKompleks Stadion Si Jalak Harupat, Soreang - Bandung 40915")
    add_p("BERITA ACARA REKONSILIASI PENYESUAIAN JADWAL LAPANGAN\nNomor: 005 / BA-02 / DISPORA / 2026")
    add_p(
        "Pada hari ini, .................. tanggal ...... bulan ..................... tahun 2026, bertempat di Kantor Dinas Pemuda "
        "dan Olahraga Kabupaten Bandung, kami yang bertanda tangan di bawah ini:\n"
        "1. Nama : RAMA AGIMULIA, S.Kom.\n"
        "   Jabatan : Operator Layanan Operasional SIPELOR BEDAS\n"
        "   Selanjutnya disebut PIHAK PERTAMA (Pengelola Sarana DISPORA).\n\n"
        "2. Nama : ........................................................\n"
        "   Instansi/Komunitas : ........................................................\n"
        "   Nomor Booking : ........................................................\n"
        "   Selanjutnya disebut PIHAK KEDUA (Pemohon Pengguna Lapangan).\n\n"
        "Menyatakan telah bermusyawarah dan bersepakat melakukan penyesuaian jadwal penggunaan fasilitas sarana olahraga "
        "sebagai berikut:\n"
        "- Fasilitas : ........................................................\n"
        "- Jadwal Semula : ........................................................\n"
        "- Jadwal Penyesuaian : ........................................................\n"
        "- Kompensasi Layanan : Bebas biaya operasional lampu penerangan / fasilitas setara.\n\n"
        "Demikian Berita Acara ini dibuat dengan sebenarnya dalam rangkap 2 (dua) untuk dipergunakan sebagaimana mestinya."
    )

    tbl_ttd_ba = doc.add_table(rows=2, cols=3)
    tbl_ttd_ba.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_ttd_ba.rows[0])
    tbl_ttd_ba.rows[0].cells[0].paragraphs[0].text = "PIHAK PERTAMA (Operator)"
    tbl_ttd_ba.rows[0].cells[1].paragraphs[0].text = "PIHAK KEDUA (Pemohon)"
    tbl_ttd_ba.rows[0].cells[2].paragraphs[0].text = "MENGETAHUI (Kabid Sarpras)"
    r_ba = tbl_ttd_ba.rows[1]
    style_data_row(r_ba, is_even=False)
    r_ba.cells[0].paragraphs[0].text = "\n\n\n\nRAMA AGIMULIA, S.Kom.\nNIP. DISPORA"
    r_ba.cells[1].paragraphs[0].text = "\n\n\n\n(............................................)\nPenanggung Jawab"
    r_ba.cells[2].paragraphs[0].text = "\n\n\n\n(............................................)\nNIP."

    add_h2("Lampiran 3. Desain Instruksional & Lembar Kerja Peserta (LK 1–4)")
    add_bullet("LK 1: Analisis Instruksional Hirarkis (Kompetensi Umum menuju 4 Sub-Kompetensi Khusus).", "• ")
    add_bullet("LK 2: Perumusan Indikator Hasil Belajar (IHB 1–4) Format ABCD (Audience, Behavior, Condition, Degree).", "• ")
    add_bullet("LK 3: Matriks Kurikulum Materi Pokok (MP 1–4) dan Submateri Pokok (SMP 1.1–4.5).", "• ")
    add_bullet("LK 4: Skenario Pembelajaran 2 Hari (Total 16 Jam Pelajaran @ 45 menit) Teori, Role-Play & Lab Komputer.", "• ")

    add_h2("Lampiran 4. Lembar Pengesahan Pelatihan Resmi DISPORA Kabupaten Bandung")
    p_sah_mod = doc.add_paragraph()
    p_sah_mod.paragraph_format.space_before = Pt(12)
    p_sah_mod.add_run("LEMBAR PENGESAHAN DOKUMEN MODUL PELATIHAN KEDINASAN\n").bold = True
    p_sah_mod.add_run("Nomor Dokumen: 800.1.2 / MODUL-SIPELOR / DISPORA / 2026\n\n").italic = True

    tbl_sah_resmi = doc.add_table(rows=2, cols=3)
    tbl_sah_resmi.alignment = WD_TABLE_ALIGNMENT.CENTER
    style_header_row(tbl_sah_resmi.rows[0])
    tbl_sah_resmi.rows[0].cells[0].paragraphs[0].text = "Disusun Oleh:"
    tbl_sah_resmi.rows[0].cells[1].paragraphs[0].text = "Diverifikasi Oleh:"
    tbl_sah_resmi.rows[0].cells[2].paragraphs[0].text = "Disetujui & Disahkan Oleh:"

    r_sr = tbl_sah_resmi.rows[1]
    style_data_row(r_sr, is_even=False)
    r_sr.cells[0].paragraphs[0].text = "Tim Pengembang Teknis SIPELOR\n\n\n\nRAMA AGIMULIA, S.Kom.\nPranata Komputer / Operator"
    r_sr.cells[1].paragraphs[0].text = "Kepala Bidang Sarana & Prasarana\n\n\n\n(___________________________)\nNIP."
    r_sr.cells[2].paragraphs[0].text = "Kepala Dinas Pemuda dan Olahraga\n\n\n\nH. ERWIN RINALDI, S.Sos., M.Si.\nPembina Utama Muda, IV/c\nNIP. 19700512 199603 1 004"

    # Simpan file DOCX
    out_path = os.path.abspath("docs/MODUL_PELATIHAN_SIPELOR_BEDAS_STANDAR_BKPSDM_LAN.docx")
    doc.save(out_path)
    print(f"✅ Dokumen Master Standar Rutilahu Berhasil Dibuat: {out_path}")

if __name__ == '__main__':
    create_module_rutilahu_style()
