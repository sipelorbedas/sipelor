# -*- coding: utf-8 -*-
"""
Generator Laporan Perubahan 2 Minggu Terakhir SIPELOR BEDAS PDF
Periode: 23 September 2026 s/d 07 Oktober 2026
Dinas Pemuda dan Olahraga (DISPORA) Kabupaten Bandung
"""

import os
import sys
from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.lib.units import cm, mm
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak, KeepTogether, HRFlowable
)
from reportlab.pdfgen import canvas

PRIMARY_COLOR = colors.HexColor("#1A365D")    # Deep Navy
SECONDARY_COLOR = colors.HexColor("#0D9488")  # Teal Bedas
ACCENT_GREEN = colors.HexColor("#059669")     # Emerald Green
ACCENT_AMBER = colors.HexColor("#D97706")     # Amber
NEUTRAL_DARK = colors.HexColor("#1F2937")     # Dark Charcoal
NEUTRAL_LIGHT = colors.HexColor("#F8FAFC")    # Slate Light BG
BORDER_COLOR = colors.HexColor("#E2E8F0")     # Light Border


class NumberedCanvas(canvas.Canvas):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._saved_page_states = []

    def showPage(self):
        self._saved_page_states.append(dict(self.__dict__))
        self._startPage()

    def save(self):
        num_pages = len(self._saved_page_states)
        for state in self._saved_page_states:
            self.__dict__.update(state)
            self.draw_decorations(num_pages)
            super().showPage()
        super().save()

    def draw_decorations(self, total_pages):
        self.saveState()
        page_w, page_h = A4

        # Header (Mulai halaman 2)
        if self._pageNumber > 1:
            self.setFont("Helvetica-Bold", 8)
            self.setFillColor(PRIMARY_COLOR)
            self.drawString(20 * mm, page_h - 12 * mm, "DISPORA KABUPATEN BANDUNG")
            self.setFont("Helvetica", 8)
            self.setFillColor(colors.HexColor("#64748B"))
            self.drawString(65 * mm, page_h - 12 * mm, "|   Laporan Perubahan 2 Minggu Terakhir (23 Sep - 07 Okt 2026)")

            self.setStrokeColor(BORDER_COLOR)
            self.setLineWidth(0.6)
            self.line(20 * mm, page_h - 14 * mm, page_w - 20 * mm, page_h - 14 * mm)

        # Footer
        self.setStrokeColor(BORDER_COLOR)
        self.setLineWidth(0.6)
        self.line(20 * mm, 16 * mm, page_w - 20 * mm, 16 * mm)

        self.setFont("Helvetica", 8)
        self.setFillColor(colors.HexColor("#64748B"))
        self.drawString(
            20 * mm, 11 * mm,
            "Dokumen Resmi - Hak Cipta © 2026 Dinas Pemuda dan Olahraga Kabupaten Bandung. Rahasia Internal."
        )

        page_str = f"Halaman {self._pageNumber} dari {total_pages}"
        self.drawRightString(page_w - 20 * mm, 11 * mm, page_str)
        self.restoreState()


def build_pdf(filename):
    doc = SimpleDocTemplate(
        filename,
        pagesize=A4,
        leftMargin=20 * mm,
        rightMargin=20 * mm,
        topMargin=20 * mm,
        bottomMargin=22 * mm
    )

    styles = getSampleStyleSheet()

    title_style = ParagraphStyle(
        'DocTitle',
        parent=styles['Heading1'],
        fontName='Helvetica-Bold',
        fontSize=15,
        leading=19,
        textColor=PRIMARY_COLOR,
        spaceAfter=3
    )

    subtitle_style = ParagraphStyle(
        'DocSubTitle',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=9,
        leading=13,
        textColor=colors.HexColor("#475569"),
        spaceAfter=8
    )

    h1_style = ParagraphStyle(
        'SectionHeading',
        parent=styles['Heading2'],
        fontName='Helvetica-Bold',
        fontSize=11.5,
        leading=15,
        textColor=PRIMARY_COLOR,
        spaceBefore=8,
        spaceAfter=4,
        keepWithNext=True
    )

    h2_style = ParagraphStyle(
        'SubSectionHeading',
        parent=styles['Heading3'],
        fontName='Helvetica-Bold',
        fontSize=9.5,
        leading=13,
        textColor=SECONDARY_COLOR,
        spaceBefore=6,
        spaceAfter=3,
        keepWithNext=True
    )

    body_style = ParagraphStyle(
        'BodyDark',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=8.5,
        leading=12.5,
        textColor=NEUTRAL_DARK,
        spaceAfter=4
    )

    bullet_style = ParagraphStyle(
        'BulletItem',
        parent=body_style,
        leftIndent=10,
        firstLineIndent=-7,
        spaceAfter=2.5
    )

    table_header_style = ParagraphStyle(
        'TableHeader',
        fontName='Helvetica-Bold',
        fontSize=8,
        leading=10,
        textColor=colors.white,
        alignment=1
    )

    table_cell_style = ParagraphStyle(
        'TableCell',
        fontName='Helvetica',
        fontSize=7.5,
        leading=10,
        textColor=NEUTRAL_DARK
    )

    table_cell_bold = ParagraphStyle(
        'TableCellBold',
        fontName='Helvetica-Bold',
        fontSize=7.5,
        leading=10,
        textColor=NEUTRAL_DARK
    )

    tag_success_style = ParagraphStyle(
        'TagSuccess',
        fontName='Helvetica-Bold',
        fontSize=7,
        leading=9,
        textColor=ACCENT_GREEN,
        alignment=1
    )

    tag_amber_style = ParagraphStyle(
        'TagAmber',
        fontName='Helvetica-Bold',
        fontSize=7,
        leading=9,
        textColor=ACCENT_AMBER,
        alignment=1
    )

    story = []

    # ==========================================
    # HALAMAN 1: IDENTITAS & REKAP PERUBAHAN
    # ==========================================
    kop_data = [
        [
            Paragraph("<b>PEMERINTAH KABUPATEN BANDUNG</b><br/>"
                      "<font size=11.5><b>DINAS PEMUDA DAN OLAHRAGA (DISPORA)</b></font><br/>"
                      "<font size=7.5 color='#475569'>Kompleks Stadion Si Jalak Harupat, Kutawaringin, Kabupaten Bandung, Jawa Barat<br/>"
                      "Website: dispora.bandungkab.go.id | Email: dispora@bandungkab.go.id</font>",
                      ParagraphStyle('KopText', parent=styles['Normal'], alignment=1, leading=12))
        ]
    ]
    kop_table = Table(kop_data, colWidths=[170 * mm])
    kop_table.setStyle(TableStyle([
        ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 1),
    ]))
    story.append(kop_table)
    story.append(Spacer(1, 1.5 * mm))
    story.append(HRFlowable(width="100%", thickness=1.8, color=PRIMARY_COLOR, spaceAfter=1))
    story.append(HRFlowable(width="100%", thickness=0.5, color=PRIMARY_COLOR, spaceAfter=6))

    story.append(Paragraph("LAPORAN PERUBAHAN & PERKEMBANGAN SISTEM (CHANGELOG)", title_style))
    story.append(Paragraph(
        "<b>Sistem Informasi Pengelolaan Elektronik Olahraga (SIPELOR BEDAS)</b><br/>"
        "Rekapitulasi Pembaruan Dua Minggu Terakhir: <b>23 September 2026 s/d 07 Oktober 2026</b>",
        subtitle_style
    ))

    meta_data = [
        [
            Paragraph("<b>Nomor Laporan:</b> DISPORA-SIPELOR/CHG-REP/2026/X-14D", table_cell_style),
            Paragraph("<b>Periode Evaluasi:</b> 23 September – 07 Oktober 2026 (14 Hari)", table_cell_style),
        ],
        [
            Paragraph("<b>Penyusun:</b> Tim Teknis & Pengembang SIPELOR BEDAS", table_cell_style),
            Paragraph("<b>Versi Aplikasi:</b> v1.1.0 (Sebelumnya) → <b>v1.2.0 (Saat Ini)</b>", table_cell_style),
        ],
        [
            Paragraph("<b>Ruang Lingkup:</b> Mobile App, Layanan Keamanan, & Dokumentasi", table_cell_style),
            Paragraph("<b>Status Verifikasi:</b> <font color='#059669'><b>SEMUA TUGAS SELESAI (100%)</b></font>", table_cell_style),
        ]
    ]
    meta_table = Table(meta_data, colWidths=[95 * mm, 75 * mm])
    meta_table.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), NEUTRAL_LIGHT),
        ('BOX', (0, 0), (-1, -1), 0.6, BORDER_COLOR),
        ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
        ('TOPPADDING', (0, 0), (-1, -1), 3),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 3),
        ('LEFTPADDING', (0, 0), (-1, -1), 6),
        ('RIGHTPADDING', (0, 0), (-1, -1), 6),
    ]))
    story.append(meta_table)
    story.append(Spacer(1, 3 * mm))

    # 1. RINGKASAN PERKEMBANGAN DUA MINGGU
    story.append(Paragraph("1. Ringkasan Eksekutif Perkembangan Dua Minggu", h1_style))
    story.append(Paragraph(
        "Dalam rentang waktu 2 minggu terakhir (23 September – 07 Oktober 2026), pengembangan aplikasi SIPELOR BEDAS "
        "berfokus pada dua tahapan utama: <b>(1) Penyelesaian Fitur Layanan Pengguna & Modul Turnamen Bupati Cup</b> "
        "pada minggu ke-1, serta <b>(2) Penguatan Keamanan Siber Menyeluruh, Rotasi SSL Pinning, dan Modernisasi 45 Dependensi</b> "
        "pada minggu ke-2 hingga hari ini.",
        body_style
    ))
    story.append(Paragraph(
        "Seluruh pembaruan telah teruji dengan baik dan tidak menimbulkan konflik fungsional maupun penurunan performa. "
        "Aplikasi saat ini telah mencapai versi **1.2.0** yang stabil, aman, dan siap pakai.",
        body_style
    ))
    story.append(Spacer(1, 2 * mm))

    # 2. TIMELINE PERUBAHAN
    story.append(Paragraph("2. Linimasa Perkembangan (Timeline Perubahan)", h1_style))

    timeline_data = [
        [
            Paragraph("Tanggal Pelaksanaan", table_header_style),
            Paragraph("Fokus Kegiatan", table_header_style),
            Paragraph("Komponen / Modul yang Diperbarui", table_header_style),
            Paragraph("Dampak & Hasil", table_header_style),
        ],
        [
            Paragraph("<b>23 September 2026</b><br/>(Minggu Ke-1)", table_cell_bold),
            Paragraph("<b>Fitur Turnamen & Modul Panduan</b>", table_cell_style),
            Paragraph(
                "• Integrasi modul Turnamen Bupati Cup (pendaftaran tim, bagan pertandingan)<br/>"
                "• Pembuatan Buku Saku Panduan Digital (<code>Buku_Saku_Panduan_SIPELOR_BEDAS.pdf</code>)<br/>"
                "• Penyempurnaan alur e-Tiket & konfirmasi booking",
                table_cell_style
            ),
            Paragraph("Layanan kejuaraan keolahragaan siap pakai; panduan resmi terbit.", tag_success_style),
        ],
        [
            Paragraph("<b>23 - 28 September 2026</b><br/>(Minggu Ke-1)", table_cell_bold),
            Paragraph("<b>Diagnostik & Antarmuka Layanan</b>", table_cell_style),
            Paragraph(
                "• Penambahan panel diagnostik: Memory Leak Detector & Performance Monitor<br/>"
                "• Pembaruan tata letak UI Splash Screen, Role Check, dan Otentikasi Pengguna<br/>"
                "• Penyempurnaan menu Help FAQ dan Terms of Service",
                table_cell_style
            ),
            Paragraph("Stabilitas memori meningkat; navigasi pengguna lebih intuitif.", tag_success_style),
        ],
        [
            Paragraph("<b>07 Oktober 2026</b><br/>(Hari Ini / Minggu Ke-2)", table_cell_bold),
            Paragraph("<b>Rotasi SSL & Keamanan Siber</b>", table_cell_style),
            Paragraph(
                "• Rotasi 3-Tier SSL Pinning (Leaf GTS WE1, Intermediate, Root CA)<br/>"
                "• Pengaktifan native Android pinning di <code>network_security_config.xml</code><br/>"
                "• Penjadwalan review otomatis (10 November 2026) via script monitoring",
                table_cell_style
            ),
            Paragraph("Koneksi backend aman dari MITM; bebas risiko mati mendadak.", tag_success_style),
        ],
        [
            Paragraph("<b>07 Oktober 2026</b><br/>(Hari Ini / Minggu Ke-2)", table_cell_bold),
            Paragraph("<b>Modernisasi Dependensi & Hardening</b>", table_cell_style),
            Paragraph(
                "• Pembaruan 45 dependensi (Supabase v2.18, Sentry v9.30, Dio v5.11, dll.)<br/>"
                "• Perbaikan enkripsi berkas kosong AES-256 (<code>FileEncryptionService</code>)<br/>"
                "• Koreksi moderasi konten (anti-false positive) & migrasi Voice Search",
                table_cell_style
            ),
            Paragraph("0 error kompilasi; 50/50 test unit keamanan lulus 100%.", tag_success_style),
        ],
    ]
    timeline_table = Table(timeline_data, colWidths=[32 * mm, 38 * mm, 66 * mm, 34 * mm])
    timeline_table.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), PRIMARY_COLOR),
        ('ALIGN', (0, 0), (-1, 0), 'CENTER'),
        ('VALIGN', (0, 0), (-1, -1), 'TOP'),
        ('GRID', (0, 0), (-1, -1), 0.5, BORDER_COLOR),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, NEUTRAL_LIGHT]),
        ('TOPPADDING', (0, 0), (-1, -1), 3),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 3),
        ('LEFTPADDING', (0, 0), (-1, -1), 4),
        ('RIGHTPADDING', (0, 0), (-1, -1), 4),
    ]))
    story.append(timeline_table)
    story.append(PageBreak())

    # ==========================================
    # HALAMAN 2: RINCIAN PERUBAHAN PER SEKTOR
    # ==========================================
    story.append(Paragraph("3. Rincian Pembaruan Berdasarkan Modul Sistem", h1_style))

    story.append(Paragraph("A. Modul Keamanan Jaringan & Sertifikat SSL", h2_style))
    story.append(Paragraph(
        "• <b>Ekstraksi Sertifikat Live Supabase:</b> Mengekstrak SPKI fingerprint SHA-256 dari endpoint "
        "<code>gbhprmibbcqfwjgrkfzq.supabase.co:443</code>.<br/>"
        "• <b>Multi-Tier Certificate Pins:</b> Dikonfigurasi 3 lapisan pin redundan:<br/>"
        "  - <i>Leaf Pin (Utama):</i> <code>sha256/yyBDqvMo9Jc2CwnVJBDj8TE8u5xHielbUS/+h7VM2xs=</code> (Exp: 24 Nov 2026)<br/>"
        "  - <i>Intermediate WE1 Pin:</i> <code>sha256/kIdp6NNEd8wsugYyyIYFsi1ylMCED3hZbSR8ZFsa/A4=</code> (Exp: 2029)<br/>"
        "  - <i>Root CA GTS R1 Pin:</i> <code>sha256/mEflZT5enoR1FuXLgYYGqnVEoZvmf9c2bVBpiOjYQ0c=</code> (Exp: 2028)<br/>"
        "• <b>Penyelarasan Konfigurasi Native OS:</b> Pin-set pada <code>network_security_config.xml</code> yang semula nonaktif "
        "kini diaktifkan dengan <code>cleartextTrafficPermitted=\"false\"</code>.<br/>"
        "• <b>Skrip Verifikasi Mandiri:</b> Peningkatan skrip <code>SSL_CERTIFICATE_MONTHLY_CHECK.sh</code> dengan deteksi SPKI otomatis.",
        bullet_style
    ))
    story.append(Spacer(1, 3 * mm))

    story.append(Paragraph("B. Modul Dependensi & Kepatuhan Platform (Target SDK 36)", h2_style))
    story.append(Paragraph(
        "• <b>45 Paket Dependensi Diperbarui:</b> Peningkatan versi tanpa konflik, meliputi pustaka otentikasi "
        "(<code>supabase_flutter</code>, <code>local_auth</code>), telemetri (<code>sentry_flutter</code>), "
        "penyimpanan aman (<code>flutter_secure_storage</code>), dan jaringan (<code>dio</code>, <code>connectivity_plus</code>).<br/>"
        "• <b>Kepatuhan Android 15 & Play Store:</b> Konfigurasi SDK disesuaikan ke standar terbaru Google Play Store 2026.<br/>"
        "• <b>Modernisasi Voice Search:</b> Migrasi dari opsi deprecated <code>speech_to_text</code> ke <code>SpeechListenOptions</code>.",
        bullet_style
    ))
    story.append(Spacer(1, 3 * mm))

    story.append(Paragraph("C. Penguatan Kode & Perbaikan Kestabilan (Code Hardening)", h2_style))
    story.append(Paragraph(
        "• <b>File Encryption Service:</b> Penanganan berkas 0-byte diperbaiki sehingga tidak lagi memicu <code>RangeError: -16</code>.<br/>"
        "• <b>Content Moderation Service:</b> Koreksi logika validasi agar teks kosong/spasi tidak dianggap sebagai pelanggaran konten.<br/>"
        "• <b>Proteksi Asynchronous UI:</b> Penambahan penjaga <code>context.mounted</code> pada <code>AuthGuard</code> dan "
        "<code>HomeHeader</code> guna mencegah unhandled exceptions.<br/>"
        "• <b>Pembersihan Log Konsol:</b> Penguncian perintah <code>print()</code> di balik kondisi <code>kDebugMode</code> pada production build.",
        bullet_style
    ))
    story.append(Spacer(1, 3 * mm))

    story.append(Paragraph("D. Modul Turnamen & Fitur Pengguna (Minggu Sebelumnya)", h2_style))
    story.append(Paragraph(
        "• <b>Turnamen Bupati Cup:</b> Layar pendaftaran tim, jadwal pertandingan, dan visualisasi bagan turnamen.<br/>"
        "• <b>Buku Saku Panduan Pengguna:</b> Diterbitkan dokumen panduan digital resmi DISPORA Kabupaten Bandung.<br/>"
        "• <b>Peningkatan Fitur e-Tiket:</b> Format QR Code tiket booking gelanggang olahraga diperbarui untuk kemudahan verifikasi petugas.",
        bullet_style
    ))
    story.append(PageBreak())

    # ==========================================
    # HALAMAN 3: MATRIKS BERKAS, HASIL UJI, PENGESAHAN
    # ==========================================
    story.append(Paragraph("4. Rekapitulasi Berkas yang Diubah / Dihasilkan", h1_style))

    files_data = [
        [
            Paragraph("Lokasi Berkas", table_header_style),
            Paragraph("Jenis Berkas", table_header_style),
            Paragraph("Tindakan / Perubahan", table_header_style),
            Paragraph("Tanggal", table_header_style),
        ],
        [
            Paragraph("<code>lib/config/ssl_config.dart</code>", table_cell_bold),
            Paragraph("Konfigurasi Dart", table_cell_style),
            Paragraph("Pembaruan 3-tier SSL pins & tanggal evaluasi", table_cell_style),
            Paragraph("07 Okt 2026", table_cell_style),
        ],
        [
            Paragraph("<code>android/.../network_security_config.xml</code>", table_cell_bold),
            Paragraph("XML Native", table_cell_style),
            Paragraph("Aktivasi pin-set Android OS & non-cleartext", table_cell_style),
            Paragraph("07 Okt 2026", table_cell_style),
        ],
        [
            Paragraph("<code>pubspec.yaml</code> & <code>pubspec.lock</code>", table_cell_bold),
            Paragraph("Dependensi", table_cell_style),
            Paragraph("Modernisasi 45 paket pustaka pendukung", table_cell_style),
            Paragraph("07 Okt 2026", table_cell_style),
        ],
        [
            Paragraph("<code>lib/services/file_encryption_service.dart</code>", table_cell_bold),
            Paragraph("Layanan Keamanan", table_cell_style),
            Paragraph("Perbaikan enkripsi berkas kosong (AES-256)", table_cell_style),
            Paragraph("07 Okt 2026", table_cell_style),
        ],
        [
            Paragraph("<code>lib/services/content_moderation_service.dart</code>", table_cell_bold),
            Paragraph("Layanan Keamanan", table_cell_style),
            Paragraph("Koreksi moderasi teks anti-SARA", table_cell_style),
            Paragraph("07 Okt 2026", table_cell_style),
        ],
        [
            Paragraph("<code>SECURITY.md</code> & Berkas Panduan (Docs)", table_cell_bold),
            Paragraph("Dokumentasi", table_cell_style),
            Paragraph("Changelog v1.2.0 & SOP rotasi berkala", table_cell_style),
            Paragraph("07 Okt 2026", table_cell_style),
        ],
        [
            Paragraph("<code>lib/screens/tournament/bupati_cup_screen.dart</code>", table_cell_bold),
            Paragraph("Antarmuka Layanan", table_cell_style),
            Paragraph("Modul turnamen & registrasi kejuaraan", table_cell_style),
            Paragraph("23 Sep 2026", table_cell_style),
        ],
        [
            Paragraph("<code>Buku_Saku_Panduan_SIPELOR_BEDAS.pdf</code>", table_cell_bold),
            Paragraph("Dokumen Panduan", table_cell_style),
            Paragraph("Buku saku panduan operasional pengguna", table_cell_style),
            Paragraph("23 Sep 2026", table_cell_style),
        ],
    ]
    files_table = Table(files_data, colWidths=[55 * mm, 25 * mm, 62 * mm, 28 * mm])
    files_table.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), PRIMARY_COLOR),
        ('ALIGN', (0, 0), (-1, 0), 'CENTER'),
        ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
        ('GRID', (0, 0), (-1, -1), 0.5, BORDER_COLOR),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, NEUTRAL_LIGHT]),
        ('TOPPADDING', (0, 0), (-1, -1), 2.5),
        ('BOTTOMPADDING', (0, 0), (-1, -1), 2.5),
        ('LEFTPADDING', (0, 0), (-1, -1), 4),
        ('RIGHTPADDING', (0, 0), (-1, -1), 4),
    ]))
    story.append(files_table)
    story.append(Spacer(1, 4 * mm))

    # 5. HASIL VERIFIKASI AKHIR
    story.append(Paragraph("5. Hasil Verifikasi Kualitas Akhir", h1_style))
    story.append(Paragraph(
        "• <b>Analisis Statis Kode (Flutter Analyze):</b> <code>0 Error Kompilasi</code> pada seluruh direktori <code>lib/</code>.<br/>"
        "• <b>Unit Test Keamanan:</b> <code>50/50 Skenario Lulus (100%)</code> meliputi SSL Pinning, Secure Storage, Enkripsi AES-256, dan Moderasi Konten.<br/>"
        "• <b>Konektivitas Jaringan:</b> Teruji aman dan terhubung lancar ke backend Supabase.",
        bullet_style
    ))
    story.append(Spacer(1, 3.5 * mm))

    # 6. RENCANA PENGEMBANGAN BERIKUTNYA
    story.append(Paragraph("6. Rencana Pengembangan Berikutnya (Roadmap)", h1_style))
    story.append(Paragraph(
        "• <b>Home Screen Section Tiket:</b> Penambahan section widget tiket aktif di beranda (Home Screen) "
        "aplikasi mobile agar warga dapat langsung melihat tiket aktif, QR Code check-in cepat, dan status booking tanpa harus masuk ke menu riwayat.<br/>"
        "• <b>Admin Terpisah Pemesanan Tiket:</b> Pembangunan sub-portal admin khusus pemesanan tiket dan operasional loket/pintu gerbang "
        "stadion (SOR Si Jalak Harupat). Dilengkapi scanner barcode/QR, validasi kuota penonton, verifikasi status pembayaran real-time, "
        "serta isolasi hak akses dari master admin Dispora.",
        bullet_style
    ))
    story.append(Spacer(1, 3.5 * mm))

    # 7. LEMBAR PENGESAHAN
    story.append(KeepTogether([
        Paragraph("7. Lembar Pengesahan Laporan Dua Mingguan", h1_style),
        Spacer(1, 3 * mm),
        Table([
            [
                Paragraph("<b>Disusun dan Dilaporkan Oleh:</b><br/>"
                          "Tim Teknis & Pengembang<br/>"
                          "Aplikasi SIPELOR BEDAS<br/><br/><br/><br/>"
                          "<u><b>TIM TEKNIS IT SIPELOR</b></u><br/>"
                          "Tanggal: 07 Oktober 2026",
                          ParagraphStyle('Sig1', parent=body_style, alignment=0)),
                Paragraph("<b>Mengetahui dan Mengesahkan:</b><br/>"
                          "Dinas Pemuda dan Olahraga (DISPORA)<br/>"
                          "Pemerintah Kabupaten Bandung<br/><br/><br/><br/>"
                          "<u><b>KEPALA DINAS PEMUDA DAN OLAHRAGA</b></u><br/>"
                          "Kabupaten Bandung",
                          ParagraphStyle('Sig2', parent=body_style, alignment=0))
            ]
        ], colWidths=[85 * mm, 85 * mm], style=[
            ('VALIGN', (0, 0), (-1, -1), 'TOP'),
            ('TOPPADDING', (0, 0), (-1, -1), 2),
            ('BOTTOMPADDING', (0, 0), (-1, -1), 2),
            ('LEFTPADDING', (0, 0), (-1, -1), 0),
            ('RIGHTPADDING', (0, 0), (-1, -1), 0),
        ])
    ]))

    doc.build(story, canvasmaker=NumberedCanvas)
    print(f"[SUCCESS] Dokumen laporan dua mingguan berhasil dibuat: {filename}")


if __name__ == '__main__':
    output_filename = "LAPORAN_PERUBAHAN_DUA_MINGGU_TERAKHIR_SIPELOR_BEDAS.pdf"
    if len(sys.argv) > 1:
        output_filename = sys.argv[1]
    build_pdf(output_filename)
