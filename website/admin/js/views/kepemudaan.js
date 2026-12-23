// ─────────────────────────────────────────────────────
// KEPEMUDAAN VIEW — SIPELOR BEDAS
// Satu Data Bidang Kepemudaan DISPORA Kab. Bandung
// (OKP, Karang Taruna, Pemuda Pelopor, BEDAS Preneur & Peta GIS)
// ─────────────────────────────────────────────────────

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

let _youthTab = 'okp';
let _okpList = [];
let _entrepreneurList = [];
let _peloporList = [];
let _youthViewMode = 'table';
let _youthMap = null;
let _youthMarkersLayer = null;

async function renderKepemudaan(api, container) {
  container.innerHTML = `
  <div class="page-header">
    <div class="page-header-left">
      <div class="page-title">Satu Data Bidang Kepemudaan</div>
      <div class="page-subtitle">Database Organisasi Kepemudaan (OKP), Karang Taruna, Pemuda Pelopor, dan Wirausaha Muda BEDAS Preneur.</div>
    </div>
    <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;">
      <div class="gis-view-switch">
        <button class="gis-switch-btn active" id="btn-view-youth-table" onclick="switchYouthViewMode('table')">📋 Tabel</button>
        <button class="gis-switch-btn" id="btn-view-youth-map" onclick="switchYouthViewMode('map')">🗺️ Peta Sebaran GIS</button>
      </div>
      <button class="btn btn-secondary" onclick="seedYouthDemoData()" title="Muat sampel data pilot pemuda se-Kabupaten Bandung">
        📥 Data Demo Pilot
      </button>
      <button class="btn btn-secondary" onclick="printExecutiveReportYouth()" title="Cetak Rekap Resmi Berkop DISPORA">
        🖨️ Cetak Laporan
      </button>
      <button class="btn btn-secondary" onclick="openYouthImportModal()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>
        Impor CSV
      </button>
      <button class="btn btn-gradient" onclick="openYouthModal()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>
        Tambah Data
      </button>
    </div>
  </div>

  <!-- STATS -->
  <div class="stats-grid">
    <div class="stat-card">
      <div class="stat-icon purple">🤝</div>
      <div class="stat-info">
        <div class="stat-label">OKP & Karang Taruna</div>
        <div class="stat-value" id="stat-youth-okp">0</div>
        <div class="stat-change up">Organisasi Terdaftar</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon blue">🏆</div>
      <div class="stat-info">
        <div class="stat-label">Pemuda Pelopor</div>
        <div class="stat-value" id="stat-youth-pelopor" style="color:#60A5FA;">0</div>
        <div class="stat-change up">Inovator Muda Bedas</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon orange">💡</div>
      <div class="stat-info">
        <div class="stat-label">BEDAS Preneur</div>
        <div class="stat-value" id="stat-youth-bisnis" style="color:#FBBF24;">0</div>
        <div class="stat-change up">Wirausaha Binaan</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon green">👥</div>
      <div class="stat-info">
        <div class="stat-label">Kapasitas Pemuda</div>
        <div class="stat-value" style="color:#34D399;">18.500+</div>
        <div class="stat-change up">Anggota Terkoneksi</div>
      </div>
    </div>
  </div>

  <!-- TABS & CONTENT -->
  <div class="card" style="margin-bottom:20px;padding:0;">
    <div style="display:flex;border-bottom:1px solid rgba(255,255,255,0.08);padding:0 16px;flex-wrap:wrap;">
      <button class="tab-btn active" id="tab-btn-okp" onclick="switchYouthTab('okp')" style="padding:14px 20px;border:none;background:none;color:var(--text-primary);font-weight:700;cursor:pointer;border-bottom:2px solid #A855F7;">
        🏢 OKP & Karang Taruna
      </button>
      <button class="tab-btn" id="tab-btn-pelopor" onclick="switchYouthTab('pelopor')" style="padding:14px 20px;border:none;background:none;color:var(--text-muted);font-weight:600;cursor:pointer;">
        🏆 Pemuda Pelopor & Inovasi
      </button>
      <button class="tab-btn" id="tab-btn-bisnis" onclick="switchYouthTab('bisnis')" style="padding:14px 20px;border:none;background:none;color:var(--text-muted);font-weight:600;cursor:pointer;">
        💼 Wirausaha Muda (BEDAS Preneur)
      </button>
    </div>

    <!-- TABLE VIEW -->
    <div style="padding:20px;" id="youth-content-wrap">
      <div class="page-loader"><span class="spinner"></span></div>
    </div>

    <!-- MAP GIS VIEW -->
    <div id="youth-map-wrap" style="display:none;padding:16px;position:relative;">
      <div id="youth-map-container" class="gis-map-container"></div>
      <div class="map-legend-box">
        <div style="font-weight:700;margin-bottom:4px;border-bottom:1px solid rgba(255,255,255,0.1);padding-bottom:2px;">Sebaran Bidang Pemuda</div>
        <div class="legend-item"><span class="legend-dot" style="background:#A855F7;"></span> OKP & Karang Taruna</div>
        <div class="legend-item"><span class="legend-dot" style="background:#3B82F6;"></span> Pemuda Pelopor & Inovator</div>
        <div class="legend-item"><span class="legend-dot" style="background:#EAB308;"></span> Wirausaha (BEDAS Preneur)</div>
      </div>
    </div>
  </div>

  <!-- MODAL TAMBAH OKP / PEMUDA -->
  <div class="modal-overlay" id="youth-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title" id="youth-modal-title">Tambah Data Kepemudaan</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('youth-modal')">✕</button>
      </div>
      <div class="modal-body">
        <form id="youth-form" onsubmit="submitYouthForm(event)">
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Jenis Data<span class="req">*</span></label>
              <select class="form-control form-select" id="yf-jenis" onchange="adjustYouthFormFields()">
                <option value="okp">Organisasi Kepemudaan (OKP) / Karang Taruna</option>
                <option value="pelopor">Pemuda Pelopor</option>
                <option value="bisnis">Wirausaha Muda (BEDAS Preneur)</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Kecamatan Domisili<span class="req">*</span></label>
              <select class="form-control form-select" id="yf-kecamatan" required>
                <option value="">Pilih Kecamatan...</option>
                ${(typeof KECAMATAN_KAB_BANDUNG !== 'undefined' ? KECAMATAN_KAB_BANDUNG : Object.keys(KECAMATAN_COORDINATES || {})).map(k => `<option value="${k}">${k}</option>`).join('')}
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label" id="yf-label-nama">Nama Organisasi / Tokoh / Usaha<span class="req">*</span></label>
              <input type="text" class="form-control" id="yf-nama" placeholder="cth: KNPI / Nama Pemuda / Nama Usaha" required />
            </div>
            <div class="form-group">
              <label class="form-label" id="yf-label-kategori">Kategori / Bidang Usaha<span class="req">*</span></label>
              <input type="text" class="form-control" id="yf-kategori" placeholder="cth: Kepemudaan / Agribisnis / Teknologi" required />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label" id="yf-label-pimpinan">Ketua / Pemilik</label>
              <input type="text" class="form-control" id="yf-pimpinan" placeholder="Nama Ketua atau Pemilik" />
            </div>
            <div class="form-group">
              <label class="form-label" id="yf-label-info">Jumlah Anggota / Omzet / Prestasi</label>
              <input type="text" class="form-control" id="yf-info" placeholder="cth: 150 anggota / Rp 25 jt/bln / Juara 1" />
            </div>
          </div>

          <div class="form-group">
            <label class="form-label">Alamat / Desa</label>
            <input type="text" class="form-control" id="yf-alamat" placeholder="Jl. Raya Soreang / Nama Desa..." />
          </div>

          <div class="modal-footer" style="padding-top:16px;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('youth-modal')">Batal</button>
            <button type="submit" class="btn btn-gradient" id="yf-submit-btn">Simpan Data</button>
          </div>
        </form>
      </div>
    </div>
  </div>

  <!-- MODAL IMPORT KEPEMUDAAN -->
  <div class="modal-overlay" id="youth-import-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title">📥 Impor Data Kepemudaan (CSV/Excel)</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('youth-import-modal')">✕</button>
      </div>
      <div class="modal-body">
        <div class="form-group" style="margin-bottom:14px;">
          <label class="form-label">Pilih Kategori Data yang Akan Diimpor<span class="req">*</span></label>
          <select class="form-control form-select" id="youth-import-type" onchange="unduhTemplateYouthCSV(true)">
            <option value="okp">Organisasi Kepemudaan (OKP) & Karang Taruna</option>
            <option value="pelopor">Pemuda Pelopor</option>
            <option value="bisnis">Wirausaha Muda Binaan (BEDAS Preneur)</option>
          </select>
        </div>

        <div style="background:rgba(56,189,248,0.08);border:1px solid rgba(56,189,248,0.2);padding:14px;border-radius:8px;margin-bottom:16px;">
          <div style="font-weight:700;color:#38BDF8;font-size:13px;margin-bottom:6px;">📋 Petunjuk Format Berkas</div>
          <div style="font-size:12.5px;color:var(--text-secondary);line-height:1.5;" id="youth-import-hint">
            Format kolom untuk OKP: <code>Nama Organisasi, Singkatan, Kategori, Kecamatan, Nama Ketua, Jumlah Anggota, Alamat</code>
          </div>
          <div style="margin-top:10px;">
            <button type="button" class="btn btn-secondary btn-sm" onclick="unduhTemplateYouthCSV()">
              📄 Unduh Format Template CSV
            </button>
          </div>
        </div>

        <div class="form-group">
          <label class="form-label">Pilih Berkas CSV / Text (*.csv, *.txt)<span class="req">*</span></label>
          <input type="file" id="youth-csv-file" accept=".csv, .txt" class="form-control" onchange="bacaBerkasYouthCSV(event)" />
        </div>

        <div id="youth-import-preview-wrap" style="display:none;margin-top:16px;">
          <div style="font-size:13px;font-weight:700;color:var(--text-primary);margin-bottom:8px;" id="youth-import-count-lbl">
            Pratinjau Data Kepemudaan:
          </div>
          <div style="max-height:220px;overflow:auto;border:1px solid rgba(255,255,255,0.1);border-radius:8px;">
            <table class="table" style="font-size:12px;">
              <thead>
                <tr>
                  <th>Nama</th>
                  <th>Kategori/Bidang</th>
                  <th>Ketua/Pemilik/Inovator</th>
                  <th>Kecamatan</th>
                </tr>
              </thead>
              <tbody id="youth-import-preview-tbody"></tbody>
            </table>
          </div>
        </div>

        <div class="modal-footer" style="padding-top:16px;margin-top:16px;">
          <button type="button" class="btn btn-secondary" onclick="closeModal('youth-import-modal')">Batal</button>
          <button type="button" class="btn btn-gradient" id="btn-eksekusi-import-youth" onclick="eksekusiImportYouth()" disabled>
            Mulai Impor Data
          </button>
        </div>
      </div>
    </div>
  </div>
  `;

  await loadYouthData(api);
}

async function loadYouthData(api) {
  try {
    _okpList = await api.getYouthOKPList();
    _entrepreneurList = await api.getYouthEntrepreneursList();
    try {
      _peloporList = await api.getYouthPeloporList();
    } catch {
      _peloporList = api._mockYouthPelopor ? api._mockYouthPelopor() : [];
    }

    const elOkp = document.getElementById('stat-youth-okp');
    const elPel = document.getElementById('stat-youth-pelopor');
    const elBis = document.getElementById('stat-youth-bisnis');
    if (elOkp) elOkp.textContent = _okpList.length;
    if (elPel) elPel.textContent = _peloporList.length;
    if (elBis) elBis.textContent = _entrepreneurList.length;

    renderYouthTabContent();
    if (_youthViewMode === 'map') renderYouthMapMarkers();
  } catch (err) {
    const wrap = document.getElementById('youth-content-wrap');
    if (wrap) wrap.innerHTML = `<div class="empty-state">Error: ${err.message}</div>`;
  }
}

function switchYouthViewMode(mode) {
  _youthViewMode = mode;
  const tableWrap = document.getElementById('youth-content-wrap');
  const mapWrap = document.getElementById('youth-map-wrap');
  const btnTable = document.getElementById('btn-view-youth-table');
  const btnMap = document.getElementById('btn-view-youth-map');

  if (!tableWrap || !mapWrap) return;

  if (mode === 'map') {
    tableWrap.style.display = 'none';
    mapWrap.style.display = 'block';
    btnTable.classList.remove('active');
    btnMap.classList.add('active');
    setTimeout(() => initYouthMap(), 100);
  } else {
    tableWrap.style.display = 'block';
    mapWrap.style.display = 'none';
    btnTable.classList.add('active');
    btnMap.classList.remove('active');
  }
}

function initYouthMap() {
  if (typeof L === 'undefined') {
    document.getElementById('youth-map-container').innerHTML = '<div style="padding:40px;text-align:center;color:#f87171;font-weight:700;">Leaflet belum ter-load. Pastikan koneksi internet aktif.</div>';
    return;
  }

  const container = document.getElementById('youth-map-container');
  if (!container) return;

  if (_youthMap) {
    _youthMap.remove();
    _youthMap = null;
  }

  _youthMap = L.map('youth-map-container', {
    zoomControl: true,
    scrollWheelZoom: true
  }).setView([-7.025, 107.55], 11);

  // Basemap Tile Layers (Google Maps Real-Time & Alternatif Bebas Blokir)
  const googleRoadmap = L.tileLayer('https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}', {
    attribution: '&copy; Google Maps | SIPELOR BEDAS — Bidang Kepemudaan DISPORA',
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
  googleRoadmap.addTo(_youthMap);

  // Kontrol Pilihan Layer Peta (Pojok Kanan Atas)
  const baseLayers = {
    '🗺️ Google Maps (Jalan)': googleRoadmap,
    '🛰️ Google Satelit (Hybrid)': googleHybrid,
    '🚦 Google Real-Time Lalu Lintas': googleTraffic,
    '⛰️ Google Medan / Kontur': googleTerrain,
    '🧭 Peta Alternatif (CartoDB)': cartoVoyager
  };
  L.control.layers(baseLayers, null, { position: 'topright' }).addTo(_youthMap);

  _youthMarkersLayer = L.layerGroup().addTo(_youthMap);
  renderYouthMapMarkers();

  // InvalidateSize bertahap agar Leaflet merender peta secara utuh dan responsif
  setTimeout(() => { if (_youthMap) _youthMap.invalidateSize(); }, 100);
  setTimeout(() => { if (_youthMap) _youthMap.invalidateSize(); }, 350);
  setTimeout(() => { if (_youthMap) _youthMap.invalidateSize(); }, 700);
}

function renderYouthMapMarkers() {
  if (!_youthMap || !_youthMarkersLayer) return;
  _youthMarkersLayer.clearLayers();

  let bounds = [];

  // Helper plot pin
  function plotItem(item, type, label, pinClass, emoji, detailsHtml) {
    let lat = parseFloat(item.latitude);
    let lng = parseFloat(item.longitude);

    if (!lat || !lng || isNaN(lat) || isNaN(lng)) {
      const coords = KECAMATAN_COORDINATES && KECAMATAN_COORDINATES[item.kecamatan];
      if (coords) {
        lat = coords[0] + (Math.random() - 0.5) * 0.012;
        lng = coords[1] + (Math.random() - 0.5) * 0.012;
      } else {
        return;
      }
    }

    const icon = L.divIcon({
      className: '',
      html: `<div class="custom-pin ${pinClass}"><span class="custom-pin-inner">${emoji}</span></div>`,
      iconSize: [28, 28],
      iconAnchor: [14, 28],
      popupAnchor: [0, -30]
    });

    const popupHtml = `
      <div style="min-width:230px;">
        <div style="font-size:11px;font-weight:700;color:#c084fc;text-transform:uppercase;margin-bottom:2px;">${escapeHtml(type)}</div>
        <div style="font-weight:800;font-size:14px;color:#f3f4f6;margin-bottom:6px;">${escapeHtml(label)}</div>
        <div style="font-size:12px;color:#94a3b8;margin-bottom:8px;">📍 Kec. ${escapeHtml(item.kecamatan || '-')}</div>
        ${detailsHtml}
      </div>
    `;

    const marker = L.marker([lat, lng], { icon }).bindPopup(popupHtml);
    _youthMarkersLayer.addLayer(marker);
    bounds.push([lat, lng]);
  }

  // 1. OKP
  _okpList.forEach(o => {
    plotItem(
      o,
      'OKP / Karang Taruna',
      o.nama_okp,
      'pin-purple',
      '🤝',
      `<div style="font-size:12px;color:#e2e8f0;">
        <div><strong>Kategori:</strong> ${escapeHtml(o.kategori || '-')}</div>
        <div><strong>Ketua:</strong> ${escapeHtml(o.nama_ketua || '-')}</div>
        <div><strong>Anggota:</strong> ${(o.jumlah_anggota || 0).toLocaleString('id-ID')} orang</div>
      </div>`
    );
  });

  // 2. Pemuda Pelopor
  _peloporList.forEach(p => {
    plotItem(
      p,
      'Pemuda Pelopor & Inovator',
      p.nama_pemuda,
      'pin-blue',
      '🏆',
      `<div style="font-size:12px;color:#e2e8f0;">
        <div><strong>Bidang:</strong> ${escapeHtml(p.bidang || '-')}</div>
        <div style="color:#60A5FA;margin-top:2px;"><strong>Inovasi:</strong> ${escapeHtml(p.judul_inovasi || '-')}</div>
        <div style="color:#FBBF24;margin-top:2px;">🏆 ${escapeHtml(p.prestasi || '-')}</div>
      </div>`
    );
  });

  // 3. BEDAS Preneur
  _entrepreneurList.forEach(e => {
    plotItem(
      e,
      'BEDAS Preneur (Wirausaha)',
      e.nama_usaha,
      'pin-gold',
      '💡',
      `<div style="font-size:12px;color:#e2e8f0;">
        <div><strong>Pemilik:</strong> ${escapeHtml(e.nama_pemilik)} (${e.usia_pemilik || '-'} thn)</div>
        <div><strong>Bidang Usaha:</strong> ${escapeHtml(e.bidang_usaha)}</div>
        <div style="color:#34D399;font-weight:600;">💰 Omzet: ${escapeHtml(e.omzet_bulanan || '-')}</div>
        <div style="color:#a855f7;font-size:11px;">Legalitas: ${escapeHtml(e.status_legalitas || 'NIB')}</div>
      </div>`
    );
  });

  if (bounds.length > 0) {
    _youthMap.fitBounds(bounds, { padding: [40, 40], maxZoom: 14 });
  }
}

function switchYouthTab(tab) {
  _youthTab = tab;
  const btnOkp = document.getElementById('tab-btn-okp');
  const btnPel = document.getElementById('tab-btn-pelopor');
  const btnBis = document.getElementById('tab-btn-bisnis');

  [btnOkp, btnPel, btnBis].forEach(b => {
    if (b) { b.style.borderBottom = 'none'; b.style.color = 'var(--text-muted)'; }
  });

  if (tab === 'okp' && btnOkp) {
    btnOkp.style.borderBottom = '2px solid #A855F7';
    btnOkp.style.color = 'var(--text-primary)';
  } else if (tab === 'pelopor' && btnPel) {
    btnPel.style.borderBottom = '2px solid #3B82F6';
    btnPel.style.color = 'var(--text-primary)';
  } else if (tab === 'bisnis' && btnBis) {
    btnBis.style.borderBottom = '2px solid #EAB308';
    btnBis.style.color = 'var(--text-primary)';
  }
  renderYouthTabContent();
}

function renderYouthTabContent() {
  const wrap = document.getElementById('youth-content-wrap');
  if (!wrap) return;

  if (_youthTab === 'okp') {
    if (_okpList.length === 0) {
      wrap.innerHTML = '<div class="empty-state">Belum ada data OKP terdaftar. Klik "📥 Data Demo" untuk mengisi sampel.</div>';
      return;
    }
    const rows = _okpList.map((o, i) => `
      <tr>
        <td style="width:40px;text-align:center;">${i + 1}</td>
        <td>
          <div style="font-weight:700;color:var(--text-primary);">${escapeHtml(o.nama_okp)}</div>
          <div style="font-size:12px;color:var(--text-muted);">${escapeHtml(o.singkatan || '-')} • Berdiri: ${o.tahun_berdiri || '-'}</div>
        </td>
        <td><span class="badge" style="background:rgba(168,85,247,0.15);color:#C084FC;">${escapeHtml(o.kategori || 'Kepemudaan')}</span></td>
        <td>📍 Kec. ${escapeHtml(o.kecamatan || '-')}</td>
        <td>${escapeHtml(o.nama_ketua || '-')}</td>
        <td><strong>${(o.jumlah_anggota || 0).toLocaleString('id-ID')}</strong> org</td>
        <td><span style="color:#10B981;font-weight:600;">● Aktif</span></td>
      </tr>
    `).join('');

    wrap.innerHTML = `
      <table class="table">
        <thead>
          <tr>
            <th style="width:40px;text-align:center;">#</th>
            <th>Nama Organisasi</th>
            <th>Kategori</th>
            <th>Wilayah Kecamatan</th>
            <th>Nama Ketua</th>
            <th>Anggota</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>${rows}</tbody>
      </table>
    `;
  } else if (_youthTab === 'pelopor') {
    if (_peloporList.length === 0) {
      wrap.innerHTML = '<div class="empty-state">Belum ada data Pemuda Pelopor. Klik "📥 Data Demo" untuk mengisi sampel.</div>';
      return;
    }
    const rows = _peloporList.map((p, i) => `
      <tr>
        <td style="width:40px;text-align:center;">${i + 1}</td>
        <td>
          <div style="font-weight:700;color:var(--text-primary);">${escapeHtml(p.nama_pemuda)}</div>
          <div style="font-size:12px;color:var(--text-muted);">Usia: ${p.usia || '-'} thn | 📍 ${escapeHtml(p.kecamatan || '-')}</div>
        </td>
        <td><span class="badge" style="background:rgba(59,130,246,0.15);color:#60A5FA;">${escapeHtml(p.bidang)}</span></td>
        <td style="font-size:12.5px;color:var(--text-primary);max-width:240px;">${escapeHtml(p.judul_inovasi || '-')}</td>
        <td>
          <div style="font-size:12px;color:#FBBF24;font-weight:600;">🏆 ${escapeHtml(p.prestasi || '-')}</div>
        </td>
        <td>
          <div style="font-size:12px;color:var(--text-muted);">📍 ${escapeHtml(p.desa || '-')}</div>
        </td>
      </tr>
    `).join('');

    wrap.innerHTML = `
      <table class="table">
        <thead>
          <tr>
            <th style="width:40px;text-align:center;">#</th>
            <th>Nama Pemuda</th>
            <th>Bidang Kepeloporan</th>
            <th>Judul Inovasi / Karya</th>
            <th>Prestasi</th>
            <th>Lokasi Desa</th>
          </tr>
        </thead>
        <tbody>${rows}</tbody>
      </table>
    `;
  } else {
    if (_entrepreneurList.length === 0) {
      wrap.innerHTML = '<div class="empty-state">Belum ada data Wirausaha Muda. Klik "📥 Data Demo" untuk mengisi sampel.</div>';
      return;
    }
    const rows = _entrepreneurList.map((e, i) => `
      <tr>
        <td style="width:40px;text-align:center;">${i + 1}</td>
        <td>
          <div style="font-weight:700;color:var(--text-primary);">${escapeHtml(e.nama_usaha)}</div>
          <div style="font-size:12px;color:var(--text-muted);">Pemilik: ${escapeHtml(e.nama_pemilik)} (${e.usia_pemilik || '-'} thn)</div>
        </td>
        <td><span class="badge" style="background:rgba(234,179,8,0.15);color:#FBBF24;">${escapeHtml(e.bidang_usaha)}</span></td>
        <td>📍 Kec. ${escapeHtml(e.kecamatan || '-')}</td>
        <td style="font-weight:600;color:#34D399;">${escapeHtml(e.omzet_bulanan || '-')}</td>
        <td><span style="font-size:11.5px;color:#A855F7;">${escapeHtml(e.status_legalitas || 'NIB')}</span></td>
        <td><span style="color:#10B981;font-weight:600;">● Binaan Aktif</span></td>
      </tr>
    `).join('');

    wrap.innerHTML = `
      <table class="table">
        <thead>
          <tr>
            <th style="width:40px;text-align:center;">#</th>
            <th>Nama Usaha & Pemilik</th>
            <th>Bidang Usaha</th>
            <th>Wilayah</th>
            <th>Omzet / Bulan</th>
            <th>Legalitas</th>
            <th>Status Binaan</th>
          </tr>
        </thead>
        <tbody>${rows}</tbody>
      </table>
    `;
  }
}

function openYouthModal() {
  document.getElementById('youth-form').reset();
  adjustYouthFormFields();
  openModal('youth-modal');
}

function adjustYouthFormFields() {
  const jenis = document.getElementById('yf-jenis')?.value || 'okp';
  const lblNama = document.getElementById('yf-label-nama');
  const lblKat = document.getElementById('yf-label-kategori');
  const lblPimp = document.getElementById('yf-label-pimpinan');
  const lblInfo = document.getElementById('yf-label-info');

  if (jenis === 'okp') {
    if (lblNama) lblNama.innerHTML = 'Nama Organisasi<span class="req">*</span>';
    if (lblKat) lblKat.innerHTML = 'Kategori Organisasi<span class="req">*</span>';
    if (lblPimp) lblPimp.textContent = 'Nama Ketua';
    if (lblInfo) lblInfo.textContent = 'Estimasi Jumlah Anggota';
  } else if (jenis === 'pelopor') {
    if (lblNama) lblNama.innerHTML = 'Nama Pemuda Pelopor<span class="req">*</span>';
    if (lblKat) lblKat.innerHTML = 'Bidang Kepeloporan<span class="req">*</span>';
    if (lblPimp) lblPimp.textContent = 'Judul Inovasi / Karya';
    if (lblInfo) lblInfo.textContent = 'Prestasi / Penghargaan';
  } else {
    if (lblNama) lblNama.innerHTML = 'Nama Usaha (Brand)<span class="req">*</span>';
    if (lblKat) lblKat.innerHTML = 'Bidang Usaha<span class="req">*</span>';
    if (lblPimp) lblPimp.textContent = 'Nama Pemilik Usaha';
    if (lblInfo) lblInfo.textContent = 'Estimasi Omzet Bulanan';
  }
}

async function submitYouthForm(e) {
  e.preventDefault();
  const btn = document.getElementById('yf-submit-btn');
  btn.disabled = true;
  btn.textContent = 'Menyimpan...';

  const jenis = document.getElementById('yf-jenis').value;
  const nama = document.getElementById('yf-nama').value.trim();
  const kat = document.getElementById('yf-kategori').value.trim();
  const kec = document.getElementById('yf-kecamatan').value;
  const pimp = document.getElementById('yf-pimpinan').value.trim();
  const info = document.getElementById('yf-info').value.trim();
  const alamat = document.getElementById('yf-alamat').value.trim();

  try {
    if (jenis === 'okp') {
      await api.createYouthOKP({
        nama_okp: nama,
        kategori: kat,
        kecamatan: kec,
        nama_ketua: pimp,
        jumlah_anggota: parseInt(info) || 0,
        alamat_sekretariat: alamat
      });
    } else if (jenis === 'pelopor') {
      await api.createYouthPelopor({
        nama_pemuda: nama,
        bidang: kat,
        kecamatan: kec,
        judul_inovasi: pimp,
        prestasi: info,
        desa: alamat
      });
    } else {
      await api.bulkImportYouth('bisnis', [{
        nama_usaha: nama,
        bidang_usaha: kat,
        kecamatan: kec,
        nama_pemilik: pimp,
        omzet_bulanan: info,
        alamat_usaha: alamat,
        status_binaan: 'Aktif'
      }]);
    }
    closeModal('youth-modal');
    await loadYouthData(api);
  } catch (err) {
    alert('Gagal: ' + err.message);
  } finally {
    btn.disabled = false;
    btn.textContent = 'Simpan Data';
  }
}

// ── SEED PILOT DEMO DATA ──────────────────────────────
async function seedYouthDemoData() {
  if (_okpList.length > 0 || _peloporList.length > 0 || _entrepreneurList.length > 0) {
    if (!confirm('Sudah ada data kepemudaan. Lanjutkan memuat data sampel demo pilot?')) return;
  }

  // Gunakan mock data dari API
  _okpList = api._mockYouthOKP ? api._mockYouthOKP() : [];
  _peloporList = api._mockYouthPelopor ? api._mockYouthPelopor() : [];
  _entrepreneurList = api._mockYouthEntrepreneurs ? api._mockYouthEntrepreneurs() : [];

  const elOkp = document.getElementById('stat-youth-okp');
  const elPel = document.getElementById('stat-youth-pelopor');
  const elBis = document.getElementById('stat-youth-bisnis');
  if (elOkp) elOkp.textContent = _okpList.length;
  if (elPel) elPel.textContent = _peloporList.length;
  if (elBis) elBis.textContent = _entrepreneurList.length;

  renderYouthTabContent();
  if (_youthViewMode === 'map') renderYouthMapMarkers();
  alert('✅ Berhasil memuat data sampel pilot kepemudaan (OKP, Pemuda Pelopor, dan BEDAS Preneur)!');
}

// ── CETAK LAPORAN EKSEKUTIF KEPEMUDAAN ────────────────
function printExecutiveReportYouth() {
  const totalOkp = _okpList.length;
  const totalPelopor = _peloporList.length;
  const totalBisnis = _entrepreneurList.length;

  let headers = [];
  let rows = [];

  if (_youthTab === 'okp') {
    headers = [
      { label: 'Nama Organisasi' },
      { label: 'Kategori' },
      { label: 'Kecamatan' },
      { label: 'Nama Ketua' },
      { label: 'Anggota', align: 'center' }
    ];
    rows = _okpList.map(o => [
      o.nama_okp || '-',
      o.kategori || '-',
      o.kecamatan || '-',
      o.nama_ketua || '-',
      (o.jumlah_anggota || 0).toLocaleString('id-ID')
    ]);
  } else if (_youthTab === 'pelopor') {
    headers = [
      { label: 'Nama Pemuda' },
      { label: 'Bidang Kepeloporan' },
      { label: 'Kecamatan / Desa' },
      { label: 'Inovasi / Karya' },
      { label: 'Prestasi' }
    ];
    rows = _peloporList.map(p => [
      p.nama_pemuda || '-',
      p.bidang || '-',
      (p.kecamatan || '-') + ' / ' + (p.desa || '-'),
      p.judul_inovasi || '-',
      p.prestasi || '-'
    ]);
  } else {
    headers = [
      { label: 'Nama Usaha (Brand)' },
      { label: 'Pemilik Usaha' },
      { label: 'Bidang Usaha' },
      { label: 'Kecamatan' },
      { label: 'Omzet Bulanan' },
      { label: 'Legalitas' }
    ];
    rows = _entrepreneurList.map(e => [
      e.nama_usaha || '-',
      (e.nama_pemilik || '-') + ` (${e.usia_pemilik || '-'} th)`,
      e.bidang_usaha || '-',
      e.kecamatan || '-',
      e.omzet_bulanan || '-',
      e.status_legalitas || 'NIB'
    ]);
  }

  printExecutiveReport({
    title: 'REKAPITULASI DATA BIDANG KEPEMUDAAN<br>KABUPATEN BANDUNG TAHUN 2026',
    subtitle: 'Dinas Pemuda dan Olahraga Kabupaten Bandung',
    docNumber: '427.1/DISPORA-BEDAS/PEMUDA/' + new Date().getFullYear(),
    kpis: [
      { label: 'OKP & Karang Taruna', value: totalOkp, sub: 'Organisasi Aktif' },
      { label: 'Pemuda Pelopor', value: totalPelopor, sub: 'Inovator Terpilih' },
      { label: 'BEDAS Preneur', value: totalBisnis, sub: 'Wirausaha Binaan' }
    ],
    headers: headers,
    rows: rows
  });
}

// ── IMPORT KEPEMUDAAN CSV LOGIC ───────────────────────
let _youthImportData = [];
let _youthImportType = 'okp';

function openYouthImportModal() {
  _youthImportData = [];
  const typeSelect = document.getElementById('youth-import-type');
  if (typeSelect) {
    typeSelect.value = _youthTab === 'bisnis' ? 'bisnis' : (_youthTab === 'pelopor' ? 'pelopor' : 'okp');
  }
  _youthImportType = typeSelect ? typeSelect.value : 'okp';

  const fileInput = document.getElementById('youth-csv-file');
  if (fileInput) fileInput.value = '';
  const prevWrap = document.getElementById('youth-import-preview-wrap');
  if (prevWrap) prevWrap.style.display = 'none';
  const btn = document.getElementById('btn-eksekusi-import-youth');
  if (btn) {
    btn.disabled = true;
    btn.textContent = 'Mulai Impor Data';
  }
  openModal('youth-import-modal');
}

function unduhTemplateYouthCSV(isChangeOnly = false) {
  const type = document.getElementById('youth-import-type')?.value || 'okp';
  const hintEl = document.getElementById('youth-import-hint');
  if (hintEl) {
    if (type === 'okp') {
      hintEl.innerHTML = 'Format kolom untuk OKP: <code style="color:#A855F7;">Nama Organisasi, Singkatan, Kategori, Kecamatan, Nama Ketua, Jumlah Anggota, Alamat</code>';
    } else if (type === 'pelopor') {
      hintEl.innerHTML = 'Format kolom untuk Pemuda Pelopor: <code style="color:#3B82F6;">Nama Pemuda, Usia, Bidang, Kecamatan, Desa, Inovasi, Prestasi</code>';
    } else {
      hintEl.innerHTML = 'Format untuk Wirausaha: <code style="color:#EAB308;">Nama Usaha, Nama Pemilik, Usia, Bidang Usaha, Kecamatan, Omzet Bulanan, Legalitas</code>';
    }
  }
  if (isChangeOnly === true) return;

  let csvContent = '';
  let filename = '';
  if (type === 'okp') {
    csvContent = 'data:text/csv;charset=utf-8,\uFEFF' + 
      'Nama Organisasi,Singkatan,Kategori,Kecamatan,Nama Ketua,Jumlah Anggota,Alamat Sekretariat\n' +
      'Karang Taruna Desa Soreang,KTDS,Karang Taruna,Soreang,Ahmad Fauzi,120,Jl. Al-Fathu Soreang No. 12\n' +
      'Pemuda Muhammadiyah,PM,Keagamaan,Baleendah,Rizki Pratama,85,Jl. Raya Banjaran No. 45\n' +
      'Generasi Muda DDI,GMDDI,Kepemudaan,Cileunyi,Dadan Hamdani,60,Kompleks Bumi Orange\n';
    filename = 'TEMPLATE_IMPORT_OKP_KARANG_TARUNA.csv';
  } else if (type === 'pelopor') {
    csvContent = 'data:text/csv;charset=utf-8,\uFEFF' +
      'Nama Pemuda,Usia,Bidang,Kecamatan,Desa,Judul Inovasi,Prestasi\n' +
      'Mochammad Iqbal,26,Lingkungan Hidup,Dayeuhkolot,Dayeuhkolot,Bank Sampah Digital & Maggot,Juara 1 Kab. Bandung 2025\n' +
      'Sarah Amalia,24,Pendidikan,Cimenyan,Ciburial,Rumah Baca Bale Pintar,Juara 2 Jawa Barat 2024\n' +
      'Danu Prayoga,27,Teknologi,Ciwidey,Panundaan,Sensor IoT Greenhouse Strawberry,Finalis Nasional Kemenpora 2025\n';
    filename = 'TEMPLATE_IMPORT_PEMUDA_PELOPOR.csv';
  } else {
    csvContent = 'data:text/csv;charset=utf-8,\uFEFF' + 
      'Nama Usaha,Nama Pemilik,Usia,Bidang Usaha,Kecamatan,Omzet Bulanan,Legalitas\n' +
      'Kopi Bedas Puntang Heritage,Asep Saepuloh,27,Agribisnis,Cimaung,Rp 25.000.000 - Rp 50.000.000,NIB & PIRT\n' +
      'Sepatu Handmade Cibaduyut,Rian Hidayat,28,Industri Kreatif,Cangkuang,Rp 15.000.000 - Rp 30.000.000,NIB & Halal\n' +
      'Snack Keripik Singkong Baraya,Fitri Handayani,24,Kuliner,Majalaya,Rp 10.000.000 - Rp 20.000.000,NIB & Halal\n';
    filename = 'TEMPLATE_IMPORT_BEDAS_PRENEUR.csv';
  }
  const encoded = encodeURI(csvContent);
  const a = document.createElement('a');
  a.href = encoded;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
}

function parseCSVLineYouth(line, delimiter) {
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

function bacaBerkasYouthCSV(e) {
  const file = e.target.files[0];
  if (!file) return;
  _youthImportType = document.getElementById('youth-import-type').value;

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
    
    _youthImportData = [];
    for (let i = 1; i < lines.length; i++) {
      const cols = parseCSVLineYouth(lines[i], delimiter);
      if (cols.length >= 2 && cols[0]) {
        if (_youthImportType === 'okp') {
          _youthImportData.push({
            nama_okp: cols[0] || 'OKP',
            singkatan: cols[1] || '',
            kategori: cols[2] || 'Kepemudaan',
            kecamatan: cols[3] || 'Soreang',
            nama_ketua: cols[4] || '',
            jumlah_anggota: parseInt(cols[5]) || 0,
            alamat_sekretariat: cols[6] || '',
          });
        } else if (_youthImportType === 'pelopor') {
          _youthImportData.push({
            nama_pemuda: cols[0] || 'Pemuda Pelopor',
            usia: parseInt(cols[1]) || 25,
            bidang: cols[2] || 'Inovasi',
            kecamatan: cols[3] || 'Soreang',
            desa: cols[4] || '',
            judul_inovasi: cols[5] || '',
            prestasi: cols[6] || ''
          });
        } else {
          _youthImportData.push({
            nama_usaha: cols[0] || 'Usaha Baru',
            nama_pemilik: cols[1] || '',
            usia_pemilik: parseInt(cols[2]) || 25,
            bidang_usaha: cols[3] || 'Industri Kreatif',
            kecamatan: cols[4] || 'Soreang',
            omzet_bulanan: cols[5] || 'Rp 5.000.000 - Rp 15.000.000',
            status_legalitas: cols[6] || 'NIB',
            status_binaan: 'Aktif',
          });
        }
      }
    }

    const prevWrap = document.getElementById('youth-import-preview-wrap');
    const tbody = document.getElementById('youth-import-preview-tbody');
    const countLbl = document.getElementById('youth-import-count-lbl');
    const btn = document.getElementById('btn-eksekusi-import-youth');

    if (_youthImportData.length === 0) {
      alert('Tidak ada baris data valid yang terbaca.');
      return;
    }

    countLbl.textContent = `Pratinjau Data (${_youthImportData.length} data siap diimpor):`;
    const previewRows = _youthImportData.slice(0, 5).map(r => {
      const col1 = r.nama_okp || r.nama_pemuda || r.nama_usaha;
      const col2 = r.kategori || r.bidang || r.bidang_usaha;
      const col3 = r.nama_ketua || r.judul_inovasi || r.nama_pemilik;
      const col4 = r.kecamatan;
      return `
        <tr>
          <td><strong>${escapeHtml(col1)}</strong></td>
          <td><span class="badge" style="font-size:11px;">${escapeHtml(col2)}</span></td>
          <td>${escapeHtml(col3)}</td>
          <td>${escapeHtml(col4)}</td>
        </tr>
      `;
    }).join('');

    tbody.innerHTML = previewRows + (_youthImportData.length > 5 ? `<tr><td colspan="4" style="text-align:center;color:var(--text-muted);font-style:italic;">... dan ${_youthImportData.length - 5} baris lainnya</td></tr>` : '');
    prevWrap.style.display = 'block';

    btn.disabled = false;
    btn.textContent = `Mulai Impor (${_youthImportData.length} Data)`;
  };
  reader.readAsText(file);
}

async function eksekusiImportYouth() {
  if (!_youthImportData || _youthImportData.length === 0) return;
  const btn = document.getElementById('btn-eksekusi-import-youth');
  btn.disabled = true;
  btn.textContent = 'Mengimpor ke Sistem...';

  try {
    await api.bulkImportYouth(_youthImportType, _youthImportData);
    alert(`Alhamdulillah! Berhasil mengimpor ${_youthImportData.length} data kepemudaan ke sistem!`);
    closeModal('youth-import-modal');
    await loadYouthData(api);
  } catch (err) {
    alert('Gagal mengimpor data kepemudaan: ' + err.message);
  } finally {
    btn.disabled = false;
    btn.textContent = 'Mulai Impor Data';
  }
}
