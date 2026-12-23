// ─────────────────────────────────────────────────────
// ATLET & CABOR VIEW — SIPELOR BEDAS
// Sinergi DISPORA & KONI Kabupaten Bandung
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

let _atletList = [];
let _caborList = [];
let _atletSearch = '';
let _atletCabor = '';
let _atletStatus = '';

const DEFAULT_CABOR = [
  "Dayung (PODSI)", "Angkat Besi (PABSI)", "Bulutangkis (PBSI)", "Pencak Silat (IPSI)",
  "Sepak Bola (PSSI / Askab)", "Taekwondo (TI)", "Panahan (PERPANI)", "Atletik (PASI)",
  "Bola Voli (PBVSI)", "Bola Basket (PERBASI)", "Renang (PRSI)", "Catur (PERCASI)"
];

async function renderAtlet(api, container) {
  container.innerHTML = `
  <div class="page-header">
    <div class="page-header-left">
      <div class="page-title">Basis Data Atlet & Cabang Olahraga</div>
      <div class="page-subtitle">Sinergi DISPORA & KONI Kabupaten Bandung — Manajemen atlet, cabor, dan rekam medali.</div>
    </div>
    <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;">
      <button class="btn btn-secondary" onclick="seedAtletDemoData()" title="Muat sampel atlet binaan KONI Kab. Bandung">
        📥 Data Demo
      </button>
      <button class="btn btn-secondary" onclick="printExecutiveReportAtlet()" title="Cetak Rekap Resmi Berkop DISPORA">
        🖨️ Cetak Laporan
      </button>
      <button class="btn btn-secondary" onclick="openAtletImportModal()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>
        Impor Data
      </button>
      <button class="btn btn-secondary" onclick="exportAtletCSV()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
        Ekspor
      </button>
      <button class="btn btn-gradient" onclick="openAtletModal()">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>
        Tambah Atlet
      </button>
    </div>
  </div>

  <!-- STATS CARDS -->
  <div class="stats-grid" id="atlet-stats-grid">
    <div class="stat-card">
      <div class="stat-icon purple">🏅</div>
      <div class="stat-info">
        <div class="stat-label">Total Atlet Binaan</div>
        <div class="stat-value" id="stat-atlet-total">0</div>
        <div class="stat-change up">KONI & Dispora</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon green">🥇</div>
      <div class="stat-info">
        <div class="stat-label">Atlet Porprov / PON</div>
        <div class="stat-value" id="stat-atlet-porprov" style="color:#34D399;">0</div>
        <div class="stat-change up">Pilar Prestasi Daerah</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon orange">🏸</div>
      <div class="stat-info">
        <div class="stat-label">Cabang Olahraga</div>
        <div class="stat-value" id="stat-atlet-cabor">12</div>
        <div class="stat-change">Pengcab Terdaftar</div>
      </div>
    </div>
    <div class="stat-card">
      <div class="stat-icon blue">🏆</div>
      <div class="stat-info">
        <div class="stat-label">Medali Tercatat</div>
        <div class="stat-value" id="stat-atlet-medali" style="color:#60A5FA;">48</div>
        <div class="stat-change up">Emas, Perak, Perunggu</div>
      </div>
    </div>
  </div>

  <!-- CONTROLS -->
  <div class="card">
    <div class="table-controls" style="flex-wrap:wrap;gap:12px;">
      <div class="table-search" style="min-width:240px;flex:1;">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>
        <input type="text" placeholder="Cari nama atlet, NIK, klub, atau kecamatan..." oninput="filterAtletSearch(this.value)" />
      </div>

      <select class="form-control form-select" id="filter-atlet-cabor" style="width:auto;min-width:180px;" onchange="filterAtletCabor(this.value)">
        <option value="">Semua Cabang Olahraga</option>
        ${DEFAULT_CABOR.map(c => `<option value="${c}">${c}</option>`).join('')}
      </select>

      <select class="form-control form-select" id="filter-atlet-status" style="width:auto;min-width:160px;" onchange="filterAtletStatus(this.value)">
        <option value="">Semua Pembinaan</option>
        <option value="Porprov & PON Jabar">Porprov & PON Jabar</option>
        <option value="Porprov Kab. Bandung">Porprov Kab. Bandung</option>
        <option value="Pelatcab Kab. Bandung">Pelatcab Kab. Bandung</option>
        <option value="Popda">Popda (Pelajar)</option>
        <option value="Binaan Dispora">Binaan Dispora</option>
      </select>
    </div>

    <div class="table-wrap" id="atlet-table-wrap">
      <div class="page-loader"><span class="spinner"></span></div>
    </div>
  </div>

  <!-- MODAL TAMBAH / EDIT ATLET -->
  <div class="modal-overlay" id="atlet-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title" id="atlet-modal-title">Tambah Atlet Binaan Baru</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('atlet-modal')">✕</button>
      </div>
      <div class="modal-body">
        <form id="atlet-form" onsubmit="submitAtletForm(event)">
          <input type="hidden" id="af-id" />

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Nama Lengkap Atlet<span class="req">*</span></label>
              <input type="text" class="form-control" id="af-nama" placeholder="cth: Rizky Ramadhani Pratama" required />
            </div>
            <div class="form-group">
              <label class="form-label">Nomor Induk Kependudukan (NIK)<span class="req">*</span></label>
              <input type="text" class="form-control" id="af-nik" placeholder="3204..." required maxlength="16" />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Cabang Olahraga (Cabor)<span class="req">*</span></label>
              <select class="form-control form-select" id="af-cabor" required>
                ${DEFAULT_CABOR.map(c => `<option value="${c}">${c}</option>`).join('')}
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Jenis Kelamin<span class="req">*</span></label>
              <select class="form-control form-select" id="af-gender" required>
                <option value="L">Laki-laki</option>
                <option value="P">Perempuan</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Kecamatan Domisili<span class="req">*</span></label>
              <select class="form-control form-select" id="af-kecamatan" required>
                <option value="">Pilih Kecamatan...</option>
                ${KECAMATAN_KAB_BANDUNG.map(k => `<option value="${k}">${k}</option>`).join('')}
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Desa / Kelurahan</label>
              <input type="text" class="form-control" id="af-desa" placeholder="cth: Desa Margamukti" />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Status Pembinaan<span class="req">*</span></label>
              <select class="form-control form-select" id="af-status" required>
                <option value="Porprov & PON Jabar">Porprov & PON Jabar</option>
                <option value="Porprov Kab. Bandung">Porprov Kab. Bandung</option>
                <option value="Pelatcab Kab. Bandung">Pelatcab Kab. Bandung</option>
                <option value="Popda">Popda (Pelajar)</option>
                <option value="Binaan Dispora">Binaan Dispora</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Nama Klub / Sasana / Dojang</label>
              <input type="text" class="form-control" id="af-klub" placeholder="cth: Cileunca Rowing Club" />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Tanggal Lahir</label>
              <input type="date" class="form-control" id="af-tgl-lahir" />
            </div>
            <div class="form-group">
              <label class="form-label">No. HP / WhatsApp Atlet</label>
              <input type="text" class="form-control" id="af-hp" placeholder="08..." />
            </div>
          </div>

          <div class="form-group">
            <label class="form-label">Foto Atlet (URL atau Unggah)</label>
            <input type="text" class="form-control" id="af-foto" placeholder="https://..." />
          </div>

          <div class="modal-footer" style="padding-top:16px;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('atlet-modal')">Batal</button>
            <button type="submit" class="btn btn-gradient" id="af-submit-btn">Simpan Data Atlet</button>
          </div>
        </form>
      </div>
    </div>
  </div>

  <!-- MODAL IMPORT ATLET -->
  <div class="modal-overlay" id="atlet-import-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title">📥 Impor Data Atlet (CSV/Excel)</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('atlet-import-modal')">✕</button>
      </div>
      <div class="modal-body">
        <div style="background:rgba(56,189,248,0.08);border:1px solid rgba(56,189,248,0.2);padding:14px;border-radius:8px;margin-bottom:16px;">
          <div style="font-weight:700;color:#38BDF8;font-size:13px;margin-bottom:6px;">📋 Petunjuk Format Berkas Atlet</div>
          <div style="font-size:12.5px;color:var(--text-secondary);line-height:1.5;">
            Unggah berkas <strong>.CSV</strong> (pemisah koma atau titik koma). Urutan kolom yang didukung:<br>
            <code style="color:#A855F7;">Nama Lengkap, NIK, Cabang Olahraga, Jenis Kelamin (L/P), Kecamatan, Desa, Status Pembinaan, Klub, No HP</code>
          </div>
          <div style="margin-top:10px;">
            <button type="button" class="btn btn-secondary btn-sm" onclick="unduhTemplateAtletCSV()">
              📄 Unduh Format Template CSV Atlet
            </button>
          </div>
        </div>

        <div class="form-group">
          <label class="form-label">Pilih Berkas CSV / Text (*.csv, *.txt)<span class="req">*</span></label>
          <input type="file" id="atlet-csv-file" accept=".csv, .txt" class="form-control" onchange="bacaBerkasAtletCSV(event)" />
        </div>

        <div id="atlet-import-preview-wrap" style="display:none;margin-top:16px;">
          <div style="font-size:13px;font-weight:700;color:var(--text-primary);margin-bottom:8px;" id="atlet-import-count-lbl">
            Pratinjau Data Atlet:
          </div>
          <div style="max-height:220px;overflow:auto;border:1px solid rgba(255,255,255,0.1);border-radius:8px;">
            <table class="table" style="font-size:12px;">
              <thead>
                <tr>
                  <th>Nama Atlet</th>
                  <th>NIK</th>
                  <th>Cabor</th>
                  <th>L/P</th>
                  <th>Kecamatan</th>
                </tr>
              </thead>
              <tbody id="atlet-import-preview-tbody"></tbody>
            </table>
          </div>
        </div>

        <div class="modal-footer" style="padding-top:16px;margin-top:16px;">
          <button type="button" class="btn btn-secondary" onclick="closeModal('atlet-import-modal')">Batal</button>
          <button type="button" class="btn btn-gradient" id="btn-eksekusi-import-atlet" onclick="eksekusiImportAtlet()" disabled>
            Mulai Impor Data Atlet
          </button>
        </div>
      </div>
    </div>
  </div>
  `;

  await loadAtletData(api);
}

async function loadAtletData(api) {
  const wrap = document.getElementById('atlet-table-wrap');
  if (!wrap) return;

  try {
    _atletList = await api.getAtletList();
    updateAtletStats();
    renderAtletTable();
  } catch (err) {
    wrap.innerHTML = `<div class="empty-state">Gagal memuat data atlet: ${err.message}</div>`;
  }
}

function updateAtletStats() {
  const total = _atletList.length;
  const porprov = _atletList.filter(a => (a.status_pembinaan || '').includes('Porprov') || (a.status_pembinaan || '').includes('PON')).length;

  const elTot = document.getElementById('stat-atlet-total');
  const elPor = document.getElementById('stat-atlet-porprov');
  if (elTot) elTot.textContent = total;
  if (elPor) elPor.textContent = porprov;
}

function renderAtletTable() {
  const wrap = document.getElementById('atlet-table-wrap');
  if (!wrap) return;

  const filtered = _atletList.filter(a => {
    const matchSearch = !_atletSearch ||
      (a.nama_lengkap || '').toLowerCase().includes(_atletSearch.toLowerCase()) ||
      (a.nik || '').includes(_atletSearch) ||
      (a.nama_klub || '').toLowerCase().includes(_atletSearch.toLowerCase()) ||
      (a.kecamatan || '').toLowerCase().includes(_atletSearch.toLowerCase());

    const matchCabor = !_atletCabor || a.nama_cabor === _atletCabor;
    const matchStatus = !_atletStatus || a.status_pembinaan === _atletStatus;

    return matchSearch && matchCabor && matchStatus;
  });

  if (filtered.length === 0) {
    wrap.innerHTML = `
      <div class="empty-state" style="padding:48px 20px;text-align:center;">
        <div style="font-size:36px;margin-bottom:12px;">🏃</div>
        <div style="font-size:16px;font-weight:700;color:var(--text-primary);">Tidak ada data atlet yang sesuai filter</div>
      </div>
    `;
    return;
  }

  const rows = filtered.map((a, i) => {
    const foto = a.foto_url || 'images/sipelor.png';
    const genderBadge = a.jenis_kelamin === 'P' ? '<span style="color:#EC4899;font-weight:700;">♀ Putri</span>' : '<span style="color:#38BDF8;font-weight:700;">♂ Putra</span>';
    
    let statusColor = '#38BDF8';
    if ((a.status_pembinaan || '').includes('PON')) statusColor = '#F59E0B';
    if ((a.status_pembinaan || '').includes('Porprov')) statusColor = '#10B981';

    return `
      <tr>
        <td style="width:40px;text-align:center;color:var(--text-muted);">${i + 1}</td>
        <td>
          <div style="display:flex;align-items:center;gap:12px;">
            <div style="width:40px;height:40px;border-radius:50%;background:#1E293B;overflow:hidden;flex-shrink:0;">
              <img src="${foto}" alt="${escapeHtml(a.nama_lengkap)}" style="width:100%;height:100%;object-fit:cover;" onerror="this.src='images/sipelor.png'" />
            </div>
            <div>
              <div style="font-weight:700;color:var(--text-primary);font-size:14px;">${escapeHtml(a.nama_lengkap)}</div>
              <div style="font-size:11.5px;color:var(--text-muted);">NIK: ${escapeHtml(a.nik || '-')} • ${genderBadge}</div>
            </div>
          </div>
        </td>
        <td>
          <span style="font-weight:600;color:var(--text-primary);">${escapeHtml(a.nama_cabor || '-')}</span>
          <div style="font-size:11.5px;color:var(--text-muted);">${escapeHtml(a.nama_klub || 'Klub Daerah')}</div>
        </td>
        <td>
          <span style="display:inline-block;padding:3px 10px;border-radius:20px;font-size:11.5px;font-weight:700;background:rgba(255,255,255,0.06);color:${statusColor};border:1px solid ${statusColor}44;">
            ${escapeHtml(a.status_pembinaan || 'Pelatcab')}
          </span>
        </td>
        <td>
          <div style="font-size:12.5px;color:var(--text-primary);">📍 Kec. ${escapeHtml(a.kecamatan || '-')}</div>
          <div style="font-size:11.5px;color:var(--text-muted);">${escapeHtml(a.desa_kelurahan || '')}</div>
        </td>
        <td>
          <span style="color:#10B981;font-size:12px;font-weight:600;">● Aktif</span>
        </td>
        <td style="text-align:right;">
          <button class="btn btn-ghost btn-sm" onclick="editAtletModal(${a.id})" title="Edit Data">✏️</button>
          <button class="btn btn-ghost btn-sm" style="color:#EF4444;" onclick="deleteAtletConfirm(${a.id})" title="Hapus">🗑️</button>
        </td>
      </tr>
    `;
  }).join('');

  wrap.innerHTML = `
    <table class="table">
      <thead>
        <tr>
          <th style="width:40px;text-align:center;">#</th>
          <th>Nama Atlet & Identitas</th>
          <th>Cabor & Klub</th>
          <th>Status Pembinaan</th>
          <th>Domisili Wilayah</th>
          <th>Status</th>
          <th style="text-align:right;">Aksi</th>
        </tr>
      </thead>
      <tbody>
        ${rows}
      </tbody>
    </table>
  `;
}

function filterAtletSearch(v) { _atletSearch = v; renderAtletTable(); }
function filterAtletCabor(v) { _atletCabor = v; renderAtletTable(); }
function filterAtletStatus(v) { _atletStatus = v; renderAtletTable(); }

function openAtletModal() {
  document.getElementById('atlet-form').reset();
  document.getElementById('af-id').value = '';
  document.getElementById('atlet-modal-title').textContent = 'Tambah Atlet Binaan Baru';
  openModal('atlet-modal');
}

function editAtletModal(id) {
  const item = _atletList.find(a => a.id === id);
  if (!item) return;

  document.getElementById('af-id').value = item.id;
  document.getElementById('af-nama').value = item.nama_lengkap || '';
  document.getElementById('af-nik').value = item.nik || '';
  document.getElementById('af-cabor').value = item.nama_cabor || DEFAULT_CABOR[0];
  document.getElementById('af-gender').value = item.jenis_kelamin || 'L';
  document.getElementById('af-kecamatan').value = item.kecamatan || '';
  document.getElementById('af-desa').value = item.desa_kelurahan || '';
  document.getElementById('af-status').value = item.status_pembinaan || 'Pelatcab Kab. Bandung';
  document.getElementById('af-klub').value = item.nama_klub || '';
  document.getElementById('af-tgl-lahir').value = item.tanggal_lahir || '';
  document.getElementById('af-hp').value = item.no_hp || '';
  document.getElementById('af-foto').value = item.foto_url || '';

  document.getElementById('atlet-modal-title').textContent = 'Edit Data Atlet';
  openModal('atlet-modal');
}

async function submitAtletForm(e) {
  e.preventDefault();
  const btn = document.getElementById('af-submit-btn');
  btn.disabled = true;
  btn.textContent = 'Menyimpan...';

  const id = document.getElementById('af-id').value;
  const payload = {
    nama_lengkap: document.getElementById('af-nama').value.trim(),
    nik: document.getElementById('af-nik').value.trim(),
    nama_cabor: document.getElementById('af-cabor').value,
    jenis_kelamin: document.getElementById('af-gender').value,
    kecamatan: document.getElementById('af-kecamatan').value,
    desa_kelurahan: document.getElementById('af-desa').value.trim(),
    status_pembinaan: document.getElementById('af-status').value,
    nama_klub: document.getElementById('af-klub').value.trim(),
    tanggal_lahir: document.getElementById('af-tgl-lahir').value || null,
    no_hp: document.getElementById('af-hp').value.trim() || null,
    foto_url: document.getElementById('af-foto').value.trim() || null,
  };

  try {
    if (id) {
      await api.updateAtlet(id, payload);
    } else {
      await api.createAtlet(payload);
    }
    closeModal('atlet-modal');
    await loadAtletData(api);
  } catch (err) {
    alert('Gagal menyimpan atlet: ' + err.message);
  } finally {
    btn.disabled = false;
    btn.textContent = 'Simpan Data Atlet';
  }
}

async function deleteAtletConfirm(id) {
  if (!confirm('Hapus data atlet ini?')) return;
  try {
    await api.deleteAtlet(id);
    await loadAtletData(api);
  } catch (err) {
    alert('Gagal menghapus atlet: ' + err.message);
  }
}

function exportAtletCSV() {
  if (!_atletList || _atletList.length === 0) {
    alert('Tidak ada data atlet');
    return;
  }
  const headers = ['No', 'Nama Lengkap', 'NIK', 'Jenis Kelamin', 'Cabor', 'Status Pembinaan', 'Klub', 'Kecamatan', 'Desa'];
  const rows = _atletList.map((a, i) => [
    i + 1,
    `"${(a.nama_lengkap || '').replace(/"/g, '""')}"`,
    `"${a.nik || ''}"`,
    `"${a.jenis_kelamin || ''}"`,
    `"${a.nama_cabor || ''}"`,
    `"${a.status_pembinaan || ''}"`,
    `"${(a.nama_klub || '').replace(/"/g, '""')}"`,
    `"${a.kecamatan || ''}"`,
    `"${a.desa_kelurahan || ''}"`,
  ]);

  const csvContent = 'data:text/csv;charset=utf-8,\uFEFF' + [headers.join(','), ...rows.map(r => r.join(','))].join('\n');
  const encodedUri = encodeURI(csvContent);
  const link = document.createElement('a');
  link.setAttribute('href', encodedUri);
  link.setAttribute('download', `DATA_ATLET_KAB_BANDUNG_${new Date().toISOString().slice(0, 10)}.csv`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
}

// ── IMPORT ATLET CSV LOGIC ────────────────────────────
let _atletImportData = [];

function openAtletImportModal() {
  _atletImportData = [];
  const fileInput = document.getElementById('atlet-csv-file');
  if (fileInput) fileInput.value = '';
  const prevWrap = document.getElementById('atlet-import-preview-wrap');
  if (prevWrap) prevWrap.style.display = 'none';
  const btn = document.getElementById('btn-eksekusi-import-atlet');
  if (btn) {
    btn.disabled = true;
    btn.textContent = 'Mulai Impor Data Atlet';
  }
  openModal('atlet-import-modal');
}

function unduhTemplateAtletCSV() {
  const csvContent = 'data:text/csv;charset=utf-8,\uFEFF' + 
    'Nama Lengkap,NIK,Cabang Olahraga,Jenis Kelamin (L/P),Kecamatan,Desa,Status Pembinaan,Klub,No HP\n' +
    'Rizky Ramadhani Pratama,3204051204020001,Dayung (PODSI),L,Pangalengan,Desa Margamukti,Porprov & PON Jabar,Cileunca Rowing Club,081220112233\n' +
    'Siti Nurhaliza Putri,3204126508050003,Angkat Besi (PABSI),P,Soreang,Desa Panyirapan,Pelatcab Kab. Bandung,SJH Weightlifting Club,082119887766\n' +
    'Fajar Hendrawan,3204191501040002,Bulutangkis (PBSI),L,Baleendah,Kelurahan Baleendah,Porprov Kab. Bandung,PB Mutiara Bedas,085722334455\n';
  const encoded = encodeURI(csvContent);
  const a = document.createElement('a');
  a.href = encoded;
  a.download = 'TEMPLATE_IMPORT_ATLET.csv';
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
}

function parseCSVLineAtlet(line, delimiter) {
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

function bacaBerkasAtletCSV(e) {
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
    
    _atletImportData = [];
    for (let i = 1; i < lines.length; i++) {
      const cols = parseCSVLineAtlet(lines[i], delimiter);
      if (cols.length >= 2 && cols[0]) {
        _atletImportData.push({
          nama_lengkap: cols[0] || 'Atlet Tanpa Nama',
          nik: cols[1] || '',
          nama_cabor: cols[2] || DEFAULT_CABOR[0],
          jenis_kelamin: (cols[3] || 'L').toUpperCase().startsWith('P') ? 'P' : 'L',
          kecamatan: cols[4] || 'Soreang',
          desa_kelurahan: cols[5] || '',
          status_pembinaan: cols[6] || 'Pelatcab Kab. Bandung',
          nama_klub: cols[7] || '',
          no_hp: cols[8] || '',
        });
      }
    }

    const prevWrap = document.getElementById('atlet-import-preview-wrap');
    const tbody = document.getElementById('atlet-import-preview-tbody');
    const countLbl = document.getElementById('atlet-import-count-lbl');
    const btn = document.getElementById('btn-eksekusi-import-atlet');

    if (_atletImportData.length === 0) {
      alert('Tidak ada baris data valid yang terbaca.');
      return;
    }

    countLbl.textContent = `Pratinjau Data (${_atletImportData.length} atlet siap diimpor):`;
    const previewRows = _atletImportData.slice(0, 5).map(r => `
      <tr>
        <td><strong>${escapeHtml(r.nama_lengkap)}</strong></td>
        <td>${escapeHtml(r.nik)}</td>
        <td>${escapeHtml(r.nama_cabor)}</td>
        <td><span class="badge" style="font-size:11px;">${escapeHtml(r.jenis_kelamin)}</span></td>
        <td>${escapeHtml(r.kecamatan)}</td>
      </tr>
    `).join('');

    tbody.innerHTML = previewRows + (_atletImportData.length > 5 ? `<tr><td colspan="5" style="text-align:center;color:var(--text-muted);font-style:italic;">... dan ${_atletImportData.length - 5} baris lainnya</td></tr>` : '');
    prevWrap.style.display = 'block';

    btn.disabled = false;
    btn.textContent = `Mulai Impor (${_atletImportData.length} Atlet)`;
  };
  reader.readAsText(file);
}

async function eksekusiImportAtlet() {
  if (!_atletImportData || _atletImportData.length === 0) return;
  const btn = document.getElementById('btn-eksekusi-import-atlet');
  btn.disabled = true;
  btn.textContent = 'Mengimpor ke Sistem...';

  try {
    await api.bulkImportAtlet(_atletImportData);
    alert(`Alhamdulillah! Berhasil mengimpor ${_atletImportData.length} data atlet ke sistem!`);
    closeModal('atlet-import-modal');
    await loadAtletData(api);
  } catch (err) {
    alert('Gagal mengimpor data atlet: ' + err.message);
  } finally {
    btn.disabled = false;
    btn.textContent = 'Mulai Impor Data Atlet';
  }
}


// ═══════════════════════════════════════════════════════════
//  SEED PILOT DEMO DATA ATLET & CABOR
// ═══════════════════════════════════════════════════════════

async function seedAtletDemoData() {
  if (_atletList.length > 0) {
    if (!confirm('Sudah ada data atlet. Lanjutkan memuat data sampel demo binaan KONI?')) return;
  }

  const demoData = [
    { nama_lengkap: 'Rizky Ramadhani Pratama', nik: '3204051204020001', jenis_kelamin: 'L', nama_cabor: 'Dayung (PODSI)', status_pembinaan: 'Porprov & PON Jabar', nama_klub: 'Cileunca Rowing Club', kecamatan: 'Pangalengan', desa_kelurahan: 'Desa Margamukti', no_hp: '081223456780' },
    { nama_lengkap: 'Siti Nurhaliza Putri', nik: '3204126508050003', jenis_kelamin: 'P', nama_cabor: 'Angkat Besi (PABSI)', status_pembinaan: 'Pelatcab Kab. Bandung', nama_klub: 'SJH Weightlifting Club', kecamatan: 'Soreang', desa_kelurahan: 'Desa Panyirapan', no_hp: '082119876540' },
    { nama_lengkap: 'Fajar Hendrawan', nik: '3204191501040002', jenis_kelamin: 'L', nama_cabor: 'Bulutangkis (PBSI)', status_pembinaan: 'Porprov Kab. Bandung', nama_klub: 'PB Mutiara Bedas', kecamatan: 'Baleendah', desa_kelurahan: 'Kelurahan Baleendah', no_hp: '085721112230' },
    { nama_lengkap: 'Aura Cindy Lestari', nik: '3204284507030004', jenis_kelamin: 'P', nama_cabor: 'Pencak Silat (IPSI)', status_pembinaan: 'Porprov Kab. Bandung', nama_klub: 'Padepokan Silat Bedas', kecamatan: 'Ciwidey', desa_kelurahan: 'Desa Ciwidey', no_hp: '081394556670' },
    { nama_lengkap: 'Dimas Wahyu Nugraha', nik: '3204081011030005', jenis_kelamin: 'L', nama_cabor: 'Panahan (PERPANI)', status_pembinaan: 'Pelatcab Kab. Bandung', nama_klub: 'Bedas Archery Club', kecamatan: 'Cileunyi', desa_kelurahan: 'Desa Cimekar', no_hp: '082218765430' },
    { nama_lengkap: 'Muhammad Raihan', nik: '3204152002040006', jenis_kelamin: 'L', nama_cabor: 'Renang (PRSI)', status_pembinaan: 'Porprov Kab. Bandung', nama_klub: 'Aquatic Jalak Harupat', kecamatan: 'Kutawaringin', desa_kelurahan: 'Desa Kopo', no_hp: '081987654320' },
    { nama_lengkap: 'Dinda Rahmawati', nik: '3204165509050007', jenis_kelamin: 'P', nama_cabor: 'Taekwondo (TI)', status_pembinaan: 'Pelatcab Kab. Bandung', nama_klub: 'Bedas Taekwondo Center', kecamatan: 'Majalaya', desa_kelurahan: 'Desa Majalaya', no_hp: '087823456780' },
    { nama_lengkap: 'Bagus Triyono', nik: '3204111203030008', jenis_kelamin: 'L', nama_cabor: 'Sepak Bola (PSSI / PERSIKAB)', status_pembinaan: 'Porprov & PON Jabar', nama_klub: 'Persikab Junior', kecamatan: 'Soreang', desa_kelurahan: 'Desa Soreang', no_hp: '085223344550' }
  ];

  try {
    await api.bulkImportAtlet(demoData);
    alert('✅ Berhasil memuat data sampel atlet binaan KONI & DISPORA!');
    await loadAtletData(api);
  } catch (err) {
    demoData.forEach((d, i) => { d.id = Date.now() + i; _atletList.push(d); });
    updateAtletStats();
    renderAtletTable();
    alert('✅ Data sampel atlet dimuat (mode lokal).');
  }
}

// ═══════════════════════════════════════════════════════════
//  CETAK LAPORAN EKSEKUTIF ATLET & CABOR
// ═══════════════════════════════════════════════════════════

function printExecutiveReportAtlet() {
  if (_atletList.length === 0) {
    alert('Belum ada data atlet untuk dicetak.');
    return;
  }

  const total = _atletList.length;
  const porprov = _atletList.filter(a => (a.status_pembinaan || '').includes('Porprov') || (a.status_pembinaan || '').includes('PON')).length;
  const pelatcab = _atletList.filter(a => (a.status_pembinaan || '').includes('Pelatcab')).length;
  const caborSet = new Set(_atletList.map(a => a.nama_cabor).filter(Boolean));

  printExecutiveReport({
    title: 'REKAPITULASI BASIS DATA ATLET BINAAN<br>KONI & DISPORA KABUPATEN BANDUNG',
    subtitle: 'Dinas Pemuda dan Olahraga Kabupaten Bandung',
    docNumber: '426.1/DISPORA-BEDAS/ATLET/' + new Date().getFullYear(),
    kpis: [
      { label: 'Total Atlet Binaan', value: total, sub: caborSet.size + ' Cabang Olahraga' },
      { label: 'Atlet Porprov & PON', value: porprov, sub: 'Pilar Prestasi' },
      { label: 'Pelatcab Daerah', value: pelatcab, sub: 'Pembinaan Rutin' }
    ],
    headers: [
      { label: 'Nama Lengkap' },
      { label: 'NIK' },
      { label: 'L/P', align: 'center' },
      { label: 'Cabang Olahraga' },
      { label: 'Status Pembinaan' },
      { label: 'Klub / Asal' },
      { label: 'Kecamatan' }
    ],
    rows: _atletList.map(a => [
      a.nama_lengkap || '-',
      a.nik || '-',
      a.jenis_kelamin || '-',
      a.nama_cabor || '-',
      a.status_pembinaan || '-',
      a.nama_klub || '-',
      a.kecamatan || '-'
    ])
  });
}
