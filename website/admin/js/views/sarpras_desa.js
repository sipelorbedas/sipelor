// ─────────────────────────────────────────────────────
// SARPRAS DESA VIEW — SIPELOR BEDAS
// Inventarisasi Fasilitas Olahraga 270 Desa se-Kabupaten Bandung
// ─────────────────────────────────────────────────────

// Global escapeHtml fallback
window.escapeHtml = window.escapeHtml || function (str) {
  if (str === null || str === undefined) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
};
var escapeHtml = window.escapeHtml;

let _sdList = [];
let _sdSearch = '';
let _sdKecamatan = '';
let _sdKondisi = '';
let _sdJenis = '';
let _sdViewMode = 'table';
let _sarprasMap = null;
let _sarprasMarkersLayer = null;

// Daftar 31 Kecamatan Kabupaten Bandung
const KECAMATAN_KAB_BANDUNG = [
  "Arjasari", "Baleendah", "Banjaran", "Bojongsoang", "Cangkuang",
  "Cicalengka", "Cikancung", "Cilengkrang", "Cileunyi", "Cimaung",
  "Cimenyan", "Ciparay", "Ciwidey", "Dayeuhkolot", "Ibun",
  "Katapang", "Kertasari", "Kutawaringin", "Majalaya", "Margaasih",
  "Margahayu", "Nagreg", "Pacet", "Pameungpeuk", "Pangalengan",
  "Paseh", "Pasirjambu", "Rancabali", "Rancaekek", "Solokanjeruk", "Soreang"
];

async function renderSarprasDesa(api, container) {
  container.innerHTML = `
  <div class="page-header">
    <div class="page-header-left">
      <div class="page-title">Inventarisasi Sarpras 270 Desa</div>
      <div class="page-subtitle">Pemetaan kondisi dan usulan bantuan sarana prasarana olahraga di 31 Kecamatan Kabupaten Bandung.</div>
    </div>
    <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;">
      <div class="gis-view-switch">
        <button class="gis-switch-btn active" id="btn-view-sarpras-table" onclick="switchSarprasView('table')">
          📋 Tabel
        </button>
        <button class="gis-switch-btn" id="btn-view-sarpras-map" onclick="switchSarprasView('map')">
          🗺️ Peta Sebaran GIS
        </button>
      </div>
      <button class="btn btn-secondary" onclick="seedSarprasDemoData()" title="Muat 15 sampel sarpras nyata di 15 kecamatan Kabupaten Bandung">
        📥 Data Demo Pilot
      </button>
      <button class="btn btn-secondary" onclick="printExecutiveReportSarpras()" title="Cetak Rekap Resmi Berkop DISPORA">
        🖨️ Cetak Laporan
      </button>
      <button class="btn btn-secondary" onclick="openSarprasImportModal()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>
        Impor CSV
      </button>
      <button class="btn btn-secondary" onclick="exportSarprasDesaCSV()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
        Ekspor
      </button>
      <button class="btn btn-gradient" onclick="openSarprasModal()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>
        Tambah Sarpras
      </button>
    </div>
  </div>

  <!-- STATS CARDS -->
  <div class="stats-grid" id="sd-stats-grid">
    <div class="stat-card">
      <div class="stat-icon purple">🏟️</div>
      <div class="stat-info">
        <div class="stat-label">Total Sarpras Terdata</div>
        <div class="stat-value" id="stat-sd-total">0</div>
        <div class="stat-change up">📍 31 Kecamatan Tercover</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon green">✅</div>
      <div class="stat-info">
        <div class="stat-label">Kondisi Baik (Layak)</div>
        <div class="stat-value" id="stat-sd-baik" style="color:#34D399;">0</div>
        <div class="stat-change up">Siap Digunakan Warga</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon orange">⚠️</div>
      <div class="stat-info">
        <div class="stat-label">Rusak Ringan</div>
        <div class="stat-value" id="stat-sd-ringan" style="color:#FBBF24;">0</div>
        <div class="stat-change">Perlu Perawatan Rutin</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon red">🚨</div>
      <div class="stat-info">
        <div class="stat-label">Rusak Berat (Prioritas)</div>
        <div class="stat-value" id="stat-sd-berat" style="color:#F87171;">0</div>
        <div class="stat-change down">Usulan Bantuan Dispora</div>
      </div>
    </div>
  </div>

  <!-- TABLE CONTROLS -->
  <div class="card">
    <div class="table-controls" style="flex-wrap:wrap;gap:12px;">
      <div class="table-search" style="min-width:240px;flex:1;">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>
        <input type="text" placeholder="Cari nama lapangan, desa, atau kecamatan..." oninput="filterSarprasSearch(this.value)" />
      </div>

      <select class="form-control form-select" id="filter-sd-kecamatan" style="width:auto;min-width:160px;" onchange="filterSarprasKecamatan(this.value)">
        <option value="">Semua Kecamatan (31)</option>
        ${KECAMATAN_KAB_BANDUNG.map(k => `<option value="${k}">${k}</option>`).join('')}
      </select>

      <select class="form-control form-select" id="filter-sd-kondisi" style="width:auto;min-width:150px;" onchange="filterSarprasKondisi(this.value)">
        <option value="">Semua Kondisi</option>
        <option value="Baik">Baik (Layak)</option>
        <option value="Rusak Ringan">Rusak Ringan</option>
        <option value="Rusak Berat">Rusak Berat</option>
      </select>

      <select class="form-control form-select" id="filter-sd-jenis" style="width:auto;min-width:160px;" onchange="filterSarprasJenis(this.value)">
        <option value="">Semua Jenis Olahraga</option>
        <option value="Sepak Bola">Sepak Bola</option>
        <option value="Bola Voli">Bola Voli</option>
        <option value="Bulutangkis">Bulutangkis</option>
        <option value="Futsal">Futsal</option>
        <option value="Basket">Basket</option>
        <option value="GOR Desa">GOR Desa</option>
      </select>
    </div>

    <div class="table-wrap" id="sarpras-table-wrap">
      <div class="page-loader"><span class="spinner"></span></div>
    </div>

    <!-- MAP GIS VIEW -->
    <div id="sarpras-map-wrap" style="display:none;position:relative;margin-top:14px;">
      <div id="sarpras-map-container" class="gis-map-container"></div>
      <div class="map-legend-box">
        <div style="font-weight:700;margin-bottom:4px;border-bottom:1px solid rgba(255,255,255,0.1);padding-bottom:2px;">Kondisi Fasilitas</div>
        <div class="legend-item"><span class="legend-dot" style="background:#10B981;"></span> Baik / Layak Pakai</div>
        <div class="legend-item"><span class="legend-dot" style="background:#F59E0B;"></span> Rusak Ringan (Perawatan)</div>
        <div class="legend-item"><span class="legend-dot" style="background:#EF4444;"></span> Rusak Berat (Prioritas Usulan)</div>
      </div>
    </div>
  </div>

  <!-- MODAL TAMBAH / EDIT SARPRAS DESA -->
  <div class="modal-overlay" id="sarpras-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title" id="sarpras-modal-title">Tambah Sarpras Desa</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('sarpras-modal')">✕</button>
      </div>
      <div class="modal-body">
        <form id="sarpras-form" onsubmit="submitSarprasForm(event)">
          <input type="hidden" id="sf-id" />
          
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Nama Sarana / Lapangan<span class="req">*</span></label>
              <input type="text" class="form-control" id="sf-nama" placeholder="cth: Lapangan Sepak Bola Desa Sadu" required />
            </div>
            <div class="form-group">
              <label class="form-label">Jenis Olahraga<span class="req">*</span></label>
              <select class="form-control form-select" id="sf-jenis" required>
                <option value="Sepak Bola">Sepak Bola</option>
                <option value="Bola Voli">Bola Voli</option>
                <option value="Bulutangkis">Bulutangkis</option>
                <option value="Futsal">Futsal</option>
                <option value="Basket">Basket</option>
                <option value="Tenis Meja">Tenis Meja</option>
                <option value="GOR Desa">GOR Desa Serbaguna</option>
                <option value="Lainnya">Lainnya</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Kecamatan<span class="req">*</span></label>
              <select class="form-control form-select" id="sf-kecamatan" required>
                <option value="">Pilih Kecamatan...</option>
                ${KECAMATAN_KAB_BANDUNG.map(k => `<option value="${k}">${k}</option>`).join('')}
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Desa / Kelurahan<span class="req">*</span></label>
              <input type="text" class="form-control" id="sf-desa" placeholder="cth: Desa Soreang / Desa Sadu" required />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Kondisi Fasilitas<span class="req">*</span></label>
              <select class="form-control form-select" id="sf-kondisi" required>
                <option value="Baik">Baik (Layak Pakai)</option>
                <option value="Rusak Ringan">Rusak Ringan (Perlu Perawatan)</option>
                <option value="Rusak Berat">Rusak Berat (Prioritas Bantuan)</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Dimensi / Luas Lapangan</label>
              <input type="text" class="form-control" id="sf-luas" placeholder="cth: 100 x 65 m atau 500 m²" />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Status Kepemilikan Lahan</label>
              <select class="form-control form-select" id="sf-kepemilikan">
                <option value="Tanah Kas Desa (TKD)">Tanah Kas Desa (TKD)</option>
                <option value="Fasum/Fasos">Fasum / Fasos Perumahan</option>
                <option value="Milik Pemkab Bandung">Milik Pemkab Bandung</option>
                <option value="Milik Pribadi/Wakaf">Milik Pribadi / Wakaf</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Pengelola & Kontak</label>
              <input type="text" class="form-control" id="sf-pengelola" placeholder="cth: Karang Taruna (08123456789)" />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Titik Koordinat (Latitude, Longitude)</label>
              <div style="display:flex;gap:8px;">
                <input type="number" step="any" class="form-control" id="sf-lat" placeholder="Latitude (-7.0...)" />
                <input type="number" step="any" class="form-control" id="sf-lng" placeholder="Longitude (107.5...)" />
              </div>
            </div>
            <div class="form-group">
              <label class="form-label">Foto URL / Dokumentasi Lapangan</label>
              <input type="text" class="form-control" id="sf-foto" placeholder="https://... atau upload foto" />
            </div>
          </div>

          <div class="form-group">
            <label class="form-label">Kebutuhan / Usulan Bantuan DISPORA</label>
            <textarea class="form-control" id="sf-bantuan" rows="3" placeholder="cth: Perbaikan drainase, pengadaan jaring gawang, penerangan tiang listrik, atau pengecoran lantai..."></textarea>
          </div>

          <div class="modal-footer" style="padding-top:16px;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('sarpras-modal')">Batal</button>
            <button type="submit" class="btn btn-gradient" id="sf-submit-btn">Simpan Data Sarpras</button>
          </div>
        </form>
      </div>
    </div>
  </div>

  <!-- MODAL IMPORT SARPRAS DESA -->
  <div class="modal-overlay" id="sarpras-import-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title">📥 Impor Data Sarpras Desa (CSV/Excel)</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('sarpras-import-modal')">✕</button>
      </div>
      <div class="modal-body">
        <div style="background:rgba(56,189,248,0.08);border:1px solid rgba(56,189,248,0.2);padding:14px;border-radius:8px;margin-bottom:16px;">
          <div style="font-weight:700;color:#38BDF8;font-size:13px;margin-bottom:6px;">📋 Petunjuk Format Berkas</div>
          <div style="font-size:12.5px;color:var(--text-secondary);line-height:1.5;">
            Unggah berkas <strong>.CSV</strong> (pemisah koma atau titik koma). Urutan kolom yang didukung:<br>
            <code style="color:#A855F7;">Nama Sarpras, Kecamatan, Desa, Jenis Olahraga, Kondisi, Luas, Kepemilikan, Pengelola, Usulan Bantuan</code>
          </div>
          <div style="margin-top:10px;">
            <button type="button" class="btn btn-secondary btn-sm" onclick="unduhTemplateSarprasCSV()">
              📄 Unduh Format Template CSV
            </button>
          </div>
        </div>

        <div class="form-group">
          <label class="form-label">Pilih Berkas CSV / Text (*.csv, *.txt)<span class="req">*</span></label>
          <input type="file" id="sarpras-csv-file" accept=".csv, .txt" class="form-control" onchange="bacaBerkasSarprasCSV(event)" />
        </div>

        <div id="sarpras-import-preview-wrap" style="display:none;margin-top:16px;">
          <div style="font-size:13px;font-weight:700;color:var(--text-primary);margin-bottom:8px;" id="sarpras-import-count-lbl">
            Pratinjau Data:
          </div>
          <div style="max-height:220px;overflow:auto;border:1px solid rgba(255,255,255,0.1);border-radius:8px;">
            <table class="table" style="font-size:12px;">
              <thead>
                <tr>
                  <th>Nama Sarpras</th>
                  <th>Kecamatan</th>
                  <th>Desa</th>
                  <th>Jenis</th>
                  <th>Kondisi</th>
                </tr>
              </thead>
              <tbody id="sarpras-import-preview-tbody"></tbody>
            </table>
          </div>
        </div>

        <div class="modal-footer" style="padding-top:16px;margin-top:16px;">
          <button type="button" class="btn btn-secondary" onclick="closeModal('sarpras-import-modal')">Batal</button>
          <button type="button" class="btn btn-gradient" id="btn-eksekusi-import-sarpras" onclick="eksekusiImportSarpras()" disabled>
            Mulai Impor Data
          </button>
        </div>
      </div>
    </div>
  </div>
  `;

  await loadSarprasData(api);
}

async function loadSarprasData(api) {
  const wrap = document.getElementById('sarpras-table-wrap');
  if (!wrap) return;

  try {
    _sdList = await api.getSarprasDesaList();
    updateSarprasStats();
    renderSarprasTable();
    if (_sdViewMode === 'map') renderSarprasMapMarkers();
  } catch (err) {
    wrap.innerHTML = `<div class="empty-state">Gagal memuat data sarpras: ${err.message}</div>`;
  }
}

function updateSarprasStats() {
  const total = _sdList.length;
  const baik = _sdList.filter(s => s.kondisi === 'Baik').length;
  const ringan = _sdList.filter(s => s.kondisi === 'Rusak Ringan').length;
  const berat = _sdList.filter(s => s.kondisi === 'Rusak Berat').length;

  const elTot = document.getElementById('stat-sd-total');
  const elBaik = document.getElementById('stat-sd-baik');
  const elRingan = document.getElementById('stat-sd-ringan');
  const elBerat = document.getElementById('stat-sd-berat');

  if (elTot) elTot.textContent = total;
  if (elBaik) elBaik.textContent = baik;
  if (elRingan) elRingan.textContent = ringan;
  if (elBerat) elBerat.textContent = berat;
}

function renderSarprasTable() {
  const wrap = document.getElementById('sarpras-table-wrap');
  if (!wrap) return;

  let filtered = _sdList.filter(item => {
    const matchSearch = !_sdSearch || 
      (item.nama_sarpras || '').toLowerCase().includes(_sdSearch.toLowerCase()) ||
      (item.desa || '').toLowerCase().includes(_sdSearch.toLowerCase()) ||
      (item.kecamatan || '').toLowerCase().includes(_sdSearch.toLowerCase());

    const matchKec = !_sdKecamatan || item.kecamatan === _sdKecamatan;
    const matchKondisi = !_sdKondisi || item.kondisi === _sdKondisi;
    const matchJenis = !_sdJenis || item.jenis_sarpras === _sdJenis;

    return matchSearch && matchKec && matchKondisi && matchJenis;
  });

  if (filtered.length === 0) {
    wrap.innerHTML = `
      <div class="empty-state" style="padding:48px 20px;text-align:center;">
        <div style="font-size:36px;margin-bottom:12px;">🏟️</div>
        <div style="font-size:16px;font-weight:700;color:var(--text-primary);">Tidak ada data sarpras desa yang sesuai</div>
        <div style="font-size:13px;color:var(--text-muted);margin-top:4px;">Coba ubah kata kunci pencarian atau filter kecamatan.</div>
      </div>
    `;
    return;
  }

  const rowsHtml = filtered.map((item, idx) => {
    let badgeStyle = 'background:rgba(16,185,129,0.15);color:#10B981;border:1px solid rgba(16,185,129,0.3);';
    if (item.kondisi === 'Rusak Ringan') {
      badgeStyle = 'background:rgba(245,158,11,0.15);color:#F59E0B;border:1px solid rgba(245,158,11,0.3);';
    } else if (item.kondisi === 'Rusak Berat') {
      badgeStyle = 'background:rgba(239,68,68,0.15);color:#EF4444;border:1px solid rgba(239,68,68,0.3);';
    }

    const foto = item.foto_url || 'images/sipelor.png';

    return `
      <tr>
        <td style="width:40px;text-align:center;color:var(--text-muted);">${idx + 1}</td>
        <td>
          <div style="display:flex;align-items:center;gap:12px;">
            <div style="width:44px;height:44px;border-radius:8px;background:#1E293B;overflow:hidden;flex-shrink:0;">
              <img src="${foto}" alt="Sarpras" style="width:100%;height:100%;object-fit:cover;" onerror="this.src='images/sipelor.png'" />
            </div>
            <div>
              <div style="font-weight:700;color:var(--text-primary);font-size:14px;">${escapeHtml(item.nama_sarpras)}</div>
              <div style="font-size:12px;color:var(--text-muted);margin-top:2px;">
                📍 ${escapeHtml(item.desa)}, Kec. ${escapeHtml(item.kecamatan)}
              </div>
            </div>
          </div>
        </td>
        <td>
          <span style="display:inline-block;padding:3px 8px;border-radius:6px;background:rgba(255,255,255,0.07);font-size:12px;font-weight:600;">
            ${escapeHtml(item.jenis_sarpras)}
          </span>
          <div style="font-size:11px;color:var(--text-muted);margin-top:2px;">${item.luas_m2 || '-'}</div>
        </td>
        <td>
          <span style="display:inline-block;padding:4px 10px;border-radius:20px;font-size:11.5px;font-weight:700;${badgeStyle}">
            ${escapeHtml(item.kondisi)}
          </span>
        </td>
        <td>
          <div style="font-size:12.5px;color:var(--text-primary);">${escapeHtml(item.status_kepemilikan || 'TKD')}</div>
          <div style="font-size:11.5px;color:var(--text-muted);">${escapeHtml(item.pengelola || '-')}</div>
        </td>
        <td style="max-width:220px;">
          <div style="font-size:12px;color:${item.kebutuhan_bantuan ? '#FCA5A5' : 'var(--text-muted)'};white-space:nowrap;overflow:hidden;text-overflow:ellipsis;" title="${escapeHtml(item.kebutuhan_bantuan || 'Belum ada usulan')}">
            ${item.kebutuhan_bantuan ? '🚨 ' + escapeHtml(item.kebutuhan_bantuan) : '—'}
          </div>
        </td>
        <td style="text-align:right;">
          <button class="btn btn-ghost btn-sm" onclick="editSarprasModal(${item.id})" title="Edit Sarpras">✏️</button>
          <button class="btn btn-ghost btn-sm" style="color:#EF4444;" onclick="deleteSarprasConfirm(${item.id})" title="Hapus">🗑️</button>
        </td>
      </tr>
    `;
  }).join('');

  wrap.innerHTML = `
    <table class="table">
      <thead>
        <tr>
          <th style="width:40px;text-align:center;">#</th>
          <th>Nama Sarpras & Lokasi</th>
          <th>Jenis & Dimensi</th>
          <th>Kondisi</th>
          <th>Kepemilikan / Pengelola</th>
          <th>Usulan Bantuan Dispora</th>
          <th style="text-align:right;">Aksi</th>
        </tr>
      </thead>
      <tbody>
        ${rowsHtml}
      </tbody>
    </table>
  `;
}

// ── Search & Filter Handlers ──────────────────────────
function filterSarprasSearch(v) { _sdSearch = v; renderSarprasTable(); }
function filterSarprasKecamatan(v) { _sdKecamatan = v; renderSarprasTable(); }
function filterSarprasKondisi(v) { _sdKondisi = v; renderSarprasTable(); }
function filterSarprasJenis(v) { _sdJenis = v; renderSarprasTable(); }

// ── Modal Operations ──────────────────────────────────
function openSarprasModal() {
  document.getElementById('sarpras-form').reset();
  document.getElementById('sf-id').value = '';
  document.getElementById('sarpras-modal-title').textContent = 'Tambah Sarpras Desa';
  openModal('sarpras-modal');
}

function editSarprasModal(id) {
  const item = _sdList.find(s => s.id === id);
  if (!item) return;

  document.getElementById('sf-id').value = item.id;
  document.getElementById('sf-nama').value = item.nama_sarpras || '';
  document.getElementById('sf-jenis').value = item.jenis_sarpras || 'Sepak Bola';
  document.getElementById('sf-kecamatan').value = item.kecamatan || '';
  document.getElementById('sf-desa').value = item.desa || '';
  document.getElementById('sf-kondisi').value = item.kondisi || 'Baik';
  document.getElementById('sf-luas').value = item.luas_m2 || '';
  document.getElementById('sf-kepemilikan').value = item.status_kepemilikan || 'Tanah Kas Desa (TKD)';
  document.getElementById('sf-pengelola').value = item.pengelola || '';
  document.getElementById('sf-lat').value = item.latitude || '';
  document.getElementById('sf-lng').value = item.longitude || '';
  document.getElementById('sf-foto').value = item.foto_url || '';
  document.getElementById('sf-bantuan').value = item.kebutuhan_bantuan || '';

  document.getElementById('sarpras-modal-title').textContent = 'Edit Data Sarpras Desa';
  openModal('sarpras-modal');
}

async function submitSarprasForm(e) {
  e.preventDefault();
  const btn = document.getElementById('sf-submit-btn');
  btn.disabled = true;
  btn.textContent = 'Menyimpan...';

  const id = document.getElementById('sf-id').value;
  const payload = {
    nama_sarpras: document.getElementById('sf-nama').value.trim(),
    jenis_sarpras: document.getElementById('sf-jenis').value,
    kecamatan: document.getElementById('sf-kecamatan').value,
    desa: document.getElementById('sf-desa').value.trim(),
    kondisi: document.getElementById('sf-kondisi').value,
    luas_m2: document.getElementById('sf-luas').value.trim(),
    status_kepemilikan: document.getElementById('sf-kepemilikan').value,
    pengelola: document.getElementById('sf-pengelola').value.trim(),
    latitude: parseFloat(document.getElementById('sf-lat').value) || null,
    longitude: parseFloat(document.getElementById('sf-lng').value) || null,
    foto_url: document.getElementById('sf-foto').value.trim() || null,
    kebutuhan_bantuan: document.getElementById('sf-bantuan').value.trim() || null,
  };

  try {
    if (id) {
      await api.updateSarprasDesa(id, payload);
    } else {
      await api.createSarprasDesa(payload);
    }
    closeModal('sarpras-modal');
    await loadSarprasData(api);
  } catch (err) {
    alert('Gagal menyimpan sarpras: ' + err.message);
  } finally {
    btn.disabled = false;
    btn.textContent = 'Simpan Data Sarpras';
  }
}

async function deleteSarprasConfirm(id) {
  if (!confirm('Yakin ingin menghapus data sarpras desa ini?')) return;
  try {
    await api.deleteSarprasDesa(id);
    await loadSarprasData(api);
  } catch (err) {
    alert('Gagal menghapus: ' + err.message);
  }
}

function exportSarprasDesaCSV() {
  if (!_sdList || _sdList.length === 0) {
    alert('Tidak ada data untuk diekspor');
    return;
  }
  const headers = ['No', 'Nama Sarpras', 'Kecamatan', 'Desa', 'Jenis Olahraga', 'Kondisi', 'Luas', 'Kepemilikan', 'Pengelola', 'Usulan Bantuan Dispora'];
  const rows = _sdList.map((s, i) => [
    i + 1,
    `"${(s.nama_sarpras || '').replace(/"/g, '""')}"`,
    `"${s.kecamatan || ''}"`,
    `"${s.desa || ''}"`,
    `"${s.jenis_sarpras || ''}"`,
    `"${s.kondisi || ''}"`,
    `"${s.luas_m2 || ''}"`,
    `"${s.status_kepemilikan || ''}"`,
    `"${(s.pengelola || '').replace(/"/g, '""')}"`,
    `"${(s.kebutuhan_bantuan || '').replace(/"/g, '""')}"`,
  ]);

  const csvContent = 'data:text/csv;charset=utf-8,\uFEFF' + [headers.join(','), ...rows.map(r => r.join(','))].join('\n');
  const encodedUri = encodeURI(csvContent);
  const link = document.createElement('a');
  link.setAttribute('href', encodedUri);
  link.setAttribute('download', `REKAP_SARPRAS_270_DESA_KAB_BANDUNG_${new Date().toISOString().slice(0, 10)}.csv`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
}

// ── IMPORT CSV LOGIC ──────────────────────────────────
let _sarprasImportData = [];

function openSarprasImportModal() {
  _sarprasImportData = [];
  const fileInput = document.getElementById('sarpras-csv-file');
  if (fileInput) fileInput.value = '';
  const prevWrap = document.getElementById('sarpras-import-preview-wrap');
  if (prevWrap) prevWrap.style.display = 'none';
  const btn = document.getElementById('btn-eksekusi-import-sarpras');
  if (btn) {
    btn.disabled = true;
    btn.textContent = 'Mulai Impor Data';
  }
  openModal('sarpras-import-modal');
}

function unduhTemplateSarprasCSV() {
  const csvContent = 'data:text/csv;charset=utf-8,\uFEFF' + 
    'Nama Sarpras,Kecamatan,Desa,Jenis Olahraga,Kondisi,Luas,Kepemilikan,Pengelola,Usulan Bantuan\n' +
    'Lapangan Sepak Bola Desa Sadu,Soreang,Desa Sadu,Sepak Bola,Baik,100 x 65 m,Tanah Kas Desa (TKD),Pemerintah Desa,Perawatan rumput dan penerangan\n' +
    'Lapangan Voli RW 03,Banjaran,Desa Banjaran Wetan,Bola Voli,Rusak Ringan,18 x 9 m,Fasum/Fasos,Karang Taruna,Pengecatan ulang dan tiang net\n' +
    'GOR Bulutangkis Warga,Cileunyi,Desa Cimekar,Bulutangkis,Rusak Berat,24 x 14 m,Tanah Kas Desa (TKD),BUMDes,Perbaikan atap bocor dan lantai semen\n';
  const encoded = encodeURI(csvContent);
  const a = document.createElement('a');
  a.href = encoded;
  a.download = 'TEMPLATE_IMPORT_SARPRAS_DESA.csv';
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
}

function parseCSVLine(line, delimiter) {
  const result = [];
  let current = '';
  let inQuotes = false;
  for (let i = 0; i < line.length; i++) {
    const char = line[i];
    if (char === '"') {
      inQuotes = !inQuotes;
    } else if (char === delimiter && !inQuotes) {
      result.push(current.trim());
      current = '';
    } else {
      current += char;
    }
  }
  result.push(current.trim());
  return result.map(s => s.replace(/^"|"$/g, '').trim());
}

function bacaBerkasSarprasCSV(e) {
  const file = e.target.files[0];
  if (!file) return;

  const reader = new FileReader();
  reader.onload = function(evt) {
    const text = evt.target.result;
    const lines = text.split(/\r\n|\n/).filter(l => l.trim().length > 0);
    if (lines.length < 2) {
      alert('Berkas CSV kosong atau hanya berisi baris judul.');
      return;
    }

    const firstLine = lines[0];
    const delimiter = firstLine.includes(';') ? ';' : ',';
    
    _sarprasImportData = [];
    for (let i = 1; i < lines.length; i++) {
      const cols = parseCSVLine(lines[i], delimiter);
      if (cols.length >= 3 && cols[0]) {
        _sarprasImportData.push({
          nama_sarpras: cols[0] || 'Sarpras Tanpa Nama',
          kecamatan: cols[1] || 'Soreang',
          desa: cols[2] || 'Desa',
          jenis_sarpras: cols[3] || 'Sepak Bola',
          kondisi: cols[4] || 'Baik',
          luas_m2: cols[5] || '',
          status_kepemilikan: cols[6] || 'Tanah Kas Desa (TKD)',
          pengelola: cols[7] || 'Pemerintah Desa',
          kebutuhan_bantuan: cols[8] || '',
        });
      }
    }

    const prevWrap = document.getElementById('sarpras-import-preview-wrap');
    const tbody = document.getElementById('sarpras-import-preview-tbody');
    const countLbl = document.getElementById('sarpras-import-count-lbl');
    const btn = document.getElementById('btn-eksekusi-import-sarpras');

    if (_sarprasImportData.length === 0) {
      alert('Tidak ada baris data valid yang terbaca. Pastikan format kolom sesuai petunjuk.');
      return;
    }

    countLbl.textContent = `Pratinjau Data (${_sarprasImportData.length} data siap diimpor):`;
    const previewRows = _sarprasImportData.slice(0, 5).map(r => `
      <tr>
        <td><strong>${escapeHtml(r.nama_sarpras)}</strong></td>
        <td>${escapeHtml(r.kecamatan)}</td>
        <td>${escapeHtml(r.desa)}</td>
        <td>${escapeHtml(r.jenis_sarpras)}</td>
        <td><span class="badge" style="font-size:11px;">${escapeHtml(r.kondisi)}</span></td>
      </tr>
    `).join('');

    tbody.innerHTML = previewRows + (_sarprasImportData.length > 5 ? `<tr><td colspan="5" style="text-align:center;color:var(--text-muted);font-style:italic;">... dan ${_sarprasImportData.length - 5} baris lainnya</td></tr>` : '');
    prevWrap.style.display = 'block';

    btn.disabled = false;
    btn.textContent = `Mulai Impor (${_sarprasImportData.length} Data)`;
  };
  reader.readAsText(file);
}

async function eksekusiImportSarpras() {
  if (!_sarprasImportData || _sarprasImportData.length === 0) return;
  const btn = document.getElementById('btn-eksekusi-import-sarpras');
  btn.disabled = true;
  btn.textContent = 'Mengimpor ke Sistem...';

  try {
    await api.bulkImportSarprasDesa(_sarprasImportData);
    alert(`Alhamdulillah! Berhasil mengimpor ${_sarprasImportData.length} data sarpras desa ke sistem!`);
    closeModal('sarpras-import-modal');
    await loadSarprasData(api);
  } catch (err) {
    alert('Gagal mengimpor data: ' + err.message);
  } finally {
    btn.disabled = false;
    btn.textContent = 'Mulai Impor Data';
  }
}


// ═══════════════════════════════════════════════════════════
//  GIS MAP VIEW — Peta Sebaran Sarpras 31 Kecamatan
// ═══════════════════════════════════════════════════════════

function switchSarprasView(mode) {
  _sdViewMode = mode;
  const tableWrap = document.getElementById('sarpras-table-wrap');
  const mapWrap = document.getElementById('sarpras-map-wrap');
  const btnTable = document.getElementById('btn-view-sarpras-table');
  const btnMap = document.getElementById('btn-view-sarpras-map');

  if (!tableWrap || !mapWrap) return;

  if (mode === 'map') {
    tableWrap.style.display = 'none';
    mapWrap.style.display = 'block';
    btnTable.classList.remove('active');
    btnMap.classList.add('active');
    setTimeout(() => initSarprasMap(), 100);
  } else {
    tableWrap.style.display = 'block';
    mapWrap.style.display = 'none';
    btnTable.classList.add('active');
    btnMap.classList.remove('active');
  }
}

function initSarprasMap() {
  if (typeof L === 'undefined') {
    document.getElementById('sarpras-map-container').innerHTML = '<div style="padding:40px;text-align:center;color:#f87171;font-weight:700;">Leaflet belum ter-load. Pastikan koneksi internet aktif.</div>';
    return;
  }

  const container = document.getElementById('sarpras-map-container');
  if (!container) return;

  // Destroy existing map
  if (_sarprasMap) {
    _sarprasMap.remove();
    _sarprasMap = null;
  }

  _sarprasMap = L.map('sarpras-map-container', {
    zoomControl: true,
    scrollWheelZoom: true
  }).setView([-7.025, 107.55], 11);

  // Basemap Tile Layers (Google Maps Real-Time & Alternatif Bebas Blokir)
  const googleRoadmap = L.tileLayer('https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}', {
    attribution: '&copy; Google Maps | SIPELOR BEDAS — Sarpras Desa DISPORA',
    maxZoom: 20,
    subdomains: ['mt0', 'mt1', 'mt2', 'mt3']
  });

  const googleHybrid = L.tileLayer('https://{s}.google.com/vt/lyrs=y&x={x}&y={y}&z={z}', {
    attribution: '&copy; Google Maps Satelit Real-Time | SIPELOR BEDAS',
    maxZoom: 20,
    subdomains: ['mt0', 'mt1', 'mt2', 'mt3']
  });

  const googleTraffic = L.tileLayer('https://{s}.google.com/vt/lyrs=m,traffic&x={x}&y={y}&z={z}', {
    attribution: '&copy; Google Maps Lalu Lintas Real-Time | SIPELOR BEDAS',
    maxZoom: 20,
    subdomains: ['mt0', 'mt1', 'mt2', 'mt3']
  });

  const googleTerrain = L.tileLayer('https://{s}.google.com/vt/lyrs=p&x={x}&y={y}&z={z}', {
    attribution: '&copy; Google Maps Kontur/Medan | SIPELOR BEDAS',
    maxZoom: 20,
    subdomains: ['mt0', 'mt1', 'mt2', 'mt3']
  });

  const cartoVoyager = L.tileLayer('https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png', {
    attribution: '&copy; CartoDB &copy; OpenStreetMap | SIPELOR BEDAS',
    maxZoom: 19,
    subdomains: ['a', 'b', 'c', 'd']
  });

  // Pasang Google Maps Jalan sebagai default aktif
  googleRoadmap.addTo(_sarprasMap);

  // Kontrol Pilihan Layer Peta (Pojok Kanan Atas)
  const baseLayers = {
    '🗺️ Google Maps (Jalan)': googleRoadmap,
    '🛰️ Google Satelit (Hybrid)': googleHybrid,
    '🚦 Google Real-Time Lalu Lintas': googleTraffic,
    '⛰️ Google Medan / Kontur': googleTerrain,
    '🧭 Peta Alternatif (CartoDB)': cartoVoyager
  };
  L.control.layers(baseLayers, null, { position: 'topright' }).addTo(_sarprasMap);

  _sarprasMarkersLayer = L.layerGroup().addTo(_sarprasMap);
  renderSarprasMapMarkers();

  // InvalidateSize bertahap agar Leaflet merender peta secara utuh dan responsif
  setTimeout(() => { if (_sarprasMap) _sarprasMap.invalidateSize(); }, 100);
  setTimeout(() => { if (_sarprasMap) _sarprasMap.invalidateSize(); }, 350);
  setTimeout(() => { if (_sarprasMap) _sarprasMap.invalidateSize(); }, 700);
}

function renderSarprasMapMarkers() {
  if (!_sarprasMap || !_sarprasMarkersLayer) return;
  _sarprasMarkersLayer.clearLayers();

  const filtered = _sdList.filter(item => {
    const matchSearch = !_sdSearch || (item.nama_sarpras || '').toLowerCase().includes(_sdSearch.toLowerCase()) || (item.desa || '').toLowerCase().includes(_sdSearch.toLowerCase()) || (item.kecamatan || '').toLowerCase().includes(_sdSearch.toLowerCase());
    const matchKec = !_sdKecamatan || item.kecamatan === _sdKecamatan;
    const matchKondisi = !_sdKondisi || item.kondisi === _sdKondisi;
    const matchJenis = !_sdJenis || item.jenis_sarpras === _sdJenis;
    return matchSearch && matchKec && matchKondisi && matchJenis;
  });

  let bounds = [];

  filtered.forEach(item => {
    let lat = parseFloat(item.latitude);
    let lng = parseFloat(item.longitude);

    // Fallback ke koordinat kecamatan jika lat/lng kosong
    if (!lat || !lng || isNaN(lat) || isNaN(lng)) {
      const kecCoords = KECAMATAN_COORDINATES && KECAMATAN_COORDINATES[item.kecamatan];
      if (kecCoords) {
        lat = kecCoords[0] + (Math.random() - 0.5) * 0.008;
        lng = kecCoords[1] + (Math.random() - 0.5) * 0.008;
      } else {
        return; // skip if no coords
      }
    }

    let pinClass = 'pin-green';
    let pinEmoji = '✅';
    if (item.kondisi === 'Rusak Ringan') { pinClass = 'pin-yellow'; pinEmoji = '⚠️'; }
    if (item.kondisi === 'Rusak Berat') { pinClass = 'pin-red'; pinEmoji = '🚨'; }

    const icon = L.divIcon({
      className: '',
      html: `<div class="custom-pin ${pinClass}"><span class="custom-pin-inner">${pinEmoji}</span></div>`,
      iconSize: [28, 28],
      iconAnchor: [14, 28],
      popupAnchor: [0, -30]
    });

    const popupHtml = `
      <div style="min-width:220px;">
        <div style="font-weight:800;font-size:14px;margin-bottom:6px;color:#e2e8f0;">${escapeHtml(item.nama_sarpras)}</div>
        <div style="font-size:12px;color:#94a3b8;margin-bottom:8px;">📍 ${escapeHtml(item.desa)}, Kec. ${escapeHtml(item.kecamatan)}</div>
        <table style="width:100%;font-size:12px;">
          <tr><td style="color:#94a3b8;padding:2px 8px 2px 0;">Jenis</td><td style="color:#e2e8f0;font-weight:600;">${escapeHtml(item.jenis_sarpras)}</td></tr>
          <tr><td style="color:#94a3b8;padding:2px 8px 2px 0;">Kondisi</td><td><span style="font-weight:700;color:${item.kondisi === 'Baik' ? '#10B981' : item.kondisi === 'Rusak Ringan' ? '#F59E0B' : '#EF4444'}">${escapeHtml(item.kondisi)}</span></td></tr>
          <tr><td style="color:#94a3b8;padding:2px 8px 2px 0;">Luas</td><td style="color:#e2e8f0;">${item.luas_m2 || '-'}</td></tr>
          <tr><td style="color:#94a3b8;padding:2px 8px 2px 0;">Pengelola</td><td style="color:#e2e8f0;">${escapeHtml(item.pengelola || '-')}</td></tr>
        </table>
        ${item.kebutuhan_bantuan ? `<div style="margin-top:8px;padding:6px 8px;background:rgba(239,68,68,0.1);border-radius:6px;border:1px solid rgba(239,68,68,0.2);font-size:11px;color:#fca5a5;">📝 Usulan: ${escapeHtml(item.kebutuhan_bantuan)}</div>` : ''}
      </div>
    `;

    const marker = L.marker([lat, lng], { icon }).bindPopup(popupHtml);
    _sarprasMarkersLayer.addLayer(marker);
    bounds.push([lat, lng]);
  });

  if (bounds.length > 0) {
    _sarprasMap.fitBounds(bounds, { padding: [40, 40], maxZoom: 14 });
  }
}

// ═══════════════════════════════════════════════════════════
//  SEED DEMO DATA — 15 sampel nyata sarpras pilot
// ═══════════════════════════════════════════════════════════

async function seedSarprasDemoData() {
  if (_sdList.length > 0) {
    if (!confirm('Sudah ada ' + _sdList.length + ' data sarpras. Lanjutkan menambah data sampel demo?')) return;
  }

  const demoData = [
    { nama_sarpras: 'Lap. Sepak Bola Gajah Mekar', kecamatan: 'Kutawaringin', desa: 'Desa Gajahmekar', jenis_sarpras: 'Sepak Bola', kondisi: 'Baik', luas_m2: '105 x 68 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'Pemerintah Desa', latitude: -6.9935, longitude: 107.5256, kebutuhan_bantuan: 'Perawatan rumput dan lampu penerangan malam' },
    { nama_sarpras: 'Lap. Voli Sukamenak RW 07', kecamatan: 'Margahayu', desa: 'Desa Sukamenak', jenis_sarpras: 'Bola Voli', kondisi: 'Baik', luas_m2: '18 x 9 m', status_kepemilikan: 'Fasum/Fasos', pengelola: 'Karang Taruna Unit 07', latitude: -6.9654, longitude: 107.5689, kebutuhan_bantuan: 'Pengecatan garis lapangan dan jaring net baru' },
    { nama_sarpras: 'GOR Bulutangkis Desa Sadu', kecamatan: 'Soreang', desa: 'Desa Sadu', jenis_sarpras: 'Bulutangkis', kondisi: 'Rusak Ringan', luas_m2: '25 x 15 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'BUMDes Sadu Mandiri', latitude: -7.0345, longitude: 107.5143, kebutuhan_bantuan: 'Atap bocor court 2, ganti lampu LED 200W' },
    { nama_sarpras: 'Lap. Sepak Bola Pameungpeuk', kecamatan: 'Pameungpeuk', desa: 'Desa Sukasari', jenis_sarpras: 'Sepak Bola', kondisi: 'Rusak Berat', luas_m2: '100 x 64 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'Pemerintah Desa', latitude: -7.0189, longitude: 107.6012, kebutuhan_bantuan: 'PRIORITAS: Drainase tersumbat, perataan tanah, pagar keliling' },
    { nama_sarpras: 'Lap. Futsal Alamendah Bedas', kecamatan: 'Rancabali', desa: 'Desa Alamendah', jenis_sarpras: 'Futsal', kondisi: 'Baik', luas_m2: '25 x 15 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'BUMDes Alamendah', latitude: -7.1354, longitude: 107.4128, kebutuhan_bantuan: 'Jaring gawang dan bola futsal resmi' },
    { nama_sarpras: 'Lap. Voli Ciburial', kecamatan: 'Cimenyan', desa: 'Desa Ciburial', jenis_sarpras: 'Bola Voli', kondisi: 'Baik', luas_m2: '18 x 9 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'Karang Taruna Ciburial', latitude: -6.8643, longitude: 107.6543, kebutuhan_bantuan: 'Tiang penerangan solar cell malam hari' },
    { nama_sarpras: 'Lap. Sepak Bola Cicalengka Kulon', kecamatan: 'Cicalengka', desa: 'Desa Cicalengka Kulon', jenis_sarpras: 'Sepak Bola', kondisi: 'Rusak Ringan', luas_m2: '100 x 65 m', status_kepemilikan: 'Milik Pemkab Bandung', pengelola: 'Pemerintah Desa & KT', latitude: -6.9812, longitude: 107.8345, kebutuhan_bantuan: 'Tribun penonton dan tiang gawang keropos' },
    { nama_sarpras: 'GOR Serbaguna Banjaran Wetan', kecamatan: 'Banjaran', desa: 'Desa Banjaran Wetan', jenis_sarpras: 'GOR Desa', kondisi: 'Baik', luas_m2: '30 x 20 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'Pemerintah Desa', latitude: -7.0456, longitude: 107.5891, kebutuhan_bantuan: 'Matras senam lansia dan karpet badminton' },
    { nama_sarpras: 'Lap. Voli Ciwidey Pasirhuni', kecamatan: 'Ciwidey', desa: 'Desa Pasirhuni', jenis_sarpras: 'Bola Voli', kondisi: 'Rusak Berat', luas_m2: '18 x 9 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'Karang Taruna', latitude: -7.0891, longitude: 107.4682, kebutuhan_bantuan: 'Pengecoran lantai semen retak parah, tiang net patah' },
    { nama_sarpras: 'Lap. Futsal Ciparay Kidul', kecamatan: 'Ciparay', desa: 'Desa Sarimahi', jenis_sarpras: 'Futsal', kondisi: 'Baik', luas_m2: '26 x 16 m', status_kepemilikan: 'Fasum/Fasos', pengelola: 'BUMDes Sarimahi', latitude: -7.0382, longitude: 107.6984, kebutuhan_bantuan: 'Kawat harmonika pelindung bola sisi jalan' },
    { nama_sarpras: 'Lap. Basket Dayeuhkolot', kecamatan: 'Dayeuhkolot', desa: 'Kelurahan Dayeuhkolot', jenis_sarpras: 'Basket', kondisi: 'Rusak Ringan', luas_m2: '28 x 15 m', status_kepemilikan: 'Milik Pemkab Bandung', pengelola: 'Kelurahan Dayeuhkolot', latitude: -6.9856, longitude: 107.6241, kebutuhan_bantuan: 'Ring basket rusak, pengecatan lapangan' },
    { nama_sarpras: 'Lap. Sepak Bola Majalaya', kecamatan: 'Majalaya', desa: 'Desa Majalaya', jenis_sarpras: 'Sepak Bola', kondisi: 'Baik', luas_m2: '100 x 68 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'KNPI Majalaya', latitude: -7.0512, longitude: 107.7541, kebutuhan_bantuan: 'Penambahan tribun dan ruang ganti pemain' },
    { nama_sarpras: 'GOR Desa Nagreg Kendan', kecamatan: 'Nagreg', desa: 'Desa Nagreg Kendan', jenis_sarpras: 'GOR Desa', kondisi: 'Rusak Ringan', luas_m2: '22 x 14 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'Karang Taruna', latitude: -7.0289, longitude: 107.8912, kebutuhan_bantuan: 'Renovasi atap seng berkarat dan penerangan' },
    { nama_sarpras: 'Lap. Voli Pangalengan Warga', kecamatan: 'Pangalengan', desa: 'Desa Margamulya', jenis_sarpras: 'Bola Voli', kondisi: 'Baik', luas_m2: '18 x 9 m', status_kepemilikan: 'Tanah Kas Desa (TKD)', pengelola: 'Pemerintah Desa', latitude: -7.1723, longitude: 107.5712, kebutuhan_bantuan: 'Net voli standar nasional' },
    { nama_sarpras: 'Lap. Sepak Bola Cileunyi Wetan', kecamatan: 'Cileunyi', desa: 'Desa Cileunyi Wetan', jenis_sarpras: 'Sepak Bola', kondisi: 'Rusak Berat', luas_m2: '100 x 64 m', status_kepemilikan: 'Fasum/Fasos', pengelola: 'Pemerintah Desa', latitude: -6.9382, longitude: 107.7389, kebutuhan_bantuan: 'PRIORITAS: Pagar keliling, drainase, dan rumput lapangan gersang' }
  ];

  try {
    await api.bulkImportSarprasDesa(demoData);
    alert('✅ Berhasil memuat 15 data sampel pilot sarpras desa se-Kabupaten Bandung!');
    await loadSarprasData(api);
  } catch (err) {
    // Fallback: masukkan ke list lokal
    demoData.forEach((d, i) => { d.id = Date.now() + i; _sdList.push(d); });
    updateSarprasStats();
    renderSarprasTable();
    if (_sdViewMode === 'map') renderSarprasMapMarkers();
    alert('✅ Data sampel dimuat (mode lokal).');
  }
}

// ═══════════════════════════════════════════════════════════
//  CETAK LAPORAN EKSEKUTIF SARPRAS BERKOP DISPORA
// ═══════════════════════════════════════════════════════════

function printExecutiveReportSarpras() {
  if (_sdList.length === 0) {
    alert('Belum ada data sarpras untuk dicetak. Silakan muat data terlebih dahulu.');
    return;
  }

  const total = _sdList.length;
  const baik = _sdList.filter(s => s.kondisi === 'Baik').length;
  const ringan = _sdList.filter(s => s.kondisi === 'Rusak Ringan').length;
  const berat = _sdList.filter(s => s.kondisi === 'Rusak Berat').length;
  const kecSet = new Set(_sdList.map(s => s.kecamatan));

  printExecutiveReport({
    title: 'REKAP INVENTARISASI SARANA PRASARANA OLAHRAGA<br>270 DESA SE-KABUPATEN BANDUNG',
    subtitle: 'Dinas Pemuda dan Olahraga Kabupaten Bandung',
    docNumber: '430.1.2/DISPORA-BEDAS/SARPRAS/' + new Date().getFullYear(),
    kpis: [
      { label: 'Total Sarpras Terdata', value: total, sub: kecSet.size + ' Kecamatan' },
      { label: 'Kondisi Baik', value: baik, sub: 'Layak Pakai' },
      { label: 'Rusak Ringan', value: ringan, sub: 'Perlu Perawatan' },
      { label: 'Rusak Berat', value: berat, sub: 'Prioritas Bantuan' }
    ],
    headers: [
      { label: 'Nama Sarpras' },
      { label: 'Kecamatan' },
      { label: 'Desa / Kel.' },
      { label: 'Jenis' },
      { label: 'Kondisi', align: 'center' },
      { label: 'Pengelola' },
      { label: 'Kebutuhan Bantuan' }
    ],
    rows: _sdList.map(s => [
      s.nama_sarpras || '-',
      s.kecamatan || '-',
      s.desa || '-',
      s.jenis_sarpras || '-',
      s.kondisi || '-',
      s.pengelola || '-',
      s.kebutuhan_bantuan || '-'
    ])
  });
}
