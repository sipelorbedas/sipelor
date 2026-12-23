# -*- coding: utf-8 -*-
"""
Generator Modul Pelatihan SIPELOR BEDAS — Gaya Penulisan Natural (Standar BKPSDM/LAN)
"""

import os
import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls

def create_module():
    doc = docx.Document()

    for sec in doc.sections:
        sec.top_margin = Inches(0.984)
        sec.bottom_margin = Inches(0.984)
        sec.left_margin = Inches(1.181)
        sec.right_margin = Inches(0.984)
        sec.page_width = Inches(8.5)
        sec.page_height = Inches(11.0)

    NAVY = RGBColor(0x1F, 0x4E, 0x79)
    BLACK = RGBColor(0x1E, 0x29, 0x3B)
    FILL_HEADER = "D9EAF7"
    FILL_ZEBRA = "F8FAFC"

    def set_cell_bg(cell, hex_color):
        shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>')
        cell._tc.get_or_add_tcPr().append(shading)

    def set_cell_mar(cell, top=120, bottom=120, left=150, right=150):
        tcPr = cell._tc.get_or_add_tcPr()
        tcMar = OxmlElement('w:tcMar')
        for m, val in [('w:top', top), ('w:bottom', bottom), ('w:left', left), ('w:right', right)]:
            node = parse_xml(f'<{m} {nsdecls("w")} w:w="{val}" w:type="dxa"/>')
            tcMar.append(node)
        tcPr.append(tcMar)

    def hdr_row(row, bg=FILL_HEADER):
        for cell in row.cells:
            set_cell_bg(cell, bg)
            set_cell_mar(cell, 140, 140, 140, 140)
            for p in cell.paragraphs:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
                for r in p.runs:
                    r.font.bold = True
                    r.font.size = Pt(10)
                    r.font.color.rgb = NAVY

    def dat_row(row, even=False):
        bg = FILL_ZEBRA if even else "FFFFFF"
        for cell in row.cells:
            set_cell_bg(cell, bg)
            set_cell_mar(cell, 100, 100, 130, 130)
            for p in cell.paragraphs:
                for r in p.runs:
                    r.font.size = Pt(9.5)
                    r.font.color.rgb = BLACK

    def h1(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(18)
        p.paragraph_format.space_after = Pt(6)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True; run.font.size = Pt(15); run.font.color.rgb = NAVY
        p.style = 'Heading 1'

    def h2(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(12)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.bold = True; run.font.size = Pt(12); run.font.color.rgb = NAVY
        p.style = 'Heading 2'

    def h3(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(9)
        p.paragraph_format.space_after = Pt(2)
        run = p.add_run(text)
        run.bold = True; run.font.size = Pt(10.5); run.font.color.rgb = NAVY
        p.style = 'Heading 3'

    def par(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(5)
        p.paragraph_format.line_spacing = 1.15
        run = p.add_run(text)
        run.font.size = Pt(10); run.font.color.rgb = BLACK

    def bul(text):
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_before = Pt(1)
        p.paragraph_format.space_after = Pt(2)
        p.paragraph_format.line_spacing = 1.15
        run = p.add_run(text)
        run.font.size = Pt(10); run.font.color.rgb = BLACK

    # ════════════ HALAMAN SAMPUL ════════════
    doc.add_paragraph().paragraph_format.space_before = Pt(60)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("MODUL PEMBELAJARAN / PELATIHAN")
    r.bold = True; r.font.size = Pt(14); r.font.color.rgb = NAVY

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(14)
    p.paragraph_format.space_after = Pt(20)
    r = p.add_run(
        "PENGELOLAAN SISTEM INFORMASI PELAYANAN\n"
        "OLAHRAGA DAN KEPEMUDAAN\n"
        "(SIPELOR BEDAS)"
    )
    r.bold = True; r.font.size = Pt(18); r.font.color.rgb = NAVY

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(20)
    p.paragraph_format.line_spacing = 1.5
    r = p.add_run(
        "Nama Diklat/Pelatihan: Pelatihan Pembuatan Modul\n"
        "Nama Penulis: Rama Agimulia, S.Kom.\n"
        "Instansi: Dinas Pemuda dan Olahraga\n\n"
        "Kabupaten Bandung\n"
        "2026"
    )
    r.font.size = Pt(11); r.font.color.rgb = BLACK

    doc.add_page_break()

    # ════════════ A. IDENTITAS DAN PENGENDALIAN DOKUMEN ════════════
    h1("A. IDENTITAS DAN PENGENDALIAN DOKUMEN")

    tbl = doc.add_table(rows=7, cols=2)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    tbl.rows[0].cells[0].paragraphs[0].text = "Unsur"
    tbl.rows[0].cells[1].paragraphs[0].text = "Keterangan"
    id_data = [
        ("Judul Modul", "Pengelolaan Sistem Informasi Pelayanan Olahraga dan Kepemudaan (SIPELOR BEDAS)"),
        ("Nama Diklat/Pelatihan", "Pelatihan Pembuatan Modul"),
        ("Instansi Penyelenggara", "BKPSDM dan LAN"),
        ("Penulis/Penyusun", "Rama Agimulia, S.Kom."),
        ("Tahun Penyusunan", "2026"),
        ("Versi Dokumen", "1.0 — 13 November 2026"),
    ]
    for i, (u, k) in enumerate(id_data):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = u
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = k

    h2("RIWAYAT PERUBAHAN DOKUMEN")
    tbl = doc.add_table(rows=3, cols=5)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["Versi", "Tanggal", "Bagian yang Diubah", "Uraian Perubahan", "Penyusun"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    ver = [
        ("0.1", "06-11-2026", "Draft Awal", "Penyusunan kerangka modul dan pengumpulan bahan", "Rama Agimulia"),
        ("1.0", "13-11-2026", "Seluruh Dokumen", "Penyusunan modul lengkap sesuai sistematika pelatihan", "Rama Agimulia")
    ]
    for i, r in enumerate(ver):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        for j, v in enumerate(r):
            row.cells[j].paragraphs[0].text = v

    doc.add_page_break()

    # ════════════ B. KATA PENGANTAR ════════════
    h1("B. KATA PENGANTAR")
    par(
        "Puji dan syukur kami panjatkan ke hadirat Allah SWT, karena atas rahmat dan karunia-Nya "
        "modul ini dapat diselesaikan sebagaimana mestinya."
    )
    par(
        "Pengelolaan sarana dan prasarana olahraga di Kabupaten Bandung merupakan salah satu bentuk "
        "pelayanan publik yang memerlukan perhatian serius. Seiring meningkatnya permintaan penggunaan "
        "fasilitas olahraga dari berbagai pihak, baik instansi pemerintah, organisasi olahraga, maupun "
        "masyarakat umum, permasalahan tumpang tindih jadwal penggunaan fasilitas menjadi hal yang "
        "cukup sering dijumpai. Kondisi tersebut mendorong perlunya peningkatan kapasitas aparatur "
        "dalam mengelola penjadwalan secara tertib, adil, dan sesuai ketentuan yang berlaku."
    )
    par(
        "Modul ini disusun sebagai bahan pembelajaran bagi aparatur di lingkungan Dinas Pemuda dan "
        "Olahraga Kabupaten Bandung, khususnya bagi petugas yang menangani pemesanan dan penjadwalan "
        "penggunaan fasilitas olahraga melalui sistem SIPELOR BEDAS. Materi yang dibahas mencakup dasar "
        "hukum pengelolaan retribusi sarana olahraga, metode analisis kebutuhan pelatihan, prosedur "
        "penyelesaian bentrok jadwal, serta pengenalan arsitektur sistem yang digunakan."
    )
    par(
        "Penyusun menyadari bahwa modul ini masih memiliki keterbatasan. Oleh karena itu, masukan "
        "dan saran dari berbagai pihak sangat diharapkan untuk penyempurnaan di masa mendatang."
    )

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p.paragraph_format.space_before = Pt(24)
    p.add_run("Soreang, November 2026\n\n\n\n").font.size = Pt(10)
    r = p.add_run("Rama Agimulia, S.Kom.\nPenyusun")
    r.bold = True; r.font.size = Pt(10)

    doc.add_page_break()

    # ════════════ C. DAFTAR ISI ════════════
    h1("C. DAFTAR ISI")
    par("[Buat/perbarui daftar isi otomatis melalui References > Table of Contents setelah seluruh isi modul selesai.]")
    par("Gunakan Heading 1 untuk judul bagian/bab, Heading 2 untuk subbab, dan Heading 3 untuk rincian sub-subbab.")

    doc.add_page_break()

    # ════════════ D. DAFTAR INFORMASI VISUAL ════════════
    h1("D. DAFTAR INFORMASI VISUAL")
    
    h2("Daftar Tabel")
    tbl = doc.add_table(rows=5, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Judul Tabel", "Halaman"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    dt = [
        ("1", "Tabel 1. Identitas dan Pengendalian Dokumen", ""),
        ("2", "Tabel 2. Tujuan Instruksional Khusus dan Indikator Pencapaian", ""),
        ("3", "Tabel 3. Matriks Materi Pokok dan Submateri Pokok", ""),
        ("4", "Tabel 4. Matriks Penilaian DIF 7 Tugas Pokok Operator SIPELOR", ""),
    ]
    for i, (no, j, hl) in enumerate(dt):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = j
        row.cells[2].paragraphs[0].text = hl

    h2("Daftar Gambar")
    tbl = doc.add_table(rows=2, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Judul Gambar", "Halaman"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    row = tbl.rows[1]; dat_row(row)
    row.cells[0].paragraphs[0].text = "1"
    row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    row.cells[1].paragraphs[0].text = "Gambar 1. Topologi Arsitektur Sistem SIPELOR BEDAS"
    row.cells[2].paragraphs[0].text = ""

    h2("Daftar Grafik")
    par("[Lengkapi setelah seluruh isi modul selesai.]")
    h2("Daftar Diagram")
    par("[Lengkapi setelah seluruh isi modul selesai.]")

    h1("E. DAFTAR LAMPIRAN")
    tbl = doc.add_table(rows=5, cols=4)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Nama/Judul Lampiran", "Keterangan", "Halaman"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    dl = [
        ("1", "Lampiran 1. Format Berita Acara Rekonsiliasi Jadwal (BA-02)", "Format administrasi dinas", ""),
        ("2", "Lampiran 2. Lembar Kerja Peserta (LK 1–4)", "Perangkat pembelajaran", ""),
        ("3", "Lampiran 3. Diagram Alur Prosedur Penyelesaian Bentrok Jadwal", "SOP-04/DISPORA/2026", ""),
        ("4", "Lampiran 4. Lembar Pengesahan Modul Pelatihan", "Pengesahan pejabat berwenang", ""),
    ]
    for i, (no, j, k, hl) in enumerate(dl):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = j
        row.cells[2].paragraphs[0].text = k
        row.cells[3].paragraphs[0].text = hl

    doc.add_page_break()

    # ════════════ F. PETUNJUK PENGGUNAAN MODUL ════════════
    h1("F. PETUNJUK PENGGUNAAN MODUL")

    h2("1. Tujuan Penggunaan Modul")
    par(
        "Modul ini disusun sebagai bahan pembelajaran bagi peserta pelatihan dalam memahami dan "
        "menerapkan pengelolaan sistem informasi pelayanan olahraga dan kepemudaan (SIPELOR BEDAS), "
        "khususnya terkait penanganan bentrok jadwal penggunaan sarana olahraga milik pemerintah daerah."
    )

    h2("2. Sasaran Pengguna")
    par(
        "Modul ini ditujukan bagi aparatur sipil negara di lingkungan Dinas Pemuda dan Olahraga "
        "Kabupaten Bandung, meliputi operator layanan operasional, pranata komputer, pengelola sarana "
        "dan prasarana, petugas verifikasi lapangan, serta staf bidang kepemudaan yang dalam "
        "pelaksanaan tugasnya berkaitan dengan pengelolaan penjadwalan dan pemanfaatan fasilitas "
        "olahraga daerah."
    )

    h2("3. Petunjuk Mempelajari Materi")
    bul("Pelajari bagian pendahuluan untuk memahami tujuan dan ruang lingkup modul.")
    bul("Pelajari materi pokok secara berurutan sesuai struktur bab.")
    bul("Perhatikan tabel, diagram, contoh kasus, dan catatan penting pada setiap materi.")
    bul("Kerjakan latihan atau aktivitas pembelajaran yang disediakan di akhir setiap bab.")
    bul("Lakukan evaluasi untuk mengukur pencapaian kompetensi.")

    h2("4. Urutan Pembelajaran")
    tbl = doc.add_table(rows=5, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["Tahap", "Kegiatan Peserta", "Hasil yang Diharapkan"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    ur = [
        ("1. Orientasi", "Mempelajari latar belakang, dasar hukum, dan ruang lingkup pengelolaan sarana olahraga daerah.", "Peserta memahami konteks dan regulasi yang mendasari pengelolaan sarpras."),
        ("2. Pembelajaran materi", "Mempelajari metode analisis kebutuhan diklat, prosedur penyelesaian bentrok jadwal, dan pengenalan arsitektur sistem.", "Peserta menguasai konsep dan prosedur yang menjadi inti modul."),
        ("3. Praktik/latihan", "Melakukan simulasi penanganan kasus bentrok jadwal dan praktik penggunaan sistem admin SIPELOR.", "Peserta mampu menerapkan prosedur secara langsung pada situasi nyata."),
        ("4. Evaluasi", "Mengerjakan evaluasi berupa studi kasus dan unjuk kerja praktik.", "Peserta dapat diukur pencapaian kompetensinya."),
    ]
    for i, (t, k, hs) in enumerate(ur):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = t
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = k
        row.cells[2].paragraphs[0].text = hs

    h2("5. Aktivitas dan Evaluasi")
    par(
        "Aktivitas pembelajaran dalam modul ini meliputi diskusi kelompok, telaah studi kasus nyata "
        "yang pernah terjadi di lingkungan kerja, simulasi penanganan bentrok jadwal secara berpasangan "
        "(role-play), serta praktik langsung penggunaan sistem admin SIPELOR di laboratorium komputer. "
        "Evaluasi dilakukan melalui penilaian pemahaman konsep dan unjuk kerja praktik."
    )

    doc.add_page_break()

    # ════════════ G. PENDAHULUAN ════════════
    h1("G. PENDAHULUAN")

    h2("1. Latar Belakang")
    par(
        "Dinas Pemuda dan Olahraga (DISPORA) Kabupaten Bandung mengelola sejumlah fasilitas olahraga "
        "yang digunakan untuk berbagai kepentingan, mulai dari pembinaan atlet berprestasi, penyelenggaraan "
        "event keolahragaan, hingga penyewaan oleh masyarakat umum dan pihak swasta. Fasilitas tersebut "
        "antara lain Stadion Si Jalak Harupat, GOR Indoor Soreang, lapangan tenis, lapangan panahan, "
        "serta beberapa sarana olahraga di tingkat kecamatan dan desa."
    )
    par(
        "Tingginya permintaan penggunaan fasilitas dari berbagai pihak tidak jarang menimbulkan "
        "permasalahan tumpang tindih jadwal. Situasi ini menjadi semakin rumit ketika melibatkan "
        "agenda kedinasan pemerintah daerah atau kegiatan KONI yang bersifat mendadak, sementara "
        "di sisi lain penyewa umum telah melakukan pembayaran retribusi dan memegang bukti pemesanan "
        "yang sah. Penanganan yang tidak tepat terhadap situasi semacam ini berpotensi menimbulkan "
        "ketidakpuasan masyarakat, keluhan publik, dan bahkan permasalahan hukum terkait retribusi "
        "daerah."
    )
    par(
        "Untuk menjawab kebutuhan tersebut, DISPORA Kabupaten Bandung mengembangkan sistem informasi "
        "berbasis digital yang diberi nama SIPELOR BEDAS (Sistem Informasi Pelayanan Olahraga dan "
        "Kepemudaan). Sistem ini mengintegrasikan layanan pemesanan lapangan melalui aplikasi mobile, "
        "verifikasi dan pengelolaan data melalui panel administrasi desktop, serta pemetaan sebaran "
        "sarana olahraga dan organisasi kepemudaan secara spasial."
    )
    par(
        "Namun demikian, ketersediaan sistem digital saja tidak cukup. Aparatur yang mengoperasikan "
        "sistem tersebut perlu memiliki pemahaman yang memadai mengenai regulasi retribusi daerah, "
        "prosedur penanganan bentrok jadwal, teknik komunikasi dengan pemohon, serta kemampuan "
        "teknis dalam menggunakan fitur-fitur sistem. Oleh karena itu, disusun modul pelatihan ini "
        "sebagai media pembelajaran dan panduan operasional bagi aparatur pengelola SIPELOR BEDAS."
    )

    h2("2. Deskripsi Singkat")
    par(
        "Modul Pengelolaan Sistem Informasi Pelayanan Olahraga dan Kepemudaan (SIPELOR BEDAS) "
        "disusun sebagai bahan pembelajaran untuk meningkatkan pengetahuan dan kemampuan peserta "
        "dalam mengelola penjadwalan penggunaan fasilitas olahraga daerah. Modul ini mencakup empat "
        "pokok bahasan, yaitu dasar hukum dan kebijakan pengelolaan sarana olahraga, analisis "
        "kebutuhan pelatihan menggunakan metode DIF, prosedur penyelesaian bentrok jadwal, serta "
        "pengenalan arsitektur teknologi sistem SIPELOR BEDAS."
    )
    par(
        "Pembelajaran dalam modul ini menggunakan pendekatan konseptual dan praktis melalui pemahaman "
        "regulasi, penjelasan prosedur operasional, simulasi penanganan kasus, serta praktik "
        "penggunaan sistem. Melalui modul ini, peserta diharapkan mampu menangani permasalahan "
        "penjadwalan fasilitas olahraga secara tertib, adil, dan sesuai ketentuan yang berlaku."
    )

    h2("3. Tujuan Pembelajaran")
    h3("3.1 Tujuan Instruksional Umum (TIU)")
    par(
        "Dengan mengacu pada modul pengelolaan SIPELOR BEDAS, peserta pelatihan mampu menerapkan "
        "prosedur pengelolaan penjadwalan fasilitas olahraga daerah serta menangani permasalahan "
        "bentrok jadwal secara efektif, tertib administrasi, dan sesuai ketentuan peraturan "
        "perundang-undangan yang berlaku."
    )

    h3("3.2 Tujuan Instruksional Khusus (TIK)")
    tbl = doc.add_table(rows=5, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["Kode", "Tujuan Instruksional Khusus", "Indikator Pencapaian"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    tik = [
        ("TIK 1", "Mengenali dasar hukum, objek retribusi, dan ketentuan penggunaan sarana olahraga milik pemerintah daerah.", "Mampu menyebutkan minimal 3 dasar hukum yang terkait dan menjelaskan ketentuan hak penggunaan fasilitas."),
        ("TIK 2", "Memahami metode analisis kebutuhan pelatihan (DIF) dan alasan penetapan tugas penanganan bentrok jadwal sebagai prioritas diklat.", "Mampu menguraikan konsep metode DIF dan menjelaskan hasil penilaian terhadap tugas-tugas pokok operator."),
        ("TIK 3", "Menerapkan prosedur penyelesaian bentrok jadwal penggunaan fasilitas olahraga sesuai SOP yang berlaku.", "Mampu mengurutkan tahapan penanganan bentrok jadwal dan mempraktikkan prosedur tersebut dalam simulasi."),
        ("TIK 4", "Mengoperasikan fitur-fitur sistem admin SIPELOR BEDAS yang berkaitan dengan pengelolaan jadwal dan data kepemudaan.", "Mampu menggunakan fitur penjadwalan ulang, verifikasi data, dan pemetaan GIS pada panel administrasi."),
    ]
    for i, (k, t, ip) in enumerate(tik):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = k
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = ip

    h2("4. Materi Pokok dan Submateri Pokok")
    par("Catatan: Matriks ini menjadi acuan konsistensi antara tujuan pembelajaran, pembahasan materi, aktivitas pembelajaran, dan evaluasi.")

    tbl = doc.add_table(rows=5, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["TIK Terkait", "Materi Pokok (MP)", "Submateri Pokok (SMP)"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    mp = [
        ("TIK 1: Mengenali dasar hukum dan ketentuan penggunaan sarpras", "MP 1: Pembahasan Umum", "1.1 Latar Belakang\n1.2 Dasar Hukum\n1.3 Maksud dan Tujuan\n1.4 Objek Retribusi dan Ketentuan Tarif\n1.5 Penyelenggara Layanan"),
        ("TIK 2: Memahami metode analisis kebutuhan pelatihan (DIF)", "MP 2: Analisis Kebutuhan Diklat", "2.1 Konsep Dasar Metode DIF\n2.2 Kriteria Penilaian\n2.3 Hasil Penilaian 7 Tugas Pokok\n2.4 Pohon Keputusan DOE-HDBK-1078-94\n2.5 Penetapan Prioritas Pelatihan"),
        ("TIK 3: Menerapkan prosedur penyelesaian bentrok jadwal", "MP 3: Prosedur Penyelesaian Bentrok Jadwal", "3.1 Profil Tugas dan Kondisi Kritis\n3.2 Tahapan Penanganan\n3.3 Standar Kinerja dan Risiko\n3.4 Pengetahuan, Keterampilan, dan Sikap Kerja\n3.5 Administrasi Berita Acara"),
        ("TIK 4: Mengoperasikan fitur sistem admin SIPELOR BEDAS", "MP 4: Arsitektur dan Pengoperasian Sistem", "4.1 Susunan Sistem Tiga Lapis\n4.2 Fitur Penjadwalan Ulang\n4.3 Panel Administrasi dan Peta GIS\n4.4 Data Kepemudaan\n4.5 Keamanan Sistem"),
    ]
    for i, (tk, m, s) in enumerate(mp):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = tk
        row.cells[1].paragraphs[0].text = m
        row.cells[1].paragraphs[0].runs[0].bold = True
        row.cells[2].paragraphs[0].text = s

    doc.add_page_break()

    # ════════════ H. MATERI PEMBELAJARAN ════════════
    h1("H. MATERI PEMBELAJARAN")

    # ──── BAB I ────
    h1("BAB I. MATERI POKOK 1 – PEMBAHASAN UMUM")

    par(
        "Materi pokok ini memberikan pemahaman dasar kepada peserta mengenai pengelolaan sarana dan "
        "prasarana olahraga milik pemerintah daerah, meliputi latar belakang, dasar hukum, maksud dan "
        "tujuan, ketentuan retribusi, serta pihak-pihak yang terlibat dalam penyelenggaraan layanan. "
        "Materi ini menjadi landasan bagi peserta sebelum mempelajari prosedur teknis yang lebih rinci "
        "pada bab-bab selanjutnya."
    )
    par(
        "Setelah mempelajari materi ini, peserta diharapkan mampu mengenali kerangka hukum dan kebijakan "
        "yang mendasari pengelolaan fasilitas olahraga daerah, termasuk memahami ketentuan retribusi "
        "dan peran masing-masing pihak dalam penyelenggaraan layanan."
    )

    h2("1.1 Latar Belakang")
    par(
        "Sarana dan prasarana olahraga merupakan aset milik pemerintah daerah yang pemanfaatannya "
        "perlu dikelola secara tertib agar dapat memberikan manfaat bagi pembinaan olahraga sekaligus "
        "berkontribusi terhadap Pendapatan Asli Daerah (PAD). Di Kabupaten Bandung, fasilitas seperti "
        "Stadion Si Jalak Harupat yang berkapasitas internasional, GOR Indoor Soreang, lapangan tenis, "
        "dan lapangan panahan dimanfaatkan oleh beragam pemohon, mulai dari instansi pemerintah, "
        "KONI, klub olahraga profesional, komunitas masyarakat, hingga pihak swasta untuk keperluan "
        "acara korporasi."
    )
    par(
        "Keberagaman pemohon tersebut membawa konsekuensi pada potensi terjadinya tumpang tindih "
        "jadwal penggunaan. Pengelolaan yang masih bersifat manual atau semi-digital sebelumnya "
        "terbukti kurang memadai dalam mengantisipasi permasalahan ini. Oleh karena itu, kehadiran "
        "sistem SIPELOR BEDAS beserta peningkatan kapasitas aparatur pengelolanya menjadi kebutuhan "
        "yang tidak dapat ditunda."
    )

    h2("1.2 Dasar Hukum")
    par("Pengelolaan sarana olahraga daerah dan penetapan retribusi didasarkan pada sejumlah peraturan perundang-undangan sebagai berikut:")
    bul("Undang-Undang Nomor 11 Tahun 2022 tentang Keolahragaan;")
    bul("Undang-Undang Nomor 40 Tahun 2009 tentang Kepemudaan;")
    bul("Peraturan Presiden Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik (SPBE);")
    bul("Peraturan Menteri Pemuda dan Olahraga tentang Standar Sarana dan Prasarana Olahraga;")
    bul("Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah;")
    bul("Standar Operasional Prosedur DISPORA Nomor SOP-04/DISPORA/2026 tentang Penyesuaian Jadwal Penggunaan Fasilitas Olahraga Daerah.")

    h2("1.3 Maksud dan Tujuan")
    h3("1.3.1 Maksud")
    par(
        "Pengelolaan penjadwalan sarana olahraga melalui SIPELOR BEDAS dimaksudkan untuk memberikan "
        "kepastian pelayanan bagi seluruh pemohon serta memastikan bahwa pemanfaatan aset daerah "
        "dilakukan secara tertib administrasi dan sesuai ketentuan retribusi yang berlaku."
    )
    h3("1.3.2 Tujuan")
    par("Pengelolaan penjadwalan fasilitas olahraga bertujuan untuk:")
    bul("Mencegah terjadinya tumpang tindih jadwal penggunaan fasilitas;")
    bul("Menjamin transparansi dan akuntabilitas penerimaan retribusi daerah;")
    bul("Memberikan pelayanan yang adil, cepat, dan dapat dipertanggungjawabkan kepada seluruh pemohon.")

    h2("1.4 Objek Retribusi dan Ketentuan Tarif")
    par(
        "Berdasarkan Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024, fasilitas olahraga yang "
        "menjadi objek retribusi pemakaian kekayaan daerah meliputi Stadion Si Jalak Harupat beserta "
        "lapangan latih pendukungnya, GOR Indoor Soreang, lapangan tenis, lapangan panahan, dan "
        "sejumlah gedung olahraga di tingkat kecamatan. Pembayaran retribusi dilakukan melalui "
        "kanal non-tunai yang telah ditentukan."
    )
    par(
        "Dalam praktiknya, terdapat situasi di mana fasilitas yang telah dipesan oleh masyarakat "
        "umum perlu dialihkan untuk kepentingan kedinasan yang bersifat mendesak, misalnya persiapan "
        "event olahraga tingkat provinsi atau nasional. Dalam hal ini, pihak pengelola wajib "
        "memberikan alternatif jadwal pengganti atau kompensasi yang layak kepada pemohon yang "
        "terdampak, sebagaimana diatur dalam SOP-04/DISPORA/2026."
    )

    h2("1.5 Penyelenggara Layanan")
    par(
        "Penyelenggara layanan pemesanan dan pengelolaan jadwal fasilitas olahraga berada di bawah "
        "koordinasi Bidang Sarana dan Prasarana Olahraga, Dinas Pemuda dan Olahraga Kabupaten Bandung. "
        "Pelaksana teknis di lapangan adalah operator layanan operasional dan pranata komputer yang "
        "bertugas melakukan verifikasi pemesanan, pengelolaan kalender jadwal, serta penanganan "
        "permasalahan yang timbul dalam proses pelayanan."
    )

    h2("Rangkuman Materi")
    par(
        "Pengelolaan sarana olahraga daerah dilaksanakan berdasarkan sejumlah peraturan perundang-undangan, "
        "dengan Peraturan Daerah Nomor 1 Tahun 2024 dan SOP-04/DISPORA/2026 sebagai acuan utama. "
        "Aparatur pengelola perlu memahami ketentuan retribusi, hierarki penggunaan fasilitas, serta "
        "kewajiban memberikan solusi yang adil apabila terjadi perubahan jadwal yang berdampak pada "
        "pemohon yang telah melakukan pembayaran."
    )

    h2("Latihan / Aktivitas Pembelajaran")
    par(
        "Diskusikan dalam kelompok: Seorang penyewa umum telah membayar retribusi untuk menggunakan "
        "Stadion Si Jalak Harupat pada hari Sabtu. Kemudian pada hari Kamis, masuk surat perintah "
        "dari Sekretaris Daerah yang meminta stadion digunakan untuk persiapan upacara peringatan "
        "hari jadi Kabupaten Bandung. Langkah apa yang harus dilakukan oleh petugas pengelola? "
        "Apa dasar hukum yang dirujuk?"
    )

    h2("Evaluasi Materi")
    tbl = doc.add_table(rows=3, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Pertanyaan / Tugas", "Kriteria Jawaban / Indikator"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    ev = [
        ("1", "Sebutkan minimal 3 peraturan yang mendasari pengelolaan dan penarikan retribusi sarana olahraga di Kabupaten Bandung.", "Menyebutkan secara tepat minimal 3 peraturan yang relevan beserta nomor dan tahunnya."),
        ("2", "Jelaskan kewajiban pengelola apabila jadwal penyewa umum harus digeser untuk kepentingan kedinasan.", "Menguraikan prosedur pemberitahuan, penawaran alternatif jadwal/kompensasi, dan dasar hukumnya."),
    ]
    for i, (no, t, k) in enumerate(ev):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ──── BAB II ────
    h1("BAB II. MATERI POKOK 2 – ANALISIS KEBUTUHAN DIKLAT")

    par(
        "Materi pokok ini membahas metode yang digunakan untuk menentukan prioritas pelatihan bagi "
        "aparatur pengelola SIPELOR BEDAS. Pendekatan yang digunakan adalah analisis Difficulty, "
        "Importance, dan Frequency (DIF) yang diadopsi dari standar Department of Energy Handbook "
        "(DOE-HDBK-1078-94). Melalui materi ini, peserta diharapkan dapat memahami mengapa tugas "
        "penanganan bentrok jadwal ditetapkan sebagai prioritas utama pelatihan."
    )

    h2("2.1 Konsep Dasar Metode DIF")
    par(
        "Dalam konteks pengelolaan sumber daya manusia, tidak semua tugas jabatan memerlukan "
        "intervensi pelatihan formal. Sebagian tugas cukup diatasi melalui penyediaan petunjuk "
        "kerja (job aid), pembimbingan di tempat kerja (on the job training), atau penerbitan "
        "prosedur operasional standar. Untuk membedakan mana tugas yang benar-benar memerlukan "
        "pelatihan terstruktur, digunakan metode analisis DIF yang mengevaluasi setiap tugas "
        "berdasarkan tiga aspek:"
    )
    bul("Difficulty (Tingkat Kesulitan): seberapa rumit tugas tersebut untuk dilaksanakan, baik dari sisi pengetahuan, keterampilan, maupun pengambilan keputusan yang diperlukan;")
    bul("Importance (Tingkat Kepentingan): seberapa besar dampak atau risiko yang timbul apabila tugas tersebut tidak dilaksanakan dengan benar;")
    bul("Frequency (Frekuensi): seberapa sering tugas tersebut dijumpai atau dilaksanakan dalam periode kerja tertentu.")

    h2("2.2 Kriteria Penilaian")
    par(
        "Masing-masing aspek dinilai menggunakan skala 1 sampai dengan 5, dengan angka 1 menunjukkan "
        "tingkat terendah dan angka 5 menunjukkan tingkat tertinggi. Skor total diperoleh dengan "
        "mengalikan ketiga nilai tersebut (D x I x F). Semakin tinggi skor total, semakin besar "
        "kebutuhan untuk memberikan pelatihan terstruktur."
    )

    h2("2.3 Hasil Penilaian 7 Tugas Pokok Operator")
    par(
        "Berdasarkan identifikasi tugas pokok yang dilaksanakan oleh aparatur pengelola SIPELOR BEDAS, "
        "dilakukan penilaian DIF terhadap 7 tugas utama. Hasil penilaian disajikan dalam tabel berikut:"
    )

    tbl = doc.add_table(rows=8, cols=7)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["Kode", "Nama Tugas", "D", "I", "F", "Skor", "Rekomendasi"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    dif = [
        ("T01", "Verifikasi berkas persyaratan pemesanan lapangan", "2", "4", "5", "40", "Job aid"),
        ("T02", "Penanganan bentrok jadwal penggunaan fasilitas", "5", "5", "4", "100", "Pelatihan"),
        ("T03", "Validasi pembayaran retribusi dan penerbitan billing", "3", "5", "4", "60", "Job aid / OJT"),
        ("T04", "Pelayanan check-in pengguna melalui pemindaian QR", "2", "3", "5", "30", "OJT"),
        ("T05", "Rekonsiliasi penerimaan kas retribusi mingguan", "3", "4", "3", "36", "OJT"),
        ("T06", "Penanganan pengaduan dan keluhan fasilitas", "3", "4", "3", "36", "Job aid / SOP"),
        ("T07", "Pemutakhiran data kondisi sarana dan prasarana", "2", "4", "2", "16", "Job aid"),
    ]
    for i, r in enumerate(dif):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        for j, v in enumerate(r):
            row.cells[j].paragraphs[0].text = v
            if j in (0, 2, 3, 4, 5):
                row.cells[j].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        if "Pelatihan" in r[6]:
            set_cell_bg(row.cells[6], "FEF3C7")
            row.cells[5].paragraphs[0].runs[0].bold = True
            row.cells[6].paragraphs[0].runs[0].bold = True

    par(
        "Dari tabel di atas terlihat bahwa tugas T02 (penanganan bentrok jadwal) memperoleh skor "
        "tertinggi yaitu 100. Hal ini menunjukkan bahwa tugas tersebut memiliki tingkat kesulitan "
        "tinggi, dampak yang sangat besar apabila salah ditangani, serta cukup sering dijumpai "
        "dalam keseharian kerja. Oleh karena itu, tugas ini ditetapkan sebagai materi utama "
        "pelatihan."
    )

    h2("2.4 Pohon Keputusan DOE-HDBK-1078-94")
    par(
        "Untuk memvalidasi hasil penilaian DIF, digunakan diagram pohon keputusan dari standar "
        "DOE-HDBK-1078-94. Proses evaluasinya adalah sebagai berikut:"
    )
    par(
        "Pertama, apakah konsekuensi kesalahan pelaksanaan tugas berdampak serius? Jawabannya ya, "
        "karena kesalahan dalam menangani bentrok jadwal dapat menimbulkan kerugian retribusi daerah "
        "dan keluhan publik."
    )
    par(
        "Kedua, apakah tugas ini sulit dipelajari hanya dari membaca petunjuk kerja? Jawabannya ya, "
        "karena penanganan bentrok jadwal memerlukan kemampuan menganalisis prioritas berdasarkan "
        "regulasi, melakukan negosiasi dengan pemohon, dan mengoperasikan sistem secara tepat."
    )
    par(
        "Ketiga, apakah tugas ini cukup sering dilaksanakan? Jawabannya ya, permasalahan bentrok "
        "jadwal terjadi beberapa kali dalam sebulan, terutama pada musim kegiatan olahraga."
    )
    par(
        "Berdasarkan ketiga jawaban tersebut, pohon keputusan mengarahkan pada kesimpulan bahwa "
        "tugas T02 memerlukan pelatihan terstruktur (formal training), bukan sekadar petunjuk kerja "
        "atau pembimbingan di tempat kerja."
    )

    h2("2.5 Penetapan Prioritas Pelatihan")
    par(
        "Dengan demikian, secara metodologis tugas penanganan bentrok jadwal merupakan tugas yang "
        "paling memerlukan intervensi pelatihan. Tugas-tugas lain dengan skor lebih rendah cukup "
        "ditangani melalui penyediaan alat bantu kerja, prosedur operasional standar, atau "
        "pembimbingan langsung di tempat kerja."
    )

    h2("Rangkuman Materi")
    par(
        "Metode DIF menilai setiap tugas berdasarkan tingkat kesulitan, kepentingan, dan frekuensi "
        "pelaksanaannya. Dari 7 tugas pokok operator SIPELOR yang dinilai, tugas penanganan bentrok "
        "jadwal (T02) memperoleh skor tertinggi dan dikonfirmasi melalui pohon keputusan DOE-HDBK-1078-94 "
        "sebagai tugas yang memerlukan pelatihan terstruktur."
    )

    h2("Latihan / Aktivitas Pembelajaran")
    par(
        "Perhatikan tugas T04 (pelayanan check-in melalui QR) yang memiliki frekuensi paling tinggi "
        "(F=5). Mengapa tugas tersebut tidak direkomendasikan untuk pelatihan formal, melainkan "
        "cukup dengan pembimbingan di tempat kerja? Diskusikan alasannya berdasarkan skor D dan I."
    )

    h2("Evaluasi Materi")
    tbl = doc.add_table(rows=3, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Pertanyaan / Tugas", "Kriteria Jawaban / Indikator"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    ev = [
        ("1", "Jelaskan apa yang dimaksud dengan metode DIF dan bagaimana cara menghitung skor totalnya.", "Menjelaskan pengertian masing-masing aspek (D, I, F) dan formula perhitungan skor total secara tepat."),
        ("2", "Mengapa tugas T02 ditetapkan sebagai prioritas pelatihan? Uraikan berdasarkan hasil penilaian DIF dan pohon keputusan DOE.", "Menguraikan skor DIF tugas T02 dan jalur evaluasi pohon keputusan yang menghasilkan rekomendasi pelatihan formal."),
    ]
    for i, (no, t, k) in enumerate(ev):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ──── BAB III ────
    h1("BAB III. MATERI POKOK 3 – PROSEDUR PENYELESAIAN BENTROK JADWAL")

    par(
        "Materi pokok ini membahas secara rinci prosedur penanganan bentrok jadwal penggunaan "
        "fasilitas olahraga, mulai dari deteksi awal permasalahan, analisis prioritas berdasarkan "
        "regulasi, komunikasi dengan pemohon, pelaksanaan perubahan jadwal pada sistem, hingga "
        "penyusunan administrasi Berita Acara. Materi ini merupakan inti dari modul pelatihan "
        "berdasarkan hasil analisis kebutuhan diklat pada bab sebelumnya."
    )
    par(
        "Setelah mempelajari materi ini, peserta diharapkan mampu menerapkan prosedur penyelesaian "
        "bentrok jadwal secara urut dan benar, termasuk menyusun dokumen administrasi yang diperlukan."
    )

    h2("3.1 Profil Tugas dan Kondisi Kritis")
    par(
        "Tugas penanganan bentrok jadwal dilaksanakan oleh operator layanan operasional setiap kali "
        "sistem mendeteksi adanya dua atau lebih pemesanan pada fasilitas, tanggal, dan jam yang "
        "sama. Kondisi ini dapat terjadi karena beberapa sebab, antara lain masuknya surat perintah "
        "kedinasan yang mendadak, kesalahan input data oleh petugas, atau keterlambatan pembaruan "
        "status pembayaran."
    )
    par(
        "Penanganan yang terlambat atau tidak tepat dapat mengakibatkan kerugian bagi pemohon yang "
        "telah membayar retribusi, menimbulkan keluhan di media sosial, atau bahkan berpotensi "
        "menjadi permasalahan hukum terkait penerimaan retribusi daerah. Oleh karena itu, tugas "
        "ini perlu dilaksanakan dengan cepat, cermat, dan berdasarkan ketentuan yang berlaku."
    )

    h2("3.2 Tahapan Penanganan")
    par("Berdasarkan SOP-04/DISPORA/2026, penanganan bentrok jadwal dilaksanakan melalui lima tahapan sebagai berikut:")

    h3("Tahap 1. Deteksi dan Identifikasi")
    par(
        "Operator memeriksa menu kalender penggunaan dan notifikasi konflik pada dashboard admin "
        "SIPELOR. Apabila ditemukan tumpang tindih jadwal, operator mencatat kode pemesanan yang "
        "terlibat, identitas masing-masing pemohon, serta jenis kegiatan yang direncanakan. "
        "Pengelompokan jenis pemohon (instansi pemerintah, organisasi olahraga, atau masyarakat umum) "
        "dilakukan pada tahap ini sebagai dasar analisis prioritas."
    )

    h3("Tahap 2. Analisis Prioritas")
    par(
        "Operator memeriksa status legalitas masing-masing pemesanan. Untuk pemohon yang mengatasnamakan "
        "kepentingan kedinasan, operator memverifikasi keberadaan surat perintah atau disposisi dari "
        "pejabat yang berwenang. Untuk pemohon umum, operator memeriksa status pembayaran retribusi. "
        "Penentuan pihak yang dapat mempertahankan jadwal dan pihak yang perlu dialihkan dilakukan "
        "berdasarkan ketentuan dalam Perda Nomor 1 Tahun 2024 dan SOP-04."
    )

    h3("Tahap 3. Komunikasi dengan Pemohon")
    par(
        "Operator menghubungi pihak yang jadwalnya perlu disesuaikan dalam waktu paling lambat "
        "2 jam sejak bentrok teridentifikasi. Dalam penyampaiannya, operator menjelaskan alasan "
        "perubahan secara jujur dan sopan, serta menawarkan setidaknya dua alternatif solusi. "
        "Alternatif yang dapat ditawarkan antara lain penggeseran jam pada hari yang sama, pemindahan "
        "ke fasilitas setara di lokasi lain, atau penjadwalan ulang ke tanggal lain dengan tambahan "
        "fasilitas sebagai bentuk kompensasi."
    )

    h3("Tahap 4. Pelaksanaan Perubahan pada Sistem")
    par(
        "Setelah tercapai kesepakatan dengan pemohon, operator melakukan perubahan jadwal melalui "
        "fitur penjadwalan ulang (reschedule) pada panel admin SIPELOR. Sistem secara otomatis akan "
        "mengunci slot jadwal yang baru dan membebaskan slot yang lama. Operator kemudian memastikan "
        "bahwa pemohon menerima pembaruan informasi jadwal dan kode QR yang baru melalui aplikasi."
    )

    h3("Tahap 5. Penyusunan Berita Acara")
    par(
        "Setiap perubahan jadwal yang melibatkan pemindahan pemohon wajib didokumentasikan dalam "
        "Berita Acara Rekonsiliasi Jadwal (format BA-02). Dokumen ini memuat identitas para pihak, "
        "jadwal semula dan jadwal pengganti, bentuk kompensasi yang diberikan, serta tanda tangan "
        "operator dan pemohon. Salinan digital dokumen diunggah ke dalam sistem sebagai bagian "
        "dari catatan audit."
    )

    h2("3.3 Standar Kinerja dan Risiko")
    par("Beberapa standar kinerja yang menjadi acuan dalam pelaksanaan tugas ini antara lain:")
    bul("Waktu tanggap: deteksi dan komunikasi awal dilakukan paling lambat 60 menit sejak bentrok teridentifikasi;")
    bul("Tingkat kesepakatan: minimal 90 persen pemohon yang terdampak menerima solusi yang ditawarkan tanpa mengajukan keberatan formal;")
    bul("Kelengkapan administrasi: seluruh perubahan jadwal tercatat dalam Berita Acara dan log audit sistem.")
    par(
        "Risiko yang perlu diwaspadai meliputi pembatalan jadwal secara sepihak tanpa musyawarah, "
        "yang berpotensi menimbulkan gugatan atau keluhan kepada Inspektorat Daerah, serta kelalaian "
        "dalam mencatat perubahan yang dapat menyulitkan proses audit di kemudian hari."
    )

    h2("3.4 Pengetahuan, Keterampilan, dan Sikap Kerja")
    par(
        "Untuk melaksanakan tugas ini dengan baik, operator perlu memiliki pengetahuan mengenai "
        "ketentuan Perda Nomor 1 Tahun 2024, prosedur SOP-04, serta cara kerja sistem SIPELOR. "
        "Dari sisi keterampilan, operator perlu menguasai teknik komunikasi yang baik dalam "
        "menjelaskan situasi kepada pemohon, kemampuan menganalisis prioritas secara objektif, "
        "serta kecakapan teknis dalam mengoperasikan fitur penjadwalan ulang pada panel admin."
    )
    par(
        "Sikap kerja yang diharapkan meliputi ketelitian dalam memeriksa data, kesabaran dalam "
        "menghadapi pemohon yang mungkin merasa dirugikan, ketegasan dalam menerapkan ketentuan "
        "yang berlaku, serta kejujuran dan integritas dalam menjalankan tugas pelayanan."
    )

    h2("3.5 Administrasi Berita Acara")
    par(
        "Format Berita Acara Rekonsiliasi Jadwal (BA-02) terlampir pada bagian lampiran modul ini. "
        "Dokumen tersebut ditandatangani oleh operator dan pemohon, serta diketahui oleh Kepala "
        "Bidang Sarana dan Prasarana Olahraga. Penyusunan berita acara merupakan bentuk "
        "pertanggungjawaban administrasi sekaligus perlindungan hukum bagi kedua belah pihak."
    )

    h2("Rangkuman Materi")
    par(
        "Penanganan bentrok jadwal dilaksanakan melalui lima tahapan: deteksi, analisis prioritas, "
        "komunikasi dengan pemohon, perubahan pada sistem, dan penyusunan berita acara. Setiap "
        "tahapan memerlukan kombinasi pengetahuan regulasi, keterampilan teknis dan komunikasi, "
        "serta sikap kerja yang profesional."
    )

    h2("Latihan / Aktivitas Pembelajaran")
    par(
        "Lakukan simulasi berpasangan: satu peserta berperan sebagai operator SIPELOR dan satu "
        "peserta lagi berperan sebagai ketua komunitas futsal yang jadwal latihannya harus digeser "
        "karena ada persiapan Pekan Olahraga Daerah. Praktikkan tahapan komunikasi dan negosiasi "
        "hingga tercapai kesepakatan. Susun berita acara berdasarkan format BA-02 yang tersedia."
    )

    h2("Evaluasi Materi")
    tbl = doc.add_table(rows=3, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Pertanyaan / Tugas", "Kriteria Jawaban / Indikator"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    ev = [
        ("1", "Uraikan lima tahapan penanganan bentrok jadwal berdasarkan SOP-04/DISPORA/2026.", "Mampu mengurutkan kelima tahapan secara benar beserta kegiatan pokok pada masing-masing tahap."),
        ("2", "Informasi apa saja yang wajib dicantumkan dalam Berita Acara Rekonsiliasi Jadwal?", "Menyebutkan: identitas para pihak, jadwal semula dan pengganti, bentuk kompensasi, serta tanda tangan pihak terkait."),
    ]
    for i, (no, t, k) in enumerate(ev):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ──── BAB IV ────
    h1("BAB IV. MATERI POKOK 4 – ARSITEKTUR DAN PENGOPERASIAN SISTEM SIPELOR BEDAS")

    par(
        "Materi pokok ini memberikan gambaran mengenai susunan teknologi yang mendasari sistem "
        "SIPELOR BEDAS serta fitur-fitur utama yang perlu dikuasai oleh operator dalam pelaksanaan "
        "tugas sehari-hari. Pemahaman terhadap arsitektur sistem diperlukan agar operator tidak "
        "hanya mampu menggunakan sistem, tetapi juga memahami bagaimana data diproses dan disimpan "
        "sehingga dapat mengenali potensi masalah teknis di lapangan."
    )
    par(
        "Setelah mempelajari materi ini, peserta diharapkan mampu mengoperasikan fitur penjadwalan "
        "ulang, memahami cara kerja pencegahan pemesanan ganda, serta menggunakan fitur pemetaan "
        "dan pengelolaan data kepemudaan pada panel administrasi."
    )

    h2("4.1 Susunan Sistem Tiga Lapis")
    par(
        "SIPELOR BEDAS dibangun dengan susunan tiga lapis (three-tier) yang terdiri dari lapisan "
        "tampilan (presentation), lapisan logika aplikasi, dan lapisan basis data."
    )
    par(
        "Lapisan tampilan terdiri dari dua komponen utama. Pertama, aplikasi mobile yang dibangun "
        "menggunakan framework Flutter untuk pengguna umum (penyewa, atlet, dan wasit). Kedua, "
        "panel administrasi berbasis web yang dibungkus menggunakan Electron untuk kebutuhan "
        "desktop operator dinas."
    )
    par(
        "Lapisan logika aplikasi memanfaatkan layanan Supabase yang menyediakan antarmuka "
        "pemrograman (API) untuk menghubungkan aplikasi dengan basis data, mengelola proses "
        "autentikasi pengguna, serta menjalankan fungsi-fungsi khusus seperti pengiriman "
        "notifikasi dan verifikasi kode QR."
    )
    par(
        "Lapisan basis data menggunakan PostgreSQL yang dikelola melalui platform Supabase. "
        "Seluruh data tersimpan secara aman dengan penerapan kebijakan keamanan baris data "
        "(Row Level Security) yang membatasi akses berdasarkan peran pengguna."
    )

    h2("4.2 Fitur Penjadwalan Ulang dan Pencegahan Pemesanan Ganda")
    par(
        "Salah satu fitur penting yang perlu dikuasai operator adalah fitur penjadwalan ulang "
        "(reschedule). Fitur ini memungkinkan operator memindahkan pemesanan dari satu slot waktu "
        "ke slot waktu lain tanpa perlu membatalkan dan membuat pemesanan baru. Sistem secara "
        "otomatis memperbarui status jadwal dan mengirimkan pemberitahuan kepada pemohon."
    )
    par(
        "Untuk mencegah terjadinya pemesanan ganda pada slot waktu yang sama, sistem menggunakan "
        "mekanisme penguncian baris data (row locking) pada saat proses pemesanan berlangsung. "
        "Mekanisme ini memastikan bahwa ketika satu pemohon sedang dalam proses pemesanan suatu "
        "slot, pemohon lain tidak dapat memesan slot yang sama hingga proses pertama selesai."
    )

    h2("4.3 Panel Administrasi dan Peta GIS")
    par(
        "Panel administrasi menyediakan berbagai menu untuk mengelola data pemesanan, memverifikasi "
        "pembayaran, mengelola profil fasilitas olahraga, serta memantau statistik penggunaan. "
        "Salah satu fitur yang cukup penting adalah peta sebaran yang menampilkan lokasi seluruh "
        "sarana olahraga di wilayah Kabupaten Bandung secara visual."
    )
    par(
        "Peta ini menggunakan pustaka Leaflet dan menyediakan beberapa pilihan tampilan, yaitu "
        "peta jalan (CartoDB Voyager), peta terang (CartoDB Positron), dan citra satelit (Esri "
        "World Imagery). Operator dapat menggunakan fitur ini untuk membantu pemohon menemukan "
        "fasilitas alternatif terdekat apabila fasilitas yang diminta sedang tidak tersedia."
    )

    h2("4.4 Data Kepemudaan")
    par(
        "Selain pengelolaan sarana olahraga, sistem SIPELOR BEDAS juga mengintegrasikan database "
        "kepemudaan yang mencakup data Organisasi Kemasyarakatan Pemuda (OKP) dan Karang Taruna, "
        "data Pemuda Pelopor dan Inovator, serta data wirausaha muda binaan (BEDAS Preneur). "
        "Seluruh data tersebut dapat dilihat sebarannya pada peta GIS."
    )

    h2("4.5 Keamanan Sistem")
    par(
        "Sistem SIPELOR BEDAS dilengkapi dengan beberapa lapisan keamanan, antara lain pembatasan "
        "akses berdasarkan peran pengguna, pencatatan riwayat seluruh perubahan data (audit trail), "
        "serta perlindungan aplikasi mobile dari upaya modifikasi tidak sah. Setiap tindakan yang "
        "dilakukan oleh operator, termasuk perubahan jadwal dan verifikasi pembayaran, tercatat "
        "secara otomatis dan tidak dapat dihapus."
    )

    h2("Rangkuman Materi")
    par(
        "Sistem SIPELOR BEDAS terdiri dari tiga lapisan utama yang masing-masing memiliki peran "
        "yang berbeda. Operator perlu menguasai fitur penjadwalan ulang, memahami mekanisme "
        "pencegahan pemesanan ganda, serta memanfaatkan fitur pemetaan GIS untuk membantu "
        "memberikan alternatif fasilitas kepada pemohon."
    )

    h2("Latihan / Aktivitas Pembelajaran")
    par(
        "Buka panel administrasi SIPELOR BEDAS, kemudian lakukan langkah-langkah berikut: "
        "(1) Cari pemesanan yang akan dijadwalkan ulang, (2) Lakukan proses reschedule ke slot "
        "waktu yang tersedia, (3) Periksa apakah pembaruan informasi terkirim ke pemohon, "
        "dan (4) Buka peta GIS, kemudian coba beralih antara tampilan peta jalan dan citra satelit."
    )

    h2("Evaluasi Materi")
    tbl = doc.add_table(rows=3, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Pertanyaan / Tugas", "Kriteria Jawaban / Indikator"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    ev = [
        ("1", "Jelaskan bagaimana sistem SIPELOR mencegah terjadinya dua pemesanan pada slot waktu yang sama.", "Menjelaskan mekanisme penguncian baris data (row locking) dan prosesnya secara sederhana."),
        ("2", "Sebutkan tiga pilihan tampilan peta yang tersedia pada fitur GIS panel administrasi.", "Menyebutkan: peta jalan (CartoDB Voyager), peta terang (CartoDB Positron), dan citra satelit (Esri World Imagery)."),
    ]
    for i, (no, t, k) in enumerate(ev):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = t
        row.cells[2].paragraphs[0].text = k

    doc.add_page_break()

    # ════════════ I. EVALUASI PEMBELAJARAN ════════════
    h1("I. EVALUASI PEMBELAJARAN")
    par(
        "Evaluasi pembelajaran ditujukan untuk mengukur ketercapaian seluruh tujuan instruksional "
        "khusus (TIK 1 sampai TIK 4). Evaluasi dilakukan melalui kombinasi tes pemahaman konsep "
        "dan penilaian unjuk kerja praktik."
    )

    h2("Instrumen Evaluasi")
    tbl = doc.add_table(rows=5, cols=4)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["Kompetensi/TIK", "Bentuk Evaluasi", "Indikator Keberhasilan", "Bobot"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    ev = [
        ("TIK 1", "Tes tertulis / studi kasus", "Ketepatan mengidentifikasi dasar hukum dan ketentuan retribusi", "20%"),
        ("TIK 2", "Tugas analisis", "Ketepatan menjelaskan metode DIF dan justifikasi penetapan tugas kritis", "20%"),
        ("TIK 3", "Praktik / simulasi", "Keterampilan komunikasi dan kelengkapan penyusunan berita acara BA-02", "30%"),
        ("TIK 4", "Praktik laboratorium", "Kecakapan mengoperasikan fitur reschedule dan peta GIS pada panel admin", "30%"),
    ]
    for i, (tk, b, ind, w) in enumerate(ev):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = tk
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[1].paragraphs[0].text = b
        row.cells[2].paragraphs[0].text = ind
        row.cells[3].paragraphs[0].text = w
        row.cells[3].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    h2("Kriteria Ketuntasan")
    par(
        "Peserta dinyatakan tuntas apabila memperoleh nilai akhir minimal 75 dari skala 100. "
        "Peserta yang belum mencapai nilai tersebut diberikan kesempatan untuk mengikuti sesi "
        "pembimbingan tambahan dan evaluasi ulang pada bagian yang belum dikuasai."
    )

    doc.add_page_break()

    # ════════════ J. PENUTUP ════════════
    h1("J. PENUTUP")
    par(
        "Modul ini disusun dengan harapan dapat menjadi bahan pembelajaran yang bermanfaat bagi "
        "aparatur pengelola fasilitas olahraga di lingkungan Dinas Pemuda dan Olahraga Kabupaten "
        "Bandung. Melalui pemahaman yang memadai terhadap regulasi, prosedur penanganan permasalahan "
        "jadwal, dan pengoperasian sistem SIPELOR BEDAS, diharapkan pelayanan kepada masyarakat "
        "dapat dilaksanakan secara lebih tertib, adil, dan dapat dipertanggungjawabkan."
    )
    par(
        "Penyusun menyadari bahwa modul ini masih memerlukan penyempurnaan seiring dengan "
        "perkembangan regulasi dan kebutuhan di lapangan. Masukan dari peserta pelatihan, "
        "fasilitator, dan pihak terkait lainnya sangat diharapkan untuk perbaikan modul "
        "di masa yang akan datang."
    )

    doc.add_page_break()

    # ════════════ K. DAFTAR PUSTAKA ════════════
    h1("K. DAFTAR PUSTAKA")
    tbl = doc.add_table(rows=7, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    for i, t in enumerate(["No.", "Jenis Sumber", "Identitas Referensi"]):
        tbl.rows[0].cells[i].paragraphs[0].text = t
    dp = [
        ("1", "Peraturan perundang-undangan", "Undang-Undang Republik Indonesia Nomor 11 Tahun 2022 tentang Keolahragaan."),
        ("2", "Peraturan perundang-undangan", "Undang-Undang Republik Indonesia Nomor 40 Tahun 2009 tentang Kepemudaan."),
        ("3", "Peraturan perundang-undangan", "Peraturan Presiden Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik."),
        ("4", "Peraturan daerah", "Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah."),
        ("5", "Pedoman teknis", "Dinas Pemuda dan Olahraga Kabupaten Bandung, SOP-04/DISPORA/2026, Penyesuaian Jadwal Penggunaan Fasilitas Olahraga Daerah, 2026."),
        ("6", "Pedoman teknis", "Department of Energy, DOE-HDBK-1078-94, Training Program Handbook — A Systematic Approach to Training, Washington, D.C., 1994."),
    ]
    for i, (no, js, idr) in enumerate(dp):
        row = tbl.rows[i + 1]
        dat_row(row, even=(i % 2 == 1))
        row.cells[0].paragraphs[0].text = no
        row.cells[0].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        row.cells[1].paragraphs[0].text = js
        row.cells[2].paragraphs[0].text = idr

    doc.add_page_break()

    # ════════════ L. LAMPIRAN ════════════
    h1("L. LAMPIRAN")

    h2("Lampiran 1. Format Berita Acara Rekonsiliasi Jadwal (BA-02)")
    par("Format berikut digunakan oleh operator dalam proses penyelesaian bentrok jadwal sesuai ketentuan SOP-04/DISPORA/2026:")
    
    p_ba_box = doc.add_paragraph()
    p_ba_box.paragraph_format.space_before = Pt(6)
    p_ba_box.paragraph_format.space_after = Pt(4)
    p_ba_box.add_run("PEMERINTAH KABUPATEN BANDUNG\nDINAS PEMUDA DAN OLAHRAGA\n").bold = True
    p_ba_box.add_run("Kompleks Pemkab Bandung, Jl. Raya Soreang Km. 17, Soreang\n").font.size = Pt(9.5)
    p_ba_box.add_run("=========================================================================\n").font.size = Pt(8.5)
    p_ba_box.add_run("BERITA ACARA REKONSILIASI PENYESUAIAN JADWAL FASILITAS OLAHRAGA\n").bold = True
    p_ba_box.add_run("Nomor: ...... / BA-02 / DISPORA / 2026\n").italic = True
    
    par("Pada hari ini, ................. Tanggal ...... Bulan .................... Tahun 2026, bertempat di Kantor Dinas Pemuda dan Olahraga Kabupaten Bandung, telah dilakukan kesepakatan penyesuaian jadwal penggunaan sarana olahraga antara pihak-pihak sebagai berikut:")
    
    tbl_ba_pihak = doc.add_table(rows=5, cols=3)
    tbl_ba_pihak.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_ba_pihak.rows[0])
    for i, h in enumerate(["No.", "Uraian Pihak", "Keterangan Data"]):
        tbl_ba_pihak.rows[0].cells[i].paragraphs[0].text = h
    
    ba_rows = [
        ("1", "Pihak Pertama (Pengelola SIPELOR)", "Nama: ....................................................\nNIP / Jabatan: ..........................................\nUnit Kerja: Dinas Pemuda dan Olahraga Kab. Bandung"),
        ("2", "Pihak Kedua (Pemohon / Penyewa)", "Nama Penanggung Jawab: .................................\nNama Instansi / Komunitas: ............................\nNomor Telepon / HP: ...................................."),
        ("3", "Fasilitas & Jadwal Semula", "Fasilitas: ...............................................\nJadwal Terdaftar: Hari ............... Tgl ................. Pukul ............\nKode Booking: ..........................................."),
        ("4", "Alasan Penyesuaian Jadwal", "[ ] Agenda Kedinasan / Protokoler Pemkab Bandung\n[ ] Perawatan Darurat Sarpras Olahraga\n[ ] Kejuaraan / Even Olahraga Resmi Daerah")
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
    r1.cells[1].paragraphs[0].text = "Hari: ......................... Tanggal: .........................\nWaktu: Pukul ................ s.d. ................ WIB\nFasilitas: ....................................................."
    
    r2 = tbl_ba_hsl.rows[2]
    dat_row(r2, even=True)
    r2.cells[0].paragraphs[0].text = "Kompensasi / Fasilitas Tambahan"
    r2.cells[1].paragraphs[0].text = "[ ] Penambahan durasi penggunaan 1 jam pada sesi berikutnya\n[ ] Voucher penggunaan lapangan pendukung tanpa biaya tambahan\n[ ] Penyesuaian tata usaha retribusi daerah sesuai ketentuan"

    par("Demikian Berita Acara ini dibuat dalam rangkap 2 (dua) bermeterai cukup dan memiliki kekuatan hukum yang sama untuk dipergunakan sebagaimana mestinya.")

    tbl_ttd_ba = doc.add_table(rows=2, cols=3)
    tbl_ttd_ba.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl_ttd_ba.rows[0])
    tbl_ttd_ba.rows[0].cells[0].paragraphs[0].text = "PIHAK PERTAMA (Operator)"
    tbl_ttd_ba.rows[0].cells[1].paragraphs[0].text = "PIHAK KEDUA (Pemohon)"
    tbl_ttd_ba.rows[0].cells[2].paragraphs[0].text = "MENGETAHUI (Kabid Sarpras)"
    r_ba = tbl_ttd_ba.rows[1]
    dat_row(r_ba, even=False)
    r_ba.cells[0].paragraphs[0].text = "\n\n\n\n( Rama Agimulia, S.Kom. )\nNIP. DISPORA Kab. Bandung"
    r_ba.cells[1].paragraphs[0].text = "\n\n\n\n( ............................................ )\nPenanggung Jawab Kegiatan"
    r_ba.cells[2].paragraphs[0].text = "\n\n\n\n( ............................................ )\nNIP."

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

    par("\nLK 2: Perumusan Indikator Hasil Belajar (Format ABCD)")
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

    par("\nLK 3: Matriks Kurikulum Materi Pokok dan Alokasi Jam Pelajaran (JP)")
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

    par("\nLK 4: Lembar Kerja Simulasi Studi Kasus Lapangan")
    par("Skenario: Pada hari Jumat pukul 14.00 WIB, terbit Surat Perintah Tugas dari Sekretaris Daerah untuk penggunaan Lapangan Utama Stadion Si Jalak Harupat pada hari Minggu pagi pukul 06.00–12.00 WIB untuk kegiatan Apel Siaga Bencana Daerah. Sementara itu, pada jadwal tersebut telah terdaftar dan terbayar lunas sewa pemakaian oleh Komunitas Sepak Bola Alumni SMA. Sebagai operator SIPELOR, lakukan langkah-langkah penanganan:")
    par("1. Identifikasi status hukum pemesanan dan skala prioritas kegiatan berdasarkan Perda No. 1/2024 dan SOP-04/DISPORA/2026.\n2. Susun narasi komunikasi telepon/tatap muka yang santun dan solutif kepada perwakilan penyewa.\n3. Siapkan opsi kompensasi (pemindahan jadwal ke slot berikutnya / lapangan latihan pendukung / voucher durasi tambahan).\n4. Lengkapi draft formulir Berita Acara Rekonsiliasi Jadwal (BA-02) secara lengkap.")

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
        r.cells[3].paragraphs[0].text = c4

    h2("Lampiran 4. Lembar Pengesahan Modul Pelatihan")
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(12)
    p.add_run("LEMBAR PENGESAHAN\n").bold = True
    p.add_run("MODUL PELATIHAN PENGELOLAAN SIPELOR BEDAS\n\n").italic = True

    tbl = doc.add_table(rows=2, cols=3)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr_row(tbl.rows[0])
    tbl.rows[0].cells[0].paragraphs[0].text = "Disusun Oleh:"
    tbl.rows[0].cells[1].paragraphs[0].text = "Diverifikasi Oleh:"
    tbl.rows[0].cells[2].paragraphs[0].text = "Disahkan Oleh:"
    r = tbl.rows[1]
    dat_row(r)
    r.cells[0].paragraphs[0].text = "\n\n\n\nRama Agimulia, S.Kom.\nOperator Layanan Operasional\nDISPORA Kab. Bandung"
    r.cells[1].paragraphs[0].text = "\n\n\n\n(___________________________)\nKabid Sarana dan Prasarana\nNIP."
    r.cells[2].paragraphs[0].text = "\n\n\n\nH. Erwin Rinaldi, S.Sos., M.Si.\nKepala Dinas Pemuda dan Olahraga\nNIP. 19700512 199603 1 004"

    # Simpan
    out = os.path.abspath("docs/MODUL_PELATIHAN_SIPELOR_BEDAS_NATURAL.docx")
    doc.save(out)
    print(f"Selesai: {out}")

if __name__ == '__main__':
    create_module()
