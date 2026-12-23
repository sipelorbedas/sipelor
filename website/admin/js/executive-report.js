// ─────────────────────────────────────────────────────
// EXECUTIVE REPORT & GIS HELPER — SIPELOR BEDAS
// Dinas Pemuda dan Olahraga Kabupaten Bandung
// ─────────────────────────────────────────────────────

// Master Koordinat 31 Kecamatan se-Kabupaten Bandung
const KECAMATAN_COORDINATES = {
  "Soreang": [-7.0326, 107.5186],
  "Kutawaringin": [-6.9935, 107.5256],
  "Margahayu": [-6.9654, 107.5689],
  "Katapang": [-7.0092, 107.5683],
  "Banjaran": [-7.0456, 107.5891],
  "Baleendah": [-6.9984, 107.6256],
  "Dayeuhkolot": [-6.9856, 107.6241],
  "Bojongsoang": [-6.9741, 107.6532],
  "Cangkuang": [-7.0278, 107.5412],
  "Cimaung": [-7.0945, 107.5489],
  "Pangalengan": [-7.1723, 107.5712],
  "Ciwidey": [-7.0891, 107.4682],
  "Pasirjambu": [-7.0782, 107.4891],
  "Rancabali": [-7.1354, 107.4128],
  "Pameungpeuk": [-7.0189, 107.6012],
  "Arjasari": [-7.0654, 107.6289],
  "Ciparay": [-7.0382, 107.6984],
  "Pacet": [-7.0894, 107.7215],
  "Kertasari": [-7.1982, 107.6894],
  "Majalaya": [-7.0512, 107.7541],
  "Solokanjeruk": [-7.0245, 107.7412],
  "Paseh": [-7.0745, 107.7812],
  "Ibun": [-7.1215, 107.7984],
  "Cicalengka": [-6.9812, 107.8345],
  "Cikancung": [-7.0215, 107.8145],
  "Nagreg": [-7.0289, 107.8912],
  "Rancaekek": [-6.9682, 107.7654],
  "Cileunyi": [-6.9382, 107.7389],
  "Cilengkrang": [-6.8912, 107.7125],
  "Cimenyan": [-6.8643, 107.6543],
  "Margaasih": [-6.9456, 107.5412]
};

/**
 * Format tanggal Indonesia: contoh "07 November 2026"
 */
function getIndonesianDateString(date = new Date()) {
  const months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  const d = date.getDate().toString().padStart(2, '0');
  const m = months[date.getMonth()];
  const y = date.getFullYear();
  return `${d} ${m} ${y}`;
}

/**
 * Buka Jendela Cetak Laporan Eksekutif Berkop Resmi DISPORA
 */
function printExecutiveReport({
  title = 'LAPORAN EKSEKUTIF SATU DATA',
  subtitle = 'Dinas Pemuda dan Olahraga Kabupaten Bandung',
  docNumber = '000.1.2/DISPORA-BEDAS/SATUDATA/2026',
  kpis = [],
  headers = [],
  rows = [],
  signatureTitle = 'Kepala Dinas Pemuda dan Olahraga Kabupaten Bandung',
  signatureName = 'H. ERWIN RINALDI, S.Sos., M.Si.',
  signatureNip = 'Pembina Utama Muda, IV/c | NIP. 19700512 199603 1 004'
}) {
  const tanggalStr = getIndonesianDateString();

  const kpiHtml = kpis.length > 0 ? `
    <div style="display:flex;gap:12px;margin:20px 0;justify-content:space-between;">
      ${kpis.map(k => `
        <div style="flex:1;border:1px solid #cbd5e1;border-radius:6px;padding:10px 14px;background:#f8fafc;text-align:center;">
          <div style="font-size:11px;color:#64748b;font-weight:600;text-transform:uppercase;">${k.label}</div>
          <div style="font-size:20px;font-weight:800;color:#0f172a;margin:4px 0;">${k.value}</div>
          <div style="font-size:10px;color:#475569;">${k.sub || ''}</div>
        </div>
      `).join('')}
    </div>
  ` : '';

  const tableHeaderHtml = headers.map(h => `
    <th style="border:1px solid #475569;padding:7px 8px;background:#e2e8f0;font-size:11px;text-align:${h.align || 'left'};font-weight:700;color:#0f172a;">
      ${h.label}
    </th>
  `).join('');

  const tableRowsHtml = rows.map((r, idx) => `
    <tr style="background:${idx % 2 === 0 ? '#ffffff' : '#f8fafc'};">
      <td style="border:1px solid #94a3b8;padding:6px 8px;font-size:11px;text-align:center;color:#0f172a;">${idx + 1}</td>
      ${r.map((c, cIdx) => `
        <td style="border:1px solid #94a3b8;padding:6px 8px;font-size:11px;color:#0f172a;text-align:${headers[cIdx + 1]?.align || 'left'};">
          ${c}
        </td>
      `).join('')}
    </tr>
  `).join('');

  const html = `
    <!DOCTYPE html>
    <html lang="id">
    <head>
      <meta charset="UTF-8">
      <title>${title} — DISPORA Kabupaten Bandung</title>
      <style>
        @page {
          size: A4 portrait;
          margin: 15mm 15mm 15mm 15mm;
        }
        body {
          font-family: Arial, Helvetica, sans-serif;
          color: #000;
          background: #fff;
          margin: 0;
          padding: 10px 20px;
          -webkit-print-color-adjust: exact;
          print-color-adjust: exact;
        }
        .kop-table {
          width: 100%;
          border-bottom: 3px double #000;
          padding-bottom: 8px;
          margin-bottom: 16px;
        }
        .kop-logo {
          width: 80px;
          text-align: center;
          vertical-align: middle;
        }
        .kop-logo img {
          max-width: 75px;
          height: auto;
        }
        .kop-text {
          text-align: center;
          vertical-align: middle;
          line-height: 1.25;
        }
        .kop-pemkab {
          font-size: 15px;
          font-weight: bold;
          letter-spacing: 1px;
        }
        .kop-dinas {
          font-size: 18px;
          font-weight: 900;
          letter-spacing: 1.5px;
          margin: 3px 0;
        }
        .kop-alamat {
          font-size: 10.5px;
          color: #222;
        }
        .doc-title {
          text-align: center;
          font-size: 14px;
          font-weight: 800;
          text-transform: uppercase;
          letter-spacing: 0.5px;
          margin-top: 10px;
          text-decoration: underline;
        }
        .doc-nomor {
          text-align: center;
          font-size: 11px;
          margin-top: 2px;
          margin-bottom: 14px;
          color: #333;
        }
        table.data-table {
          width: 100%;
          border-collapse: collapse;
          margin-top: 10px;
        }
        .signature-section {
          margin-top: 30px;
          display: flex;
          justify-content: flex-end;
          page-break-inside: avoid;
        }
        .signature-box {
          width: 320px;
          text-align: center;
          font-size: 11.5px;
          line-height: 1.4;
        }
        @media print {
          .no-print { display: none !important; }
        }
      </style>
    </head>
    <body>
      <div class="no-print" style="background:#f1f5f9;padding:12px;margin-bottom:15px;border-radius:6px;display:flex;justify-content:space-between;align-items:center;border:1px solid #cbd5e1;">
        <span style="font-size:13px;font-weight:bold;color:#1e293b;">📄 Pratinjau Dokumen Resmi DISPORA (Siap Cetak / Unduh PDF)</span>
        <div>
          <button onclick="window.print()" style="background:#2563eb;color:#fff;border:none;padding:8px 18px;border-radius:5px;font-weight:bold;cursor:pointer;margin-right:8px;">🖨️ Cetak / Simpan PDF</button>
          <button onclick="window.close()" style="background:#64748b;color:#fff;border:none;padding:8px 14px;border-radius:5px;cursor:pointer;">Tutup</button>
        </div>
      </div>

      <!-- KOP RESMI PEMKAB & DISPORA -->
      <table class="kop-table">
        <tr>
          <td class="kop-logo">
            <img src="images/sipelor.png" alt="Logo Pemkab / SIPELOR" />
          </td>
          <td class="kop-text">
            <div class="kop-pemkab">PEMERINTAH KABUPATEN BANDUNG</div>
            <div class="kop-dinas">DINAS PEMUDA DAN OLAHRAGA</div>
            <div class="kop-alamat">
              Kompleks Perkantoran Pemkab Bandung, Jl. Raya Soreang Km. 17 Soreang 40911<br>
              Telepon: (022) 5891110 | Pos-el: dispora@bandungkab.go.id | Laman: sipelor.bandungkab.go.id
            </div>
          </td>
          <td class="kop-logo" style="width:75px;">
            <div style="width:65px;height:65px;border:2px dashed #94a3b8;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:10px;color:#64748b;font-weight:bold;">BEDAS</div>
          </td>
        </tr>
      </table>

      <!-- JUDUL LAPORAN -->
      <div class="doc-title">${title}</div>
      <div class="doc-nomor">Nomor Dokumen: ${docNumber} | Periode: Tahun Anggaran 2026</div>

      <!-- KPI RINGKASAN -->
      ${kpiHtml}

      <!-- TABEL REKAPITULASI -->
      <table class="data-table">
        <thead>
          <tr>
            <th style="border:1px solid #475569;padding:7px 8px;background:#e2e8f0;font-size:11px;text-align:center;width:35px;color:#0f172a;">No</th>
            ${tableHeaderHtml}
          </tr>
        </thead>
        <tbody>
          ${tableRowsHtml}
        </tbody>
      </table>

      <!-- LEMBAR PENGESAHAN KEPALA DINAS -->
      <div class="signature-section">
        <div class="signature-box">
          <div>Soreang, ${tanggalStr}</div>
          <div style="font-weight:bold;margin-top:4px;">${signatureTitle}</div>
          <div style="height:70px;display:flex;align-items:center;justify-content:center;color:#94a3b8;font-style:italic;font-size:10px;">
            ( Tanda Tangan & Cap Dinas Resmi )
          </div>
          <div style="font-weight:bold;text-decoration:underline;">${signatureName}</div>
          <div style="font-size:10px;color:#333;margin-top:2px;">${signatureNip}</div>
        </div>
      </div>
    </body>
    </html>
  `;

  let printWindow = null;
  try {
    printWindow = window.open('', '_blank', 'width=1100,height=850');
  } catch (e) {
    printWindow = null;
  }

  if (printWindow && !printWindow.closed) {
    try {
      printWindow.document.open();
      printWindow.document.write(html);
      printWindow.document.close();
      printWindow.focus();
      return;
    } catch (e) {
      console.warn('Gagal menulis ke popup window, mencoba fallback pencetakan langsung...', e);
    }
  }

  // Fallback: cetak langsung via hidden iframe jika popup diblokir peramban
  try {
    const printIframe = document.createElement('iframe');
    printIframe.style.position = 'fixed';
    printIframe.style.right = '0';
    printIframe.style.bottom = '0';
    printIframe.style.width = '0';
    printIframe.style.height = '0';
    printIframe.style.border = '0';
    document.body.appendChild(printIframe);

    const pri = printIframe.contentWindow || printIframe.contentDocument;
    const pDoc = pri.document || pri;
    pDoc.open();
    pDoc.write(html);
    pDoc.close();

    setTimeout(() => {
      try {
        (printIframe.contentWindow || printIframe).focus();
        (printIframe.contentWindow || printIframe).print();
      } catch (err) {
        alert('Gagal membuka dialog cetak: ' + err.message);
      } finally {
        setTimeout(() => printIframe.remove(), 2500);
      }
    }, 400);
  } catch (err) {
    alert('Popup diblokir peramban dan fallback cetak gagal: ' + err.message);
  }
}
