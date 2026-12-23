// ─────────────────────────────────────────────────────
// BOOKINGS VIEW
// ─────────────────────────────────────────────────────

let _bPage = 1, _bStatus = '', _bPayStatus = '', _bSearch = '';

// Track blob URLs so we can revoke them and avoid memory leaks
const _proofBlobUrls = [];
function _trackBlobUrl(url) {
  if (url && url.startsWith('blob:')) _proofBlobUrls.push(url);
}
function _revokeOldBlobUrls() {
  while (_proofBlobUrls.length) URL.revokeObjectURL(_proofBlobUrls.pop());
}

async function renderBookings(api, container) {
  container.innerHTML = `
  <div class="page-header">
    <div class="page-header-left">
      <div class="page-title">Manajemen Pemesanan</div>
      <div class="page-subtitle">Kelola semua pemesanan, verifikasi pembayaran, dan konfirmasi booking.</div>
    </div>
    <div class="flex gap-2" style="flex-wrap:wrap;">
      <button class="btn btn-outline btn-sm" id="btn-export-csv" onclick="exportBookingsCSV()">
        📥 Export CSV
      </button>
      <button class="btn btn-outline btn-sm" id="btn-import-csv" onclick="openImportBookingsModal()" style="border-color:var(--primary);color:var(--primary);background:rgba(124,58,237,0.04);">
        📤 Upload / Import CSV
      </button>
      <button class="btn btn-gradient btn-sm" id="btn-manual-booking" onclick="openManualBookingModal()">
        ➕ Tambah Pesanan Manual
      </button>
    </div>
  </div>

  <div class="card">
    <!-- Controls -->
    <div class="table-controls">
      <div class="table-search">
        <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>
        <input type="text" placeholder="Cari ID pemesanan..." id="bSearch" value="${_bSearch}" oninput="debounceBookingSearch(this.value)" />
      </div>
      <div class="table-filter-group">
        <select class="form-control form-select" style="width:auto;padding:8px 36px 8px 12px;font-size:13px;" onchange="filterBookings('status', this.value)">
          <option value="">Semua Status</option>
          <option value="pending"   ${_bStatus === 'pending' ? 'selected' : ''}>Menunggu</option>
          <option value="confirmed" ${_bStatus === 'confirmed' ? 'selected' : ''}>Dikonfirmasi</option>
          <option value="completed" ${_bStatus === 'completed' ? 'selected' : ''}>Selesai</option>
          <option value="cancelled" ${_bStatus === 'cancelled' ? 'selected' : ''}>Dibatalkan</option>
        </select>
        <select class="form-control form-select" style="width:auto;padding:8px 36px 8px 12px;font-size:13px;" onchange="filterBookings('payment', this.value)">
          <option value="">Semua Pembayaran</option>
          <option value="pending"  ${_bPayStatus === 'pending' ? 'selected' : ''}>Menunggu Verifikasi</option>
          <option value="verified" ${_bPayStatus === 'verified' ? 'selected' : ''}>Terverifikasi</option>
          <option value="rejected" ${_bPayStatus === 'rejected' ? 'selected' : ''}>Ditolak</option>
        </select>
      </div>
    </div>

    <!-- Table -->
    <div class="table-wrap" id="bookings-table-wrap">
      <div class="page-loader"><span class="spinner"></span></div>
    </div>

    <!-- Pagination -->
    <div id="bookings-pagination"></div>
  </div>

  <!-- Detail Modal -->
  <div class="modal-overlay" id="booking-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title" id="modal-booking-title">Detail Pemesanan</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('booking-modal')">✕</button>
      </div>
      <div class="modal-body" id="modal-booking-body"></div>
      <div class="modal-footer" id="modal-booking-footer"></div>
    </div>
  </div>

  <!-- Proof Lightbox Modal -->
  <div class="modal-overlay" id="proof-lightbox-modal" onclick="closeModal('proof-lightbox-modal')">
    <div class="modal modal-xl" onclick="event.stopPropagation()" style="background:#111;border:none;border-radius:var(--radius-lg);">
      <div class="modal-header" style="background:#111;border-color:rgba(255,255,255,0.1);">
        <div class="modal-title" style="color:#fff;">🔍 Bukti Pembayaran</div>
        <button class="btn btn-ghost btn-icon" style="color:#fff;" onclick="closeModal('proof-lightbox-modal')">✕</button>
      </div>
      <div style="padding:16px;text-align:center;max-height:80vh;overflow:auto;background:#111;">
        <img id="proof-lightbox-img" src="" alt="Bukti Pembayaran"
          style="max-width:100%;max-height:70vh;object-fit:contain;border-radius:var(--radius);">
      </div>
    </div>
  </div>

  <!-- Modal Tambah Pesanan Manual / Walk-in -->
  <div class="modal-overlay" id="manual-booking-modal">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title">➕ Tambah Pesanan Manual / Walk-In</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('manual-booking-modal')">✕</button>
      </div>
      <div class="modal-body">
        <form id="manual-booking-form" onsubmit="submitManualBooking(event)">
          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Nama Pemesan <span class="req">*</span></label>
              <input type="text" class="form-control" id="mb-customer-name" placeholder="cth: Budi Santoso" required />
            </div>
            <div class="form-group">
              <label class="form-label">Nomor WhatsApp / HP</label>
              <input type="text" class="form-control" id="mb-phone" placeholder="cth: 081234567890" />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Pilih Lapangan <span class="req">*</span></label>
              <select class="form-control form-select" id="mb-field-id" required onchange="onManualBookingFieldChange()">
                <option value="">-- Memuat daftar lapangan... --</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Tanggal Main <span class="req">*</span></label>
              <input type="date" class="form-control" id="mb-booking-date" required />
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Jam Mulai <span class="req">*</span></label>
              <select class="form-control form-select" id="mb-start-time" required onchange="calcManualBookingTotal()">
                <!-- Populated dynamically 06:00 - 23:00 -->
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Durasi (Jam) <span class="req">*</span></label>
              <select class="form-control form-select" id="mb-duration" required onchange="calcManualBookingTotal()">
                <option value="1">1 Jam</option>
                <option value="2" selected>2 Jam</option>
                <option value="3">3 Jam</option>
                <option value="4">4 Jam</option>
                <option value="5">5 Jam</option>
                <option value="6">6 Jam</option>
                <option value="8">8 Jam (Seharian)</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Total Pembayaran (Rp) <span class="req">*</span></label>
              <input type="number" class="form-control" id="mb-total-amount" placeholder="0" min="0" required />
              <div class="form-hint" id="mb-price-hint" style="color:var(--primary);font-weight:600;">Tarif: Rp 0 / jam</div>
            </div>
            <div class="form-group">
              <label class="form-label">Status Pembayaran <span class="req">*</span></label>
              <select class="form-control form-select" id="mb-payment-status">
                <option value="verified" selected>✓ Terverifikasi / Lunas</option>
                <option value="pending">⏳ Menunggu Verifikasi / DP</option>
              </select>
            </div>
          </div>

          <div class="form-row">
            <div class="form-group">
              <label class="form-label">Status Pemesanan</label>
              <select class="form-control form-select" id="mb-status">
                <option value="confirmed" selected>Dikonfirmasi (Aktif)</option>
                <option value="pending">Menunggu</option>
                <option value="completed">Selesai</option>
              </select>
            </div>
            <div class="form-group">
              <label class="form-label">Catatan / Sumber</label>
              <input type="text" class="form-control" id="mb-notes" placeholder="cth: Booking Walk-in / Bayar Tunai di Kasir" />
            </div>
          </div>
        </form>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-outline" onclick="closeModal('manual-booking-modal')">Batal</button>
        <button type="button" class="btn btn-gradient" id="btn-submit-manual-booking" onclick="document.getElementById('manual-booking-form').requestSubmit()">
          💾 Simpan Pemesanan
        </button>
      </div>
    </div>
  </div>

  <!-- Modal Import & Batch Input Pesanan -->
  <div class="modal-overlay" id="import-booking-modal">
    <div class="modal modal-xl" style="max-width:1100px;">
      <div class="modal-header">
        <div class="modal-title">📤 Upload & Input Banyak Pesanan Sekaligus</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('import-booking-modal')">✕</button>
      </div>
      <div class="modal-body" style="display:flex;flex-direction:column;gap:16px;">
        
        <!-- Tab Navigation -->
        <div class="flex gap-2" style="border-bottom:1px solid var(--border);padding-bottom:8px;">
          <button type="button" class="btn btn-sm btn-primary" id="tab-btn-grid" onclick="switchImportTab('grid')">
            📊 Tabel Spreadsheet Langsung (Mudah)
          </button>
          <button type="button" class="btn btn-sm btn-outline" id="tab-btn-upload" onclick="switchImportTab('upload')">
            📁 Upload File (.csv)
          </button>
          <button type="button" class="btn btn-sm btn-outline" id="tab-btn-guide" onclick="switchImportTab('guide')">
            📖 Panduan Format Kolom
          </button>
        </div>

        <!-- TAB 1: SPREADSHEET GRID INPUT (Interactive Table) -->
        <div id="import-tab-grid" style="display:flex;flex-direction:column;gap:12px;">
          <div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;">
            <div style="font-size:13px;color:var(--text-secondary);">
              Isi data pemesanan langsung di tabel bawah ini, atau gunakan tombol <strong>Paste dari Excel</strong>.
            </div>
            <div class="flex gap-2">
              <button type="button" class="btn btn-outline btn-sm" onclick="openPasteExcelModal()" style="border-color:var(--primary);color:var(--primary);background:rgba(124,58,237,0.05);font-weight:700;">
                📋 Paste dari Excel / Spreadsheet
              </button>
              <button type="button" class="btn btn-outline btn-sm" onclick="addGridRow()">
                ➕ Tambah Baris
              </button>
              <button type="button" class="btn btn-ghost btn-sm" onclick="clearAllGridRows()" style="color:var(--danger);font-size:12px;">
                🗑️ Bersihkan Tabel
              </button>
            </div>
          </div>

          <!-- Table Container with scrolling -->
          <div style="max-height:380px;overflow-y:auto;overflow-x:auto;border:1px solid var(--border);border-radius:var(--radius);background:#fff;">
            <table style="width:100%;min-width:920px;font-size:12.5px;border-collapse:collapse;" id="grid-input-table">
              <thead>
                <tr style="background:var(--bg-page);position:sticky;top:0;z-index:3;">
                  <th style="padding:10px 8px;width:40px;text-align:center;border-bottom:1px solid var(--border);">No</th>
                  <th style="padding:10px 8px;min-width:140px;border-bottom:1px solid var(--border);">Nama Pemesan <span style="color:var(--danger)">*</span></th>
                  <th style="padding:10px 8px;min-width:110px;border-bottom:1px solid var(--border);">No. HP / WA</th>
                  <th style="padding:10px 8px;min-width:180px;border-bottom:1px solid var(--border);">Pilih Lapangan <span style="color:var(--danger)">*</span></th>
                  <th style="padding:10px 8px;min-width:130px;border-bottom:1px solid var(--border);">Tanggal Main <span style="color:var(--danger)">*</span></th>
                  <th style="padding:10px 8px;min-width:100px;border-bottom:1px solid var(--border);">Jam Mulai</th>
                  <th style="padding:10px 8px;min-width:90px;border-bottom:1px solid var(--border);">Durasi</th>
                  <th style="padding:10px 8px;min-width:110px;border-bottom:1px solid var(--border);">Total (Rp)</th>
                  <th style="padding:10px 8px;min-width:110px;border-bottom:1px solid var(--border);">Status</th>
                  <th style="padding:10px 8px;min-width:130px;border-bottom:1px solid var(--border);">Catatan</th>
                  <th style="padding:10px 8px;width:40px;text-align:center;border-bottom:1px solid var(--border);">Aksi</th>
                </tr>
              </thead>
              <tbody id="grid-input-tbody">
                <!-- Populated dynamically with rows -->
              </tbody>
            </table>
          </div>

          <div style="display:flex;align-items:center;justify-content:space-between;background:var(--bg-page);padding:10px 16px;border-radius:var(--radius);border:1px solid var(--border);">
            <div style="font-size:13px;font-weight:700;color:var(--text-primary);">
              Total: <span id="grid-row-count" style="color:var(--primary);">0</span> Baris Pesanan Siap Disimpan
            </div>
            <button type="button" class="btn btn-gradient btn-sm" id="btn-save-grid" onclick="submitGridBookings()">
              💾 Simpan Semua Pesanan (<span id="btn-grid-count">0</span>)
            </button>
          </div>
        </div>

        <!-- TAB 2: UPLOAD FILE CSV -->
        <div id="import-tab-upload" style="display:none;flex-direction:column;gap:14px;">
          <!-- Top Info & Template Download -->
          <div style="background:rgba(124,58,237,0.06);border:1px dashed var(--primary);border-radius:var(--radius);padding:14px 18px;display:flex;align-items:center;justify-content:space-between;gap:16px;flex-wrap:wrap;">
            <div>
              <div style="font-weight:700;color:var(--primary);font-size:13.5px;display:flex;align-items:center;gap:6px;">
                <span>💡</span> Format CSV Excel
              </div>
              <div style="font-size:12px;color:var(--text-secondary);margin-top:2px;">
                Download template CSV yang bisa langsung dibuka dan diedit di Microsoft Excel atau Google Sheets.
              </div>
            </div>
            <button class="btn btn-outline btn-sm" onclick="downloadBookingCSVTemplate()" style="background:#fff;border-color:var(--primary);color:var(--primary);font-weight:700;">
              📥 Unduh Template CSV (.csv)
            </button>
          </div>

          <!-- Dropzone -->
          <div id="csv-dropzone" style="border:2px dashed var(--border);border-radius:var(--radius-lg);padding:24px 16px;text-align:center;background:var(--bg-input);cursor:pointer;transition:all 0.2s ease;" onclick="document.getElementById('csv-file-input').click()" ondragover="event.preventDefault();this.style.borderColor='var(--primary)'" ondragleave="this.style.borderColor='var(--border)'" ondrop="handleCSVDrop(event)">
            <input type="file" id="csv-file-input" accept=".csv,text/csv" style="display:none;" onchange="handleCSVFileSelect(event)" />
            <div style="font-size:36px;line-height:1;margin-bottom:8px;">📁</div>
            <div style="font-weight:700;font-size:14px;color:var(--text-primary);" id="dropzone-text">Pilih atau Drag & Drop file CSV di sini</div>
            <div style="font-size:12px;color:var(--text-muted);margin-top:4px;">Format file: .csv (koma atau titik koma)</div>
          </div>

          <!-- Preview Area -->
          <div id="csv-preview-container" style="display:none;flex-direction:column;gap:10px;">
            <div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;">
              <div style="font-weight:700;font-size:13px;color:var(--text-primary);" id="csv-preview-summary">
                📋 Preview Data Import
              </div>
              <button class="btn btn-ghost btn-sm" onclick="resetCSVUpload()" style="font-size:12px;color:var(--danger);">
                🗑️ Ganti File CSV
              </button>
            </div>

            <div style="max-height:260px;overflow-y:auto;border:1px solid var(--border);border-radius:var(--radius);background:#fff;">
              <table style="width:100%;font-size:12px;border-collapse:collapse;" id="csv-preview-table">
                <thead>
                  <tr style="background:var(--bg-page);position:sticky;top:0;z-index:2;">
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">No</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">Validasi</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">Nama Pemesan</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">No. HP</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">Lapangan Terdeteksi</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">Tanggal</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">Jam Main</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">Total (Rp)</th>
                    <th style="padding:8px 10px;border-bottom:1px solid var(--border);">Status</th>
                  </tr>
                </thead>
                <tbody id="csv-preview-tbody"></tbody>
              </table>
            </div>

            <div style="display:flex;justify-content:flex-end;">
              <button type="button" class="btn btn-gradient btn-sm" id="btn-start-import" disabled onclick="startCSVImport()">
                🚀 Import File CSV (<span id="btn-import-count">0</span> Data)
              </button>
            </div>
          </div>
        </div>

        <!-- TAB 3: PANDUAN FORMAT KOLOM (Visual Table Format) -->
        <div id="import-tab-guide" style="display:none;flex-direction:column;gap:14px;">
          <div style="font-size:13px;color:var(--text-secondary);">
            Berikut susunan format tabel yang digunakan oleh sistem Manajemen Pemesanan SIPELOR:
          </div>

          <div style="overflow-x:auto;border:1px solid var(--border);border-radius:var(--radius);background:#fff;">
            <table style="width:100%;font-size:12.5px;border-collapse:collapse;">
              <thead>
                <tr style="background:var(--bg-page);">
                  <th style="padding:9px 12px;border-bottom:1px solid var(--border);">No</th>
                  <th style="padding:9px 12px;border-bottom:1px solid var(--border);">Nama Kolom</th>
                  <th style="padding:9px 12px;border-bottom:1px solid var(--border);">Wajib?</th>
                  <th style="padding:9px 12px;border-bottom:1px solid var(--border);">Contoh Pengisian</th>
                  <th style="padding:9px 12px;border-bottom:1px solid var(--border);">Keterangan</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td style="padding:8px 12px;text-align:center;">1</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">nama_pemesan</td>
                  <td style="padding:8px 12px;"><span class="badge badge-danger" style="font-size:10.5px;">Wajib</span></td>
                  <td style="padding:8px 12px;font-weight:600;">Budi Santoso</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Nama orang atau instansi penyewa</td>
                </tr>
                <tr style="background:var(--bg-hover);">
                  <td style="padding:8px 12px;text-align:center;">2</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">no_hp</td>
                  <td style="padding:8px 12px;"><span class="badge badge-gray" style="font-size:10.5px;">Opsional</span></td>
                  <td style="padding:8px 12px;">081234567890</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Nomor WhatsApp pemesan untuk konfirmasi</td>
                </tr>
                <tr>
                  <td style="padding:8px 12px;text-align:center;">3</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">nama_lapangan</td>
                  <td style="padding:8px 12px;"><span class="badge badge-danger" style="font-size:10.5px;">Wajib</span></td>
                  <td style="padding:8px 12px;font-weight:600;">Lapangan Futsal 1</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Nama venue lapangan sesuai data di sistem</td>
                </tr>
                <tr style="background:var(--bg-hover);">
                  <td style="padding:8px 12px;text-align:center;">4</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">tanggal</td>
                  <td style="padding:8px 12px;"><span class="badge badge-danger" style="font-size:10.5px;">Wajib</span></td>
                  <td style="padding:8px 12px;">2026-08-25</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Format: <code>YYYY-MM-DD</code> (contoh: 2026-08-25)</td>
                </tr>
                <tr>
                  <td style="padding:8px 12px;text-align:center;">5</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">jam_mulai</td>
                  <td style="padding:8px 12px;"><span class="badge badge-danger" style="font-size:10.5px;">Wajib</span></td>
                  <td style="padding:8px 12px;">09:00</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Format waktu: <code>HH:MM</code> (06:00 - 23:00)</td>
                </tr>
                <tr style="background:var(--bg-hover);">
                  <td style="padding:8px 12px;text-align:center;">6</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">durasi_jam</td>
                  <td style="padding:8px 12px;"><span class="badge badge-danger" style="font-size:10.5px;">Wajib</span></td>
                  <td style="padding:8px 12px;">2</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Lama durasi main dalam jam (1, 2, 3, dst.)</td>
                </tr>
                <tr>
                  <td style="padding:8px 12px;text-align:center;">7</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">total_harga</td>
                  <td style="padding:8px 12px;"><span class="badge badge-gray" style="font-size:10.5px;">Opsional</span></td>
                  <td style="padding:8px 12px;color:var(--success);font-weight:700;">200000</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Bisa dikosongkan (sistem otomatis menghitung)</td>
                </tr>
                <tr style="background:var(--bg-hover);">
                  <td style="padding:8px 12px;text-align:center;">8</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">status_pemesanan</td>
                  <td style="padding:8px 12px;"><span class="badge badge-gray" style="font-size:10.5px;">Opsional</span></td>
                  <td style="padding:8px 12px;">confirmed</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);"><code>confirmed</code>, <code>pending</code>, atau <code>completed</code></td>
                </tr>
                <tr>
                  <td style="padding:8px 12px;text-align:center;">9</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">status_pembayaran</td>
                  <td style="padding:8px 12px;"><span class="badge badge-gray" style="font-size:10.5px;">Opsional</span></td>
                  <td style="padding:8px 12px;">verified</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);"><code>verified</code> (Lunas) atau <code>pending</code></td>
                </tr>
                <tr style="background:var(--bg-hover);">
                  <td style="padding:8px 12px;text-align:center;">10</td>
                  <td style="padding:8px 12px;font-weight:700;color:var(--primary);">catatan</td>
                  <td style="padding:8px 12px;"><span class="badge badge-gray" style="font-size:10.5px;">Opsional</span></td>
                  <td style="padding:8px 12px;">Booking Walk-in Kasir</td>
                  <td style="padding:8px 12px;color:var(--text-secondary);">Keterangan asal pemesanan</td>
                </tr>
              </tbody>
            </table>
          </div>

          <div style="display:flex;justify-content:flex-end;">
            <button class="btn btn-primary btn-sm" onclick="switchImportTab('grid')">
              👉 Mulai Input di Tabel Spreadsheet
            </button>
          </div>
        </div>

      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-outline" onclick="closeModal('import-booking-modal')">Tutup</button>
      </div>
    </div>
  </div>

  <!-- Modal Mini: Paste Data dari Excel -->
  <div class="modal-overlay" id="paste-excel-modal" style="z-index:1100;">
    <div class="modal modal-lg">
      <div class="modal-header">
        <div class="modal-title">📋 Paste Data Tabel dari Excel / Spreadsheet</div>
        <button class="btn btn-ghost btn-icon" onclick="closeModal('paste-excel-modal')">✕</button>
      </div>
      <div class="modal-body" style="display:flex;flex-direction:column;gap:12px;">
        <div style="font-size:13px;color:var(--text-secondary);">
          1. Di Excel atau Google Sheets, blok baris/kolom pesanan Anda lalu tekan <strong>Ctrl + C</strong>.<br>
          2. Klik kotak teks di bawah ini dan tekan <strong>Ctrl + V</strong> (Paste), lalu klik <strong>Terapkan ke Tabel</strong>.
        </div>
        <textarea id="paste-excel-textarea" class="form-control" rows="8" placeholder="Contoh yang di-paste dari Excel:&#10;Budi Santoso&#9;081234567890&#9;Lapangan Futsal 1&#9;2026-08-25&#9;09:00&#9;2&#9;200000&#10;Ahmad Fauzi&#9;085612345678&#9;Lapangan Badminton A&#9;2026-08-26&#9;14:00&#9;3&#9;150000" style="font-family:monospace;font-size:12px;white-space:pre;"></textarea>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-outline" onclick="closeModal('paste-excel-modal')">Batal</button>
        <button type="button" class="btn btn-primary" onclick="applyPastedExcelData()">
          ✓ Terapkan ke Tabel
        </button>
      </div>
    </div>
  </div>`;

  loadBookingsTable(api);
  window._bookingAPI = api;
}

async function loadBookingsTable(api, page = _bPage) {
  _bPage = page;
  const wrap = document.getElementById('bookings-table-wrap');
  if (!wrap) return;
  wrap.innerHTML = `<div class="page-loader"><span class="spinner"></span></div>`;

  const { data, count } = await api.getBookings({
    page: _bPage, limit: 10,
    status: _bStatus, paymentStatus: _bPayStatus, search: _bSearch,
  });

  if (!data.length) {
    wrap.innerHTML = `<div class="empty-state"><div class="empty-state-icon">📋</div><h3>Tidak ada pemesanan</h3><p>Coba ubah filter pencarian.</p></div>`;
    document.getElementById('bookings-pagination').innerHTML = '';
    return;
  }

  wrap.innerHTML = `
  <table>
    <thead>
      <tr>
        <th>ID Pemesanan</th>
        <th>Pengguna</th>
        <th>Lapangan</th>
        <th>Tanggal</th>
        <th>Jam</th>
        <th>Total</th>
        <th>Status</th>
        <th>Pembayaran</th>
        <th>Bukti Bayar</th>
        <th>Aksi</th>
      </tr>
    </thead>
    <tbody>
      ${data.map(b => `
      <tr>
        <td data-label="ID Pemesanan"><span class="cell-id">${b.booking_id}</span></td>
        <td data-label="Pengguna">
          <div class="flex items-center gap-2">
            <div class="avatar-sm">${(b.user_name || 'U')[0]}</div>
            <div>
              <div class="font-medium" style="font-size:13px;">${b.user_name || '—'}</div>
            </div>
          </div>
        </td>
        <td data-label="Lapangan">
          <div style="font-size:13px;font-weight:600;">${b.fields?.venue_name || '—'}</div>
          <div class="text-sm text-muted">${b.fields?.venue_type || ''} · ${b.fields?.area || ''}</div>
        </td>
        <td data-label="Tanggal" style="white-space:nowrap;">${fmtDate(b.booking_date)}</td>
        <td data-label="Jam" style="font-size:12px;">${fmtBookingTableTime(b)}</td>
        <td data-label="Total" style="font-weight:700;color:var(--success);white-space:nowrap;">${fmtRp(b.total_amount)}</td>
        <td data-label="Status">
          ${bookingStatusBadge(b.status, b.checked_in)}
          ${b.booking_type && b.booking_type !== 'regular'
      ? `<span class="badge" style="margin-left:4px;background:${b.booking_type === 'pimpinan' ? '#7C3AED' : '#F59E0B'};color:#fff;font-size:10px;">
                ${b.booking_type === 'pimpinan' ? '👑 Pimpinan' : '🏛️ OPD'}
               </span>`
      : ''}
        </td>
        <td data-label="Pembayaran">${paymentStatusBadge(b.payment_status)}</td>
        <td data-label="Bukti Bayar">${proofTableCell(b)}</td>
        <td data-label="Aksi">
          <div class="flex gap-2">
            <button class="btn btn-outline btn-sm btn-icon" title="Detail" onclick="openBookingDetail('${b.id}')">🔍</button>
            ${b.status === 'pending' ? `<button class="btn btn-success btn-sm btn-icon" title="Konfirmasi" onclick="quickApprove('${b.id}')">✓</button>` : ''}
            ${b.status === 'confirmed' ? `<button class="btn btn-info btn-sm btn-icon" title="Tandai Selesai" onclick="quickComplete('${b.id}')"><svg width="14" height="14" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg></button>` : ''}
            ${b.payment_status === 'pending' ? `<button class="btn btn-primary btn-sm btn-icon" title="Verifikasi Bayar" onclick="quickVerifyPayment('${b.id}')">💳</button>` : ''}
            ${!['completed', 'cancelled'].includes(b.status) ? `<button class="btn btn-danger btn-sm btn-icon" title="Batalkan" onclick="quickCancel('${b.id}')">✕</button>` : ''}
          </div>
        </td>
      </tr>`).join('')}
    </tbody>
  </table>`;

  // Pagination
  const totalPages = Math.ceil(count / 10);
  document.getElementById('bookings-pagination').innerHTML = renderPagination(
    _bPage, totalPages, count, 'loadBookingsPage'
  );
  window.loadBookingsPage = (p) => loadBookingsTable(window._bookingAPI, p);
}

// ── Proof Cell Helper ──────────────────────────────────
function proofTableCell(b) {
  if (!b.proof) {
    return `<span class="text-muted" style="font-size:13px;">—</span>`;
  }
  const statusMap = {
    pending: ['badge-warning', '⏳ Menunggu'],
    approved: ['badge-success', '✓ Disetujui'],
    verified: ['badge-success', '✓ Terverifikasi'],
    rejected: ['badge-danger', '✕ Ditolak'],
  };
  const [cls, label] = statusMap[b.proof.status] || ['badge-gray', b.proof.status || 'Ada'];
  return `
    <button class="proof-table-btn" title="Lihat bukti pembayaran"
      onclick="openBookingDetail('${b.id}')">
      <span class="badge ${cls}" style="cursor:pointer;">
        📄 ${label}
      </span>
    </button>`;
}

// ── Actions ───────────────────────────────────────────
window.filterBookings = function (type, val) {
  if (type === 'status') _bStatus = val;
  if (type === 'payment') _bPayStatus = val;
  _bPage = 1;
  loadBookingsTable(window._bookingAPI);
};

let _bSearchTimer;
window.debounceBookingSearch = function (val) {
  clearTimeout(_bSearchTimer);
  _bSearchTimer = setTimeout(() => {
    _bSearch = val; _bPage = 1;
    loadBookingsTable(window._bookingAPI);
  }, 400);
};

window.openBookingDetail = async function (id) {
  const modal = document.getElementById('booking-modal');
  const body = document.getElementById('modal-booking-body');
  const footer = document.getElementById('modal-booking-footer');
  body.innerHTML = `<div class="page-loader"><span class="spinner"></span></div>`;
  openModal('booking-modal');

  const b = await window._bookingAPI.getBookingById(id);
  if (!b) { body.innerHTML = `<p class="text-muted">Data tidak ditemukan.</p>`; return; }

  document.getElementById('modal-booking-title').textContent = `Pemesanan ${b.booking_id}`;

  body.innerHTML = `
  <div style="display:grid;gap:20px;">

    <!-- Booking info grid -->
    <div class="info-grid">
      <div class="info-item"><div class="info-label">ID Pemesanan</div><div class="info-value"><span class="cell-id">${b.booking_id}</span></div></div>
      <div class="info-item"><div class="info-label">Pengguna</div><div class="info-value">${b.user_name || b.user_id}</div></div>
      <div class="info-item"><div class="info-label">Lapangan</div><div class="info-value">${b.fields?.venue_name || '—'}</div></div>
      <div class="info-item"><div class="info-label">Jenis & Area</div><div class="info-value">${b.fields?.venue_type || ''} · ${b.fields?.area || ''}</div></div>
      <div class="info-item"><div class="info-label">Tanggal Booking</div><div class="info-value">${fmtDate(b.booking_date)}</div></div>
      <div class="info-item">
        <div class="info-label">🕐 Jadwal Main</div>
        <div class="info-value" style="font-size:15px;font-weight:700;color:var(--primary);">
          ${fmtBookingSchedule(b)}
        </div>
      </div>
      <div class="info-item">
        <div class="info-label">⏰ Mulai</div>
        <div class="info-value">${fmtBookingStart(b)}</div>
      </div>
      <div class="info-item">
        <div class="info-label">⏱️ Selesai</div>
        <div class="info-value">${fmtBookingEnd(b)}</div>
      </div>
      <div class="info-item">
        <div class="info-label">⌛ Durasi</div>
        <div class="info-value">${fmtDuration(b)}</div>
      </div>
      <div class="info-item"><div class="info-label">Total Pembayaran</div><div class="info-value" style="color:var(--success);font-size:18px;font-weight:800;">${fmtRp(b.total_amount)}</div></div>
      <div class="info-item"><div class="info-label">Dibuat Pada</div><div class="info-value">${fmtDateTime(b.created_at)}</div></div>
    </div>

    <!-- Status row -->
    <div class="flex gap-3">
      <div style="flex:1;"><div class="info-label">Status Pemesanan</div><div class="mt-1">${bookingStatusBadge(b.status)}</div></div>
      <div style="flex:1;"><div class="info-label">Status Pembayaran</div><div class="mt-1">${paymentStatusBadge(b.payment_status)}</div></div>
    </div>

    ${b.notes ? `<div><div class="info-label">Catatan</div><div class="info-value mt-1" style="font-size:13.5px;">${b.notes}</div></div>` : ''}

    <!-- ══ Bukti Pembayaran Section ══ -->
    <div>
      <div class="info-label" style="margin-bottom:10px;">📎 Bukti Pembayaran</div>
      <div id="proof-section-${id}">
        <div class="proof-loading"><span class="spinner spinner-sm"></span> Memuat bukti pembayaran...</div>
      </div>
    </div>

  </div>`;

  // Load proof async after modal is shown
  loadProofSection(id, `proof-section-${id}`);

  const btns = [];
  if (b.status === 'pending') {
    btns.push(`<button class="btn btn-success" onclick="approveBooking('${b.id}')">✓ Konfirmasi Pemesanan</button>`);
  }
  if (b.status === 'confirmed') {
    btns.push(`<button class="btn btn-info" onclick="completeBooking('${b.id}')"><svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24" style="vertical-align:-2px;margin-right:6px;"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>Tandai Selesai</button>`);
  }
  if (b.payment_status === 'pending') {
    btns.push(`<button class="btn btn-primary" onclick="verifyPayment('${b.id}')">💳 Verifikasi Pembayaran</button>`);
    btns.push(`<button class="btn btn-danger btn-outline" onclick="rejectPayment('${b.id}')">✕ Tolak Pembayaran</button>`);
  }
  if (!['completed', 'cancelled'].includes(b.status)) {
    btns.push(`<button class="btn btn-danger" onclick="cancelBooking('${b.id}')">Batalkan Pemesanan</button>`);
  }
  btns.push(`<button class="btn btn-outline" onclick="closeModal('booking-modal')">Tutup</button>`);
  footer.innerHTML = btns.join('');
};

// ── Proof Section Loader ──────────────────────────────
async function loadProofSection(bookingId, containerId) {
  const container = document.getElementById(containerId);
  if (!container) return;

  // Revoke any previous blob URLs to free memory
  _revokeOldBlobUrls();

  try {
    // Use the decrypting variant — Flutter encrypts files before upload (AES-CTR).
    // Falls back to raw URL gracefully if decryption is not needed.
    const result = await window._bookingAPI.getDecryptedPaymentProofBlobUrl(bookingId);

    if (!result) {
      container.innerHTML = `
        <div class="proof-empty-state">
          <span style="font-size:28px;">🧾</span>
          <div style="margin-top:8px;font-size:13px;color:var(--text-muted);">Belum ada bukti pembayaran yang diunggah.</div>
        </div>`;
      return;
    }

    const { url, proof, mimeType } = result;

    // Track blob URLs for later cleanup
    _trackBlobUrl(url);

    const proofStatusMap = {
      pending: ['badge-warning', '⏳ Menunggu Review'],
      approved: ['badge-success', '✓ Disetujui'],
      verified: ['badge-success', '✓ Terverifikasi'],
      rejected: ['badge-danger', '✕ Ditolak'],
    };
    const [statusCls, statusLabel] = proofStatusMap[proof.status] || ['badge-gray', proof.status || '—'];
    const uploadedAt = fmtDateTime(proof.created_at);

    // Determine file type — use mimeType from decryption when available (blob URLs
    // don't carry file extensions); fall back to extension-based check for raw URLs.
    const isImage = mimeType
      ? mimeType.startsWith('image/')
      : /\.(jpg|jpeg|png|webp|gif)$/i.test((url || proof.file_path || '').split('?')[0]);
    const isPdf = mimeType
      ? mimeType === 'application/pdf'
      : /\.pdf$/i.test((url || proof.file_path || '').split('?')[0]);

    // Safe filename for download
    const rawName = (proof.file_path || '').split('/').pop().split('?')[0];
    const dlName = rawName || `bukti_${proof.booking_id || 'pembayaran'}.jpg`;

    // Store url on the container so downloadProof can use the already-decrypted blob
    container.dataset.proofUrl = url;
    container.dataset.proofName = dlName;
    container.dataset.isImage = isImage ? '1' : '0';

    container.innerHTML = `
      <div class="proof-card">

        <!-- Preview area -->
        ${isImage ? `
          <div class="proof-img-wrap" onclick="openProofLightbox('${url.replace(/'/g, "\\'")}')">
            <img src="${url}" alt="Bukti Pembayaran" class="proof-img"
              onerror="this.parentElement.innerHTML='<div class=\\'proof-img-error\\'>⚠️ Gagal memuat gambar — format file tidak didukung browser</div>'">
            <div class="proof-img-overlay">🔍 Klik untuk perbesar</div>
          </div>
        ` : isPdf ? `
          <div class="proof-pdf-preview">
            <span style="font-size:40px;">📄</span>
            <div style="margin-top:6px;font-size:12px;color:var(--text-muted);">Dokumen PDF</div>
          </div>
        ` : `
          <div class="proof-pdf-preview">
            <span style="font-size:40px;">📎</span>
            <div style="margin-top:6px;font-size:12px;color:var(--text-muted);">File Lampiran</div>
          </div>
        `}

        <!-- Meta -->
        <div class="proof-meta">
          <div class="flex items-center gap-2" style="flex-wrap:wrap;">
            <span class="badge ${statusCls}">${statusLabel}</span>
            <span class="text-muted" style="font-size:12px;">Diunggah: ${uploadedAt}</span>
          </div>
        </div>

        <!-- Action buttons -->
        <div class="proof-actions">
          ${isImage ? `
            <button class="btn btn-outline btn-sm" onclick="openProofLightbox('${url.replace(/'/g, "\\'")}')">
              🔍 Lihat
            </button>
          ` : `
            <a href="${url}" target="_blank" rel="noopener noreferrer" class="btn btn-outline btn-sm">
              🔍 Buka
            </a>
          `}
          <button class="btn btn-primary btn-sm" onclick="downloadProof('${bookingId}', '${dlName}')">
            📥 Download
          </button>
          ${proof.status === 'pending' ? `
            <button class="btn btn-success btn-sm" id="proof-verify-btn-${proof.id}"
              onclick="verifyProofStatus('${proof.id}', '${bookingId}', '${containerId}')">
              ✓ Verifikasi Bukti Bayar
            </button>
            <button class="btn btn-danger btn-outline btn-sm"
              onclick="rejectProofStatus('${proof.id}', '${bookingId}', '${containerId}')">
              ✕ Tolak Bukti
            </button>
          ` : ''}
        </div>
      </div>`;
  } catch (e) {
    console.error('[SIPELOR] loadProofSection error:', e);

    // Deteksi error RLS (kode 42501 atau pesan mengandung 'policy'/'permission')
    const isRLS = e?.code === '42501'
      || /policy|permission|rls|row.level/i.test(e?.message || '');

    container.innerHTML = `
      <div class="proof-empty-state" style="border:1.5px solid ${isRLS ? '#FCA5A5' : 'var(--border)'};border-radius:var(--radius);padding:16px;background:${isRLS ? '#FEF2F2' : 'transparent'};">
        <span style="font-size:28px;">${isRLS ? '🔒' : '⚠️'}</span>
        <div style="margin-top:8px;font-size:13px;color:${isRLS ? '#991B1B' : 'var(--text-muted)'};">
          ${isRLS
        ? `<strong>Akses ditolak oleh RLS Supabase.</strong><br>
               <span style="font-weight:400;">Jalankan SQL berikut di <b>Supabase Dashboard → SQL Editor</b>:</span><br>
               <code style="display:inline-block;margin-top:6px;background:#fee2e2;padding:3px 8px;border-radius:4px;font-size:12px;">
                 fix_payment_proofs_select_rls.sql
               </code>`
        : 'Gagal memuat bukti pembayaran. Coba buka ulang detail pemesanan.'
      }
        </div>
      </div>`;
  }
}

// ── Proof Actions ─────────────────────────────────────
window.openProofLightbox = function (url) {
  const img = document.getElementById('proof-lightbox-img');
  if (img) img.src = url;
  openModal('proof-lightbox-modal');
};

window.downloadProof = async function (bookingId, fileName) {
  showToast('Memproses download...', 'info');
  try {
    const cleanName = (fileName && fileName !== 'undefined' && fileName.length > 4)
      ? fileName
      : `bukti_pembayaran_${bookingId}.jpg`;

    // Re-use the already-decrypted blob URL from the proof section if available,
    // so we don't have to re-download and re-decrypt the file.
    const proofContainer = document.querySelector(`[id^="proof-section-"]`);
    const cachedUrl = proofContainer?.dataset?.proofUrl;

    let downloadUrl = cachedUrl;
    if (!downloadUrl) {
      // Not cached — fetch and decrypt fresh
      const result = await window._bookingAPI.getDecryptedPaymentProofBlobUrl(bookingId);
      if (!result?.url) {
        showToast('Bukti pembayaran tidak ditemukan.', 'error');
        return;
      }
      downloadUrl = result.url;
      _trackBlobUrl(downloadUrl);
    }

    const a = document.createElement('a');
    a.href = downloadUrl;
    a.download = cleanName;
    a.target = '_blank';
    a.rel = 'noopener noreferrer';
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    showToast('Download dimulai! ✅', 'success');
  } catch (e) {
    showToast('Gagal download: ' + e.message, 'error');
  }
};

// ── Booking Action Handlers ───────────────────────────
// Revoke blob URLs when the booking detail modal closes
const _origCloseModal = window.closeModal;
window.closeModal = function (id) {
  if (id === 'booking-modal') _revokeOldBlobUrls();
  if (_origCloseModal) _origCloseModal(id);
};

window.approveBooking = async function (id) {
  try {
    await window._bookingAPI.updateBookingStatus(id, 'confirmed');
    showToast('Pemesanan berhasil dikonfirmasi! ✅', 'success');
    closeModal('booking-modal');
    loadBookingsTable(window._bookingAPI);
  } catch (e) { showToast('Gagal: ' + e.message, 'error'); }
};
window.quickApprove = (id) => window.approveBooking(id);

window.verifyPayment = async function (id) {
  try {
    await window._bookingAPI.updatePaymentStatus(id, 'verified');
    showToast('Pembayaran terverifikasi! ✅', 'success');
    closeModal('booking-modal');
    loadBookingsTable(window._bookingAPI);
  } catch (e) { showToast('Gagal: ' + e.message, 'error'); }
};
window.quickVerifyPayment = (id) => window.verifyPayment(id);

window.rejectPayment = async function (id) {
  if (!confirm('Tolak pembayaran ini?')) return;
  try {
    await window._bookingAPI.updatePaymentStatus(id, 'rejected');
    showToast('Pembayaran ditolak.', 'warning');
    closeModal('booking-modal');
    loadBookingsTable(window._bookingAPI);
  } catch (e) { showToast('Gagal: ' + e.message, 'error'); }
};

window.cancelBooking = async function (id) {
  if (!confirm('Batalkan pemesanan ini?')) return;
  try {
    await window._bookingAPI.updateBookingStatus(id, 'cancelled');
    showToast('Pemesanan dibatalkan.', 'warning');
    closeModal('booking-modal');
    loadBookingsTable(window._bookingAPI);
  } catch (e) { showToast('Gagal: ' + e.message, 'error'); }
};
window.quickCancel = (id) => window.cancelBooking(id);

window.completeBooking = async function (id) {
  if (!confirm('Tandai pemesanan ini sebagai Selesai?')) return;
  try {
    await window._bookingAPI.updateBookingStatus(id, 'completed');
    showToast('Pemesanan ditandai selesai! ✅', 'success');
    closeModal('booking-modal');
    loadBookingsTable(window._bookingAPI);
  } catch (e) { showToast('Gagal: ' + e.message, 'error'); }
};
window.quickComplete = (id) => window.completeBooking(id);

// ── Proof Status Handlers ────────────────────────────
window.verifyProofStatus = async function (proofId, bookingId, containerId) {
  const btn = document.getElementById(`proof-verify-btn-${proofId}`);
  if (btn) { btn.disabled = true; btn.textContent = 'Memverifikasi...'; }
  try {
    // Update the proof record status → verified (only the proof, not the whole booking)
    await window._bookingAPI.updateProofStatus(proofId, 'verified');
    showToast('Bukti pembayaran berhasil diverifikasi! ✅', 'success');
    // Refresh proof section in-place without closing modal
    loadProofSection(bookingId, containerId);
    // Refresh footer buttons to reflect new payment_status
    openBookingDetail(bookingId);
    // Refresh the table in background
    loadBookingsTable(window._bookingAPI);
  } catch (e) {
    if (btn) { btn.disabled = false; btn.textContent = '✓ Verifikasi Bukti Bayar'; }
    showToast('Gagal verifikasi: ' + e.message, 'error');
  }
};

window.rejectProofStatus = async function (proofId, bookingId, containerId) {
  if (!confirm('Tolak bukti pembayaran ini?')) return;
  try {
    await window._bookingAPI.updateProofStatus(proofId, 'rejected');
    await window._bookingAPI.updatePaymentStatus(bookingId, 'rejected');
    showToast('Bukti pembayaran ditolak.', 'warning');
    loadProofSection(bookingId, containerId);
    openBookingDetail(bookingId);
    loadBookingsTable(window._bookingAPI);
  } catch (e) { showToast('Gagal: ' + e.message, 'error'); }
};

// ── Multi-day Duration Helpers ────────────────────────
/**
 * Compute start DateTime from booking_date + start_time
 */
function _bookingStartDate(b) {
  const rawDate = b.booking_date || '';
  const base = rawDate.includes('T') ? rawDate : rawDate + 'T00:00:00';
  const d = new Date(base);
  if (b.start_time && !b.start_time.includes('T')) {
    const [h, m] = b.start_time.split(':').map(Number);
    d.setHours(h || 0, m || 0, 0, 0);
  }
  return d;
}

/**
 * Compute end DateTime = start + duration_hours
 * Falls back to end_time on the same day if no duration
 */
function _bookingEndDate(b) {
  const durH = Number(b.duration_hours) || 0;
  if (durH > 0) {
    const start = _bookingStartDate(b);
    return new Date(start.getTime() + durH * 3600000);
  }
  // No duration — derive from end_time on same day
  const rawDate = b.booking_date || '';
  const base = rawDate.includes('T') ? rawDate : rawDate + 'T00:00:00';
  const d = new Date(base);
  if (b.end_time && !b.end_time.includes('T')) {
    const [h, m] = b.end_time.split(':').map(Number);
    d.setHours(h || 0, m || 0, 0, 0);
  }
  return d;
}

/** Format the full booking schedule, expanding to date range when >1 day */
function fmtBookingSchedule(b) {
  const durH = Number(b.duration_hours) || 0;
  const startDt = _bookingStartDate(b);
  const endDt = _bookingEndDate(b);

  const startDay = startDt.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' });
  const endDay = endDt.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' });
  const startT = startDt.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
  const endT = endDt.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });

  if (durH >= 24) {
    // Show full date+time range
    return `${startDay}, ${startT} <span style="color:var(--text-muted)">s/d</span> ${endDay}, ${endT}`;
  }
  return `${startDay}, ${startT} – ${endT}`;
}

/** Start date+time label */
function fmtBookingStart(b) {
  const durH = Number(b.duration_hours) || 0;
  if (durH >= 24) {
    const dt = _bookingStartDate(b);
    return dt.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' }) + ', ' +
      dt.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
  }
  return `${fmtDate(b.booking_date)}, ${fmtTime(b.start_time)}`;
}

/** End date+time label — computes end date for multi-day bookings */
function fmtBookingEnd(b) {
  const durH = Number(b.duration_hours) || 0;
  if (durH >= 24) {
    const dt = _bookingEndDate(b);
    return dt.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' }) + ', ' +
      dt.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
  }
  return fmtTime(b.end_time);
}

/** Duration — shows days + hours when >= 24h */
function fmtDuration(b) {
  const h = Number(b.duration_hours) || 0;
  if (h <= 0) return '—';
  if (h < 24) return `${h} jam`;
  const days = Math.floor(h / 24);
  const rem = h % 24;
  return rem > 0 ? `${days} hari ${rem} jam` : `${days} hari`;
}

/** Table cell — compact time range; adds date if multi-day */
function fmtBookingTableTime(b) {
  const durH = Number(b.duration_hours) || 0;
  if (durH >= 24) {
    const s = _bookingStartDate(b);
    const e = _bookingEndDate(b);
    const sd = s.toLocaleDateString('id-ID', { day: 'numeric', month: 'short' });
    const ed = e.toLocaleDateString('id-ID', { day: 'numeric', month: 'short' });
    const st = s.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
    const et = e.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
    return `<div style="white-space:nowrap;">${sd} ${st}</div><div style="white-space:nowrap;color:var(--text-muted)">s/d ${ed} ${et}</div>`;
  }
  return `${fmtTime(b.start_time)} – ${fmtTime(b.end_time)}`;
}

// ══════════════════════════════════════════════════════
// FITUR: TAMBAH PESANAN MANUAL & UPLOAD/IMPORT CSV
// ══════════════════════════════════════════════════════

let _cachedFieldsList = [];
let _csvParsedRows = [];

/**
 * Generate jam 06:00 s/d 23:00 untuk dropdown jam
 */
function _populateTimeOptions(selectId, selectedVal = '08:00') {
  const select = document.getElementById(selectId);
  if (!select) return;
  const options = [];
  for (let h = 6; h <= 23; h++) {
    const timeStr = `${String(h).padStart(2, '0')}:00`;
    options.push(`<option value="${timeStr}" ${timeStr === selectedVal ? 'selected' : ''}>${timeStr} WIB</option>`);
  }
  select.innerHTML = options.join('');
}

/**
 * Buka Modal Tambah Pesanan Manual
 */
window.openManualBookingModal = async function () {
  const modal = document.getElementById('manual-booking-modal');
  if (!modal) return;

  // Set default values
  const today = new Date().toISOString().split('T')[0];
  const dateInput = document.getElementById('mb-booking-date');
  if (dateInput) dateInput.value = today;

  _populateTimeOptions('mb-start-time', '08:00');

  // Load fields for dropdown
  const fieldSelect = document.getElementById('mb-field-id');
  if (fieldSelect) {
    fieldSelect.innerHTML = `<option value="">-- Memuat daftar lapangan... --</option>`;
    try {
      if (!_cachedFieldsList.length && window._bookingAPI) {
        _cachedFieldsList = await window._bookingAPI.getAllFields();
      }
      if (_cachedFieldsList.length) {
        fieldSelect.innerHTML = `
          <option value="">-- Pilih Lapangan --</option>
          ${_cachedFieldsList.map(f => `
            <option value="${f.id}" data-price="${f.price_per_hour || 0}" data-venue="${f.venue_name || ''}">
              ${f.venue_name || 'Lapangan'} ${f.venue_type ? `(${f.venue_type})` : ''} — ${fmtRp(f.price_per_hour || 0)}/jam
            </option>
          `).join('')}
        `;
      } else {
        fieldSelect.innerHTML = `<option value="">Tidak ada lapangan tersedia</option>`;
      }
    } catch (e) {
      console.warn('[SIPELOR] Gagal memuat lapangan:', e);
      fieldSelect.innerHTML = `<option value="">Gagal memuat lapangan</option>`;
    }
  }

  calcManualBookingTotal();
  openModal('manual-booking-modal');
};

/**
 * Handle perubahan pilihan lapangan di modal manual
 */
window.onManualBookingFieldChange = function () {
  calcManualBookingTotal();
};

/**
 * Kalkulasi otomatis total harga pesanan manual
 */
window.calcManualBookingTotal = function () {
  const fieldSelect = document.getElementById('mb-field-id');
  const durSelect = document.getElementById('mb-duration');
  const totalInput = document.getElementById('mb-total-amount');
  const hint = document.getElementById('mb-price-hint');

  if (!fieldSelect || !durSelect || !totalInput) return;

  const selectedOpt = fieldSelect.options[fieldSelect.selectedIndex];
  const pricePerHour = parseFloat(selectedOpt?.getAttribute('data-price') || 0);
  const durHours = parseInt(durSelect.value || 1, 10);
  const total = pricePerHour * durHours;

  totalInput.value = total > 0 ? total : 0;
  if (hint) {
    hint.textContent = `Tarif lapangan: ${fmtRp(pricePerHour)} / jam (${durHours} jam = ${fmtRp(total)})`;
  }
};

/**
 * Submit form tambah pesanan manual
 */
window.submitManualBooking = async function (event) {
  event.preventDefault();
  const btn = document.getElementById('btn-submit-manual-booking');
  const custName = document.getElementById('mb-customer-name')?.value?.trim();
  const phone = document.getElementById('mb-phone')?.value?.trim();
  const fieldId = document.getElementById('mb-field-id')?.value;
  const bookingDate = document.getElementById('mb-booking-date')?.value;
  const startTime = document.getElementById('mb-start-time')?.value;
  const duration = parseInt(document.getElementById('mb-duration')?.value || 1, 10);
  const totalAmount = parseInt(document.getElementById('mb-total-amount')?.value || 0, 10);
  const payStatus = document.getElementById('mb-payment-status')?.value || 'verified';
  const status = document.getElementById('mb-status')?.value || 'confirmed';
  const notes = document.getElementById('mb-notes')?.value?.trim();

  if (!custName || !fieldId || !bookingDate || !startTime) {
    showToast('Harap lengkapi semua kolom bertanda *', 'warning');
    return;
  }

  if (btn) {
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner spinner-sm"></span> Menyimpan...';
  }

  try {
    const payload = {
      customer_name: custName,
      phone: phone,
      field_id: fieldId,
      venue_id: fieldId,
      booking_date: bookingDate,
      start_time: startTime,
      duration_hours: duration,
      total_amount: totalAmount,
      status: status,
      payment_status: payStatus,
      booking_type: 'offline',
      notes: notes || 'Pemesanan Manual / Kasir',
    };

    await window._bookingAPI.createManualBooking(payload);
    showToast('Pesanan manual berhasil disimpan! ✅', 'success');
    closeModal('manual-booking-modal');

    // Reset form
    document.getElementById('manual-booking-form')?.reset();

    // Reload table
    loadBookingsTable(window._bookingAPI);
  } catch (err) {
    console.error('[SIPELOR] submitManualBooking error:', err);
    showToast('Gagal menyimpan pesanan: ' + (err.message || err), 'error');
  } finally {
    if (btn) {
      btn.disabled = false;
      btn.innerHTML = '💾 Simpan Pemesanan';
    }
  }
};

// ── Spreadsheet Grid & Batch Import Handlers ─────────

let _gridRows = [];

/**
 * Ganti Tab pada Modal Import / Input Banyak Pesanan
 */
window.switchImportTab = function (tabName) {
  const tabs = ['grid', 'upload', 'guide'];
  tabs.forEach(t => {
    const el = document.getElementById(`import-tab-${t}`);
    const btn = document.getElementById(`tab-btn-${t}`);
    if (el) el.style.display = (t === tabName) ? 'flex' : 'none';
    if (btn) {
      if (t === tabName) {
        btn.className = 'btn btn-sm btn-primary';
      } else {
        btn.className = 'btn btn-sm btn-outline';
      }
    }
  });
};

/**
 * Buka Modal Upload / Grid Pesanan
 */
window.openImportBookingsModal = async function () {
  resetCSVUpload();
  openModal('import-booking-modal');
  switchImportTab('grid');

  // Preload fields if not cached
  if (!_cachedFieldsList.length && window._bookingAPI) {
    try {
      _cachedFieldsList = await window._bookingAPI.getAllFields();
    } catch (_) { }
  }

  // Init grid with 3 blank rows if empty
  if (!_gridRows.length) {
    const today = new Date().toISOString().split('T')[0];
    const defaultField = _cachedFieldsList[0]?.id || '';
    const defaultPrice = (_cachedFieldsList[0]?.price_per_hour || 100000) * 2;

    _gridRows = [
      { customer_name: '', phone: '', field_id: defaultField, booking_date: today, start_time: '08:00', duration_hours: 2, total_amount: defaultPrice, status: 'confirmed', notes: 'Booking Walk-in' },
      { customer_name: '', phone: '', field_id: defaultField, booking_date: today, start_time: '10:00', duration_hours: 2, total_amount: defaultPrice, status: 'confirmed', notes: 'Booking Kasir' },
      { customer_name: '', phone: '', field_id: defaultField, booking_date: today, start_time: '14:00', duration_hours: 1, total_amount: defaultPrice / 2, status: 'confirmed', notes: '' },
    ];
  }

  renderGridRows();
};

/**
 * Render baris-baris tabel input spreadsheet
 */
function renderGridRows() {
  const tbody = document.getElementById('grid-input-tbody');
  const rowCountEl = document.getElementById('grid-row-count');
  const btnGridCount = document.getElementById('btn-grid-count');
  if (!tbody) return;

  const today = new Date().toISOString().split('T')[0];

  tbody.innerHTML = _gridRows.map((r, idx) => {
    // Generate Field options
    const fieldOptions = _cachedFieldsList.map(f => `
      <option value="${f.id}" data-price="${f.price_per_hour || 0}" ${f.id === r.field_id ? 'selected' : ''}>
        ${f.venue_name || 'Lapangan'} (${fmtRp(f.price_per_hour || 0)}/j)
      </option>
    `).join('');

    // Generate Time options
    let timeOptions = '';
    for (let h = 6; h <= 23; h++) {
      const ts = `${String(h).padStart(2, '0')}:00`;
      timeOptions += `<option value="${ts}" ${ts === r.start_time ? 'selected' : ''}>${ts}</option>`;
    }

    return `
      <tr id="grid-row-${idx}" style="border-bottom:1px solid var(--border);transition:background 0.2s;">
        <td style="padding:6px 8px;text-align:center;font-weight:700;color:var(--text-muted);">${idx + 1}</td>
        
        <!-- Nama Pemesan -->
        <td style="padding:6px 8px;">
          <input type="text" class="form-control" style="padding:6px 10px;font-size:12.5px;font-weight:600;" 
            placeholder="cth: Budi Santoso" value="${r.customer_name || ''}" 
            onchange="_updateGridRowData(${idx}, 'customer_name', this.value)" />
        </td>

        <!-- No HP -->
        <td style="padding:6px 8px;">
          <input type="text" class="form-control" style="padding:6px 10px;font-size:12px;" 
            placeholder="08xxx" value="${r.phone || ''}" 
            onchange="_updateGridRowData(${idx}, 'phone', this.value)" />
        </td>

        <!-- Lapangan -->
        <td style="padding:6px 8px;">
          <select class="form-control form-select" style="padding:6px 24px 6px 10px;font-size:12px;font-weight:600;" 
            onchange="_onGridFieldChange(${idx}, this)">
            <option value="">-- Pilih Lapangan --</option>
            ${fieldOptions}
          </select>
        </td>

        <!-- Tanggal -->
        <td style="padding:6px 8px;">
          <input type="date" class="form-control" style="padding:6px 8px;font-size:12px;" 
            value="${r.booking_date || today}" 
            onchange="_updateGridRowData(${idx}, 'booking_date', this.value)" />
        </td>

        <!-- Jam Mulai -->
        <td style="padding:6px 8px;">
          <select class="form-control form-select" style="padding:6px 20px 6px 8px;font-size:12px;" 
            onchange="_updateGridRowData(${idx}, 'start_time', this.value)">
            ${timeOptions}
          </select>
        </td>

        <!-- Durasi -->
        <td style="padding:6px 8px;">
          <select class="form-control form-select" style="padding:6px 20px 6px 8px;font-size:12px;" 
            onchange="_onGridDurationChange(${idx}, this)">
            <option value="1" ${r.duration_hours === 1 ? 'selected' : ''}>1 Jam</option>
            <option value="2" ${r.duration_hours === 2 ? 'selected' : ''}>2 Jam</option>
            <option value="3" ${r.duration_hours === 3 ? 'selected' : ''}>3 Jam</option>
            <option value="4" ${r.duration_hours === 4 ? 'selected' : ''}>4 Jam</option>
            <option value="5" ${r.duration_hours === 5 ? 'selected' : ''}>5 Jam</option>
            <option value="8" ${r.duration_hours === 8 ? 'selected' : ''}>8 Jam</option>
          </select>
        </td>

        <!-- Total Harga -->
        <td style="padding:6px 8px;">
          <input type="number" class="form-control" id="grid-total-${idx}" 
            style="padding:6px 8px;font-size:12.5px;font-weight:700;color:var(--success);" 
            value="${r.total_amount || 0}" 
            onchange="_updateGridRowData(${idx}, 'total_amount', parseInt(this.value, 10) || 0)" />
        </td>

        <!-- Status -->
        <td style="padding:6px 8px;">
          <select class="form-control form-select" style="padding:6px 20px 6px 8px;font-size:11.5px;" 
            onchange="_updateGridRowData(${idx}, 'status', this.value)">
            <option value="confirmed" ${r.status === 'confirmed' ? 'selected' : ''}>✓ Dikonfirmasi</option>
            <option value="pending"   ${r.status === 'pending' ? 'selected' : ''}>⏳ Menunggu</option>
            <option value="completed" ${r.status === 'completed' ? 'selected' : ''}>🏁 Selesai</option>
          </select>
        </td>

        <!-- Catatan -->
        <td style="padding:6px 8px;">
          <input type="text" class="form-control" style="padding:6px 8px;font-size:12px;" 
            placeholder="Catatan..." value="${r.notes || ''}" 
            onchange="_updateGridRowData(${idx}, 'notes', this.value)" />
        </td>

        <!-- Hapus -->
        <td style="padding:6px 8px;text-align:center;">
          <button type="button" class="btn btn-ghost btn-icon btn-sm" title="Hapus baris" 
            onclick="removeGridRow(${idx})" style="color:var(--danger);font-size:14px;padding:4px 6px;">
            ✕
          </button>
        </td>
      </tr>
    `;
  }).join('');

  const filledCount = _gridRows.filter(r => r.customer_name && r.field_id).length;
  if (rowCountEl) rowCountEl.textContent = _gridRows.length;
  if (btnGridCount) btnGridCount.textContent = `${filledCount}/${_gridRows.length}`;
}

window._updateGridRowData = function (idx, key, value) {
  if (_gridRows[idx]) {
    _gridRows[idx][key] = value;
    const filledCount = _gridRows.filter(r => r.customer_name && r.field_id).length;
    const btnGridCount = document.getElementById('btn-grid-count');
    if (btnGridCount) btnGridCount.textContent = `${filledCount}/${_gridRows.length}`;
  }
};

window._onGridFieldChange = function (idx, selectEl) {
  const opt = selectEl.options[selectEl.selectedIndex];
  const fieldId = opt?.value;
  const price = parseFloat(opt?.getAttribute('data-price') || 0);

  if (_gridRows[idx]) {
    _gridRows[idx].field_id = fieldId;
    const dur = _gridRows[idx].duration_hours || 1;
    const newTotal = price * dur;
    _gridRows[idx].total_amount = newTotal;

    const totalInput = document.getElementById(`grid-total-${idx}`);
    if (totalInput) totalInput.value = newTotal;
    _updateGridRowData(idx, 'field_id', fieldId);
  }
};

window._onGridDurationChange = function (idx, selectEl) {
  const dur = parseInt(selectEl.value || 1, 10);
  if (_gridRows[idx]) {
    _gridRows[idx].duration_hours = dur;
    const fieldObj = _cachedFieldsList.find(f => f.id === _gridRows[idx].field_id);
    const price = fieldObj?.price_per_hour || 0;
    const newTotal = price * dur;
    _gridRows[idx].total_amount = newTotal;

    const totalInput = document.getElementById(`grid-total-${idx}`);
    if (totalInput) totalInput.value = newTotal;
  }
};

/**
 * Tambah 1 baris baru di tabel grid
 */
window.addGridRow = function (customData = null) {
  const today = new Date().toISOString().split('T')[0];
  const defaultField = _cachedFieldsList[0]?.id || '';
  const defaultPrice = (_cachedFieldsList[0]?.price_per_hour || 100000) * 2;

  _gridRows.push(customData || {
    customer_name: '',
    phone: '',
    field_id: defaultField,
    booking_date: today,
    start_time: '08:00',
    duration_hours: 2,
    total_amount: defaultPrice,
    status: 'confirmed',
    notes: 'Booking Walk-in'
  });

  renderGridRows();
};

/**
 * Hapus 1 baris di tabel grid
 */
window.removeGridRow = function (idx) {
  _gridRows.splice(idx, 1);
  if (!_gridRows.length) addGridRow();
  else renderGridRows();
};

/**
 * Bersihkan semua baris di tabel grid
 */
window.clearAllGridRows = function () {
  if (confirm('Bersihkan semua baris tabel?')) {
    _gridRows = [];
    addGridRow();
  }
};

/**
 * Simpan semua baris dari Grid Spreadsheet ke Supabase
 */
window.submitGridBookings = async function () {
  const validRows = _gridRows.filter(r => r.customer_name?.trim() && r.field_id && r.booking_date);
  if (!validRows.length) {
    showToast('Harap isi minimal 1 baris lengkap (Nama Pemesan, Lapangan, dan Tanggal).', 'warning');
    return;
  }

  const btn = document.getElementById('btn-save-grid');
  if (btn) {
    btn.disabled = true;
    btn.innerHTML = `<span class="spinner spinner-sm"></span> Menyimpan ${validRows.length} pesanan...`;
  }

  showToast(`Sedang menyimpan ${validRows.length} pesanan ke database...`, 'info');

  try {
    const formattedPayloads = validRows.map(r => ({
      customer_name: r.customer_name.trim(),
      phone: r.phone?.trim() || '',
      field_id: r.field_id,
      venue_id: r.field_id,
      booking_date: r.booking_date,
      start_time: r.start_time || '08:00',
      duration_hours: r.duration_hours || 1,
      total_amount: r.total_amount || 0,
      status: r.status || 'confirmed',
      payment_status: 'verified',
      notes: r.notes || 'Input Spreadsheet Admin',
    }));

    const results = await window._bookingAPI.batchCreateManualBookings(formattedPayloads);

    if (results.failed === 0) {
      showToast(`Sukses! Semua ${results.success} pesanan berhasil disimpan ke database! 🎉`, 'success');
      closeModal('import-booking-modal');
      _gridRows = [];
      loadBookingsTable(window._bookingAPI);
    } else {
      const firstErrMsg = results.errors?.[0]?.error || 'Error database';
      showToast(`Gagal: ${results.failed} pesanan gagal disimpan (${firstErrMsg})`, 'error');
      if (results.success > 0) {
        loadBookingsTable(window._bookingAPI);
      }
    }
  } catch (err) {
    console.error('[SIPELOR] submitGridBookings error:', err);
    showToast('Gagal menyimpan pesanan: ' + (err.message || err), 'error');
  } finally {
    if (btn) {
      btn.disabled = false;
      btn.innerHTML = `💾 Simpan Semua Pesanan (${validRows.length})`;
    }
  }
};

// ── Paste dari Excel Modal ────────────────────────────

window.openPasteExcelModal = function () {
  const ta = document.getElementById('paste-excel-textarea');
  if (ta) ta.value = '';
  openModal('paste-excel-modal');
};

/**
 * Terapkan data yang dicopy dari Excel ke Grid Spreadsheet
 */
window.applyPastedExcelData = function () {
  const ta = document.getElementById('paste-excel-textarea');
  const rawText = ta?.value?.trim();
  if (!rawText) {
    showToast('Silakan paste data tabel dari Excel terlebih dahulu.', 'warning');
    return;
  }

  const lines = rawText.split(/\r\n|\n/).filter(l => l.trim());
  if (!lines.length) return;

  const today = new Date().toISOString().split('T')[0];
  const newRows = [];

  for (let line of lines) {
    // Split by tab (Excel copy default) or semicolon/comma
    const cols = line.includes('\t') ? line.split('\t') : _splitCSVLine(line, line.includes(';') ? ';' : ',');
    if (!cols || cols.length === 0) continue;

    const name = cols[0]?.trim() || '';
    // Ignore header if pasted
    if (name.toLowerCase().includes('nama') || name.toLowerCase().includes('pemesan')) continue;

    const phone = cols[1]?.trim() || '';
    const fieldStr = cols[2]?.trim() || '';
    const dateStr = cols[3]?.trim() || today;
    const timeStr = cols[4]?.trim() || '08:00';
    const durStr = parseInt(cols[5]?.trim() || '1', 10) || 1;
    let totalStr = parseInt(cols[6]?.replace(/\D/g, '') || '0', 10);
    const notesStr = cols[7]?.trim() || 'Import Paste Excel';

    // Match Field
    let matchedField = null;
    if (_cachedFieldsList.length && fieldStr) {
      const q = fieldStr.toLowerCase();
      matchedField = _cachedFieldsList.find(f => (f.venue_name || '').toLowerCase() === q) ||
        _cachedFieldsList.find(f => (f.venue_name || '').toLowerCase().includes(q) || q.includes((f.venue_name || '').toLowerCase()));
    }
    const fieldId = matchedField ? matchedField.id : (_cachedFieldsList[0]?.id || '');
    if ((!totalStr || totalStr === 0) && matchedField) {
      totalStr = (matchedField.price_per_hour || 0) * durStr;
    }

    newRows.push({
      customer_name: name,
      phone: phone,
      field_id: fieldId,
      booking_date: dateStr,
      start_time: timeStr.substring(0, 5),
      duration_hours: durStr,
      total_amount: totalStr,
      status: 'confirmed',
      notes: notesStr,
    });
  }

  if (newRows.length) {
    _gridRows = newRows;
    renderGridRows();
    closeModal('paste-excel-modal');
    showToast(`Berhasil menerapkan ${newRows.length} baris dari Excel ke tabel! ✅`, 'success');
  } else {
    showToast('Format teks yang dipaste tidak dikenali.', 'warning');
  }
};

/**
 * Unduh Template CSV Resmi dengan contoh data valid
 */
window.downloadBookingCSVTemplate = async function () {
  showToast('Menyiapkan template CSV...', 'info');

  if (!_cachedFieldsList.length && window._bookingAPI) {
    try { _cachedFieldsList = await window._bookingAPI.getAllFields(); } catch (_) { }
  }

  // Contoh nama lapangan dari database yang ada
  const sampleField1 = _cachedFieldsList[0]?.venue_name || 'Lapangan Futsal 1';
  const sampleField2 = _cachedFieldsList[1]?.venue_name || 'Lapangan Badminton A';
  const sampleField3 = _cachedFieldsList[2]?.venue_name || 'Lapangan Basket Utama';

  const today = new Date().toISOString().split('T')[0];
  const tomorrow = new Date(Date.now() + 86400000).toISOString().split('T')[0];

  const headers = ['nama_pemesan', 'no_hp', 'nama_lapangan', 'tanggal', 'jam_mulai', 'durasi_jam', 'total_harga', 'status_pemesanan', 'status_pembayaran', 'catatan'];
  const sampleRows = [
    ['Budi Santoso', '081234567890', `"${sampleField1}"`, today, '09:00', '2', '200000', 'confirmed', 'verified', '"Booking Walk-in Kasir"'],
    ['Klub Badminton Bandung', '085612345678', `"${sampleField2}"`, tomorrow, '14:00', '3', '150000', 'confirmed', 'verified', '"Pemesanan via WhatsApp"'],
    ['Rian Pratama', '087711223344', `"${sampleField3}"`, tomorrow, '16:00', '1', '100000', 'pending', 'pending', '"DP Tunai di Lapangan"'],
  ];

  const csvString = [
    headers.join(','),
    ...sampleRows.map(r => r.join(','))
  ].join('\r\n');

  const blob = new Blob(['\uFEFF' + csvString], { type: 'text/csv;charset=utf-8;' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.setAttribute('href', url);
  link.setAttribute('download', `template_import_pemesanan_sipelordispora.csv`);
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
  showToast('Template CSV berhasil diunduh! Silakan isi dan upload kembali. ✅', 'success');
};

/**
 * Handle Drag and Drop CSV
 */
window.handleCSVDrop = function (event) {
  event.preventDefault();
  const dropzone = document.getElementById('csv-dropzone');
  if (dropzone) dropzone.style.borderColor = 'var(--border)';

  const files = event.dataTransfer?.files;
  if (files && files.length > 0) {
    processCSVFile(files[0]);
  }
};

/**
 * Handle File Selection from Input
 */
window.handleCSVFileSelect = function (event) {
  const files = event.target?.files;
  if (files && files.length > 0) {
    processCSVFile(files[0]);
  }
};

/**
 * Baca dan parse file CSV
 */
async function processCSVFile(file) {
  if (!file.name.toLowerCase().endsWith('.csv') && file.type !== 'text/csv') {
    showToast('Harap pilih file berekstensi .csv', 'warning');
    return;
  }

  showToast(`Membaca file ${file.name}...`, 'info');

  // Ensure fields are loaded
  if (!_cachedFieldsList.length && window._bookingAPI) {
    try { _cachedFieldsList = await window._bookingAPI.getAllFields(); } catch (_) { }
  }

  const reader = new FileReader();
  reader.onload = function (e) {
    try {
      const text = e.target.result;
      parseBookingCSV(text, file.name);
    } catch (err) {
      console.error('[SIPELOR] CSV parsing error:', err);
      showToast('Gagal membaca file CSV: ' + err.message, 'error');
    }
  };
  reader.onerror = function () {
    showToast('Gagal membuka file.', 'error');
  };
  reader.readAsText(file);
}

/**
 * Helper memecah baris CSV dengan dukungan tanda kutip
 */
function _splitCSVLine(line, delimiter = ',') {
  const result = [];
  let cur = '';
  let inQuotes = false;

  for (let i = 0; i < line.length; i++) {
    const c = line[i];
    if (c === '"') {
      if (inQuotes && line[i + 1] === '"') {
        cur += '"';
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (c === delimiter && !inQuotes) {
      result.push(cur.trim());
      cur = '';
    } else {
      cur += c;
    }
  }
  result.push(cur.trim());
  return result;
}

/**
 * Parser CSV ke format Pesanan SIPELOR
 */
function parseBookingCSV(csvText, fileName) {
  if (!csvText || !csvText.trim()) {
    showToast('File CSV kosong.', 'warning');
    return;
  }

  // Detect delimiter (comma vs semicolon)
  const firstLine = csvText.split(/\r\n|\n/)[0] || '';
  const delimiter = firstLine.includes(';') && !firstLine.includes(',') ? ';' : ',';

  const lines = csvText.split(/\r\n|\n/).map(l => l.trim()).filter(Boolean);
  if (lines.length < 2) {
    showToast('File CSV harus memiliki header dan minimal 1 baris data.', 'warning');
    return;
  }

  const rawHeaders = _splitCSVLine(lines[0], delimiter).map(h => h.toLowerCase().replace(/[\s_]/g, ''));

  // Header mapping
  const findHeaderIdx = (patterns) => {
    return rawHeaders.findIndex(h => patterns.some(p => h.includes(p)));
  };

  const idxName = findHeaderIdx(['namapemesan', 'pemesan', 'nama', 'customer', 'pelanggan']);
  const idxPhone = findHeaderIdx(['nohp', 'hp', 'phone', 'wa', 'whatsapp', 'telepon', 'kontak']);
  const idxField = findHeaderIdx(['namalapangan', 'lapangan', 'venue', 'field']);
  const idxDate = findHeaderIdx(['tanggal', 'tgl', 'date', 'bookingdate']);
  const idxTime = findHeaderIdx(['jammulai', 'jam', 'start', 'waktu', 'time']);
  const idxDuration = findHeaderIdx(['durasi', 'durasi_jam', 'duration', 'jam']);
  const idxTotal = findHeaderIdx(['totalharga', 'total', 'harga', 'amount', 'biaya', 'tarif']);
  const idxStatus = findHeaderIdx(['statuspemesanan', 'statusbooking', 'status']);
  const idxPayment = findHeaderIdx(['statuspembayaran', 'pembayaran', 'bayar', 'paymentstatus']);
  const idxNotes = findHeaderIdx(['catatan', 'notes', 'keterangan', 'sumber']);

  const parsed = [];

  for (let i = 1; i < lines.length; i++) {
    const cols = _splitCSVLine(lines[i], delimiter);
    if (!cols || cols.length === 0 || cols.every(c => !c)) continue;

    const rawName = (idxName >= 0 ? cols[idxName] : cols[0]) || '';
    const rawPhone = (idxPhone >= 0 ? cols[idxPhone] : cols[1]) || '';
    const rawField = (idxField >= 0 ? cols[idxField] : cols[2]) || '';
    const rawDate = (idxDate >= 0 ? cols[idxDate] : cols[3]) || '';
    const rawTime = (idxTime >= 0 ? cols[idxTime] : cols[4]) || '08:00';
    const rawDur = parseInt((idxDuration >= 0 ? cols[idxDuration] : cols[5]) || '1', 10) || 1;
    let rawTotal = parseInt((idxTotal >= 0 ? cols[idxTotal] : cols[6])?.replace(/\D/g, '') || '0', 10);
    const rawStatus = (idxStatus >= 0 ? cols[idxStatus] : 'confirmed')?.toLowerCase() || 'confirmed';
    const rawPay = (idxPayment >= 0 ? cols[idxPayment] : 'verified')?.toLowerCase() || 'verified';
    const rawNotes = (idxNotes >= 0 ? cols[idxNotes] : '') || '';

    // Match Field
    let matchedField = null;
    if (_cachedFieldsList.length && rawField) {
      const cleanFieldQuery = rawField.toLowerCase().trim();
      // 1. Exact match
      matchedField = _cachedFieldsList.find(f => (f.venue_name || '').toLowerCase().trim() === cleanFieldQuery);
      // 2. Partial match
      if (!matchedField) {
        matchedField = _cachedFieldsList.find(f =>
          (f.venue_name || '').toLowerCase().includes(cleanFieldQuery) ||
          cleanFieldQuery.includes((f.venue_name || '').toLowerCase())
        );
      }
    }

    // Auto calculate price if empty or 0
    if ((!rawTotal || rawTotal === 0) && matchedField) {
      rawTotal = (matchedField.price_per_hour || 0) * rawDur;
    }

    // Normalize date format (accept YYYY-MM-DD or DD/MM/YYYY)
    let formattedDate = rawDate;
    if (rawDate.includes('/')) {
      const parts = rawDate.split('/');
      if (parts.length === 3) {
        if (parts[2].length === 4) formattedDate = `${parts[2]}-${parts[1].padStart(2, '0')}-${parts[0].padStart(2, '0')}`;
      }
    }

    // Normalize time format (HH:MM)
    let formattedTime = rawTime.includes(':') ? rawTime.substring(0, 5) : `${rawTime.padStart(2, '0')}:00`;

    // Validation checks
    const errors = [];
    if (!rawName) errors.push('Nama pemesan kosong');
    if (!matchedField) errors.push(`Lapangan "${rawField || '—'}" tidak ditemukan`);
    if (!formattedDate || !/^\d{4}-\d{2}-\d{2}$/.test(formattedDate)) errors.push('Format tanggal tidak valid (YYYY-MM-DD)');

    const isValid = errors.length === 0;

    parsed.push({
      rowNumber: i,
      isValid: isValid,
      errors: errors,
      customer_name: rawName,
      phone: rawPhone,
      field_name: matchedField ? matchedField.venue_name : rawField,
      field_id: matchedField ? matchedField.id : null,
      booking_date: formattedDate,
      start_time: formattedTime,
      duration_hours: rawDur,
      total_amount: rawTotal,
      status: ['confirmed', 'pending', 'completed', 'cancelled'].includes(rawStatus) ? rawStatus : 'confirmed',
      payment_status: ['verified', 'pending', 'rejected'].includes(rawPay) ? rawPay : 'verified',
      notes: rawNotes || 'Import CSV Pesanan',
    });
  }

  _csvParsedRows = parsed;
  renderCSVPreview(fileName);
}

/**
 * Render tabel preview data hasil parse CSV
 */
function renderCSVPreview(fileName = '') {
  const container = document.getElementById('csv-preview-container');
  const tbody = document.getElementById('csv-preview-tbody');
  const dropzoneText = document.getElementById('dropzone-text');
  const btnImport = document.getElementById('btn-start-import');
  const btnImportCount = document.getElementById('btn-import-count');

  if (!container || !tbody) return;

  container.style.display = 'flex';
  if (dropzoneText && fileName) {
    dropzoneText.innerHTML = `📄 <strong>${fileName}</strong> (${_csvParsedRows.length} baris terdeteksi)`;
  }

  const validCount = _csvParsedRows.filter(r => r.isValid).length;
  const invalidCount = _csvParsedRows.length - validCount;

  const summary = document.getElementById('csv-preview-summary');
  if (summary) {
    summary.innerHTML = `
      📋 Preview Data (<span style="color:var(--success);font-weight:800;">${validCount} Valid</span>
      ${invalidCount > 0 ? `, <span style="color:var(--danger);font-weight:800;">${invalidCount} Error</span>` : ''})
    `;
  }

  tbody.innerHTML = _csvParsedRows.map(r => `
    <tr style="background:${r.isValid ? 'transparent' : '#FFF1F2'};">
      <td style="padding:7px 10px;text-align:center;">${r.rowNumber}</td>
      <td style="padding:7px 10px;">
        ${r.isValid
      ? `<span class="badge badge-success" style="font-size:11px;">✓ Siap</span>`
      : `<span class="badge badge-danger" style="font-size:10.5px;" title="${r.errors.join(', ')}">⚠️ ${r.errors[0]}</span>`}
      </td>
      <td style="padding:7px 10px;font-weight:600;">${r.customer_name || '—'}</td>
      <td style="padding:7px 10px;color:var(--text-muted);">${r.phone || '—'}</td>
      <td style="padding:7px 10px;font-weight:600;color:var(--primary);">${r.field_name || '—'}</td>
      <td style="padding:7px 10px;white-space:nowrap;">${r.booking_date || '—'}</td>
      <td style="padding:7px 10px;white-space:nowrap;">${r.start_time} (${r.duration_hours}j)</td>
      <td style="padding:7px 10px;font-weight:700;color:var(--success);white-space:nowrap;">${fmtRp(r.total_amount)}</td>
      <td style="padding:7px 10px;">${bookingStatusBadge(r.status)}</td>
    </tr>
  `).join('');

  if (btnImport && btnImportCount) {
    btnImport.disabled = validCount === 0;
    btnImportCount.textContent = validCount;
  }
}

/**
 * Reset Form Upload CSV
 */
window.resetCSVUpload = function () {
  _csvParsedRows = [];
  const container = document.getElementById('csv-preview-container');
  const fileInput = document.getElementById('csv-file-input');
  const dropzoneText = document.getElementById('dropzone-text');
  const btnImport = document.getElementById('btn-start-import');

  if (container) container.style.display = 'none';
  if (fileInput) fileInput.value = '';
  if (dropzoneText) dropzoneText.textContent = 'Pilih atau Drag & Drop file CSV di sini';
  if (btnImport) btnImport.disabled = true;
};

/**
 * Jalankan proses Import CSV ke database Supabase
 */
window.startCSVImport = async function () {
  const validRows = _csvParsedRows.filter(r => r.isValid);
  if (!validRows.length) {
    showToast('Tidak ada data valid yang dapat diimport.', 'warning');
    return;
  }

  const btn = document.getElementById('btn-start-import');
  if (btn) {
    btn.disabled = true;
    btn.innerHTML = `<span class="spinner spinner-sm"></span> Mengimport ${validRows.length} data...`;
  }

  showToast(`Sedang mengimport ${validRows.length} pemesanan ke database...`, 'info');

  try {
    const results = await window._bookingAPI.batchCreateManualBookings(validRows);

    if (results.failed === 0) {
      showToast(`Sukses! Semua ${results.success} pesanan berhasil diimport! 🎉`, 'success');
      closeModal('import-booking-modal');
      resetCSVUpload();
      loadBookingsTable(window._bookingAPI);
    } else {
      showToast(`Selesai: ${results.success} sukses, ${results.failed} gagal.`, 'warning');
      closeModal('import-booking-modal');
      resetCSVUpload();
      loadBookingsTable(window._bookingAPI);
    }
  } catch (err) {
    console.error('[SIPELOR] startCSVImport error:', err);
    showToast('Gagal mengimport pesanan: ' + (err.message || err), 'error');
  } finally {
    if (btn) {
      btn.disabled = false;
      btn.innerHTML = `🚀 Import Sekarang (${validRows.length} Data)`;
    }
  }
};

/**
 * Export Semua Data Pemesanan Aktif ke CSV
 */
window.exportBookingsCSV = async function () {
  showToast('Mengekspor seluruh data pemesanan...', 'info');

  try {
    // Ambil data pemesanan dari database sesuai filter aktif saat ini
    const { data } = await window._bookingAPI.getBookings({
      page: 1,
      limit: 1000,
      status: _bStatus,
      paymentStatus: _bPayStatus,
      search: _bSearch
    });

    if (!data || !data.length) {
      showToast('Tidak ada data pemesanan untuk diekspor.', 'warning');
      return;
    }

    const headers = [
      'ID Pemesanan',
      'Nama Pemesan',
      'No HP',
      'Nama Lapangan',
      'Jenis Olahraga',
      'Tanggal Main',
      'Jam Mulai',
      'Jam Selesai',
      'Durasi (Jam)',
      'Total Biaya (Rp)',
      'Status Pemesanan',
      'Status Pembayaran',
      'Tipe Booking',
      'Catatan',
      'Dibuat Pada'
    ];

    const rows = data.map(b => {
      const fieldName = b.fields?.venue_name || '';
      const fieldType = b.fields?.venue_type || '';
      const cleanNotes = (b.notes || '').replace(/"/g, '""');
      const userName = (b.user_name || '').replace(/"/g, '""');

      // Ekstrak no hp dari catatan jika ada format HP: 08xxx
      const hpMatch = (b.notes || '').match(/HP:\s*([^|]+)/i);
      const phone = hpMatch ? hpMatch[1].trim() : '';

      return [
        `"${b.booking_id || ''}"`,
        `"${userName}"`,
        `"${phone}"`,
        `"${fieldName}"`,
        `"${fieldType}"`,
        `"${b.booking_date || ''}"`,
        `"${b.start_time || ''}"`,
        `"${b.end_time || ''}"`,
        `"${b.duration_hours || 1}"`,
        `"${b.total_amount || 0}"`,
        `"${b.status || ''}"`,
        `"${b.payment_status || ''}"`,
        `"${b.booking_type || 'regular'}"`,
        `"${cleanNotes}"`,
        `"${b.created_at || ''}"`
      ].join(',');
    });

    const csvContent = '\uFEFF' + [headers.join(','), ...rows].join('\r\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    const today = new Date().toISOString().split('T')[0];
    link.setAttribute('href', url);
    link.setAttribute('download', `laporan_pemesanan_sipelor_${today}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(url);

    showToast(`Berhasil mengekspor ${data.length} data pemesanan! ✅`, 'success');
  } catch (e) {
    console.error('[SIPELOR] exportBookingsCSV error:', e);
    showToast('Gagal mengekspor data: ' + e.message, 'error');
  }
};
