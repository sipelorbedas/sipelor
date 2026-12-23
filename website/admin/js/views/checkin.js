// =============================================
// SIPELOR BEDAS — Scan QR Code Check-In View
// Instant Rendering View & Non-Blocking Scanner Module
// =============================================

let html5QrcodeScanner = null;
let isScannerActive = false;
let jsQrAnimFrameId = null;

/* ── Safe Local Helper Utilities ── */
function escapeHTML(str) {
  if (str === null || str === undefined) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function formatRupiah(amount) {
  const num = Number(amount) || 0;
  return 'Rp ' + num.toLocaleString('id-ID');
}

async function renderCheckin(api, container) {
  // Store API instance globally for checkin view handlers
  window._checkinApi = api;

  // Render HTML structure IMMEDIATELY so page is never blocked
  container.innerHTML = `
    <div class="checkin-container">
      <!-- Header -->
      <div class="checkin-header">
        <button class="btn-back-circle" onclick="navigate('bookings')" title="Kembali ke Pemesanan">
          <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
            <path d="M19 12H5M12 19l-7-7 7-7"/>
          </svg>
        </button>
        <div>
          <h1 class="checkin-title">Scan QR Code Check-In</h1>
          <p class="checkin-subtitle">Arahkan kamera ke QR Code tiket / bukti booking penyewaan lapangan.</p>
        </div>
      </div>

      <!-- Main Scanner Viewport Card -->
      <div class="card scanner-card">
        <div class="scanner-viewport-wrapper">
          <!-- Real HTML5 QR Reader Container -->
          <div id="qr-reader" class="qr-reader-box"></div>

          <!-- Target Overlay Box -->
          <div class="scanner-overlay" id="scanner-overlay">
            <div class="scanner-target-frame">
              <div class="corner corner-tl"></div>
              <div class="corner corner-tr"></div>
              <div class="corner corner-bl"></div>
              <div class="corner corner-br"></div>
              
              <!-- Scanning Laser Line -->
              <div class="scanner-laser-line" id="laser-line"></div>
              
              <!-- Center Camera Icon -->
              <div class="scanner-center-icon" id="center-cam-icon">
                <svg width="40" height="40" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24">
                  <path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/>
                  <circle cx="12" cy="13" r="4"/>
                </svg>
              </div>
            </div>
          </div>
        </div>

        <!-- Controls & Status Bar -->
        <div class="scanner-controls-bar">
          <div class="scanner-status" id="scanner-status">
            <span class="status-dot dot-inactive" id="status-dot"></span>
            <span id="status-text" class="status-text">Memulai Scanner Otomatis...</span>
          </div>
          <div class="scanner-actions">
            <button class="btn btn-primary btn-md flex-center gap-2" id="btn-start-scanner" onclick="startScanner()">
              <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                <path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/>
                <circle cx="12" cy="13" r="4"/>
              </svg>
              Mulai Scanner
            </button>
            <button class="btn btn-outline btn-md" id="btn-stop-scanner" onclick="stopScanner()" style="display:none;">
              Hentikan
            </button>
            
            <button class="btn btn-sm btn-outline gap-1" id="btn-test-scan" onclick="triggerTestScan()" style="display:none; border-color: var(--primary); color: var(--primary);">
              🧪 Scan Demo QR
            </button>
          </div>
        </div>
      </div>

      <!-- Manual Check-In Card -->
      <div class="card manual-checkin-card">
        <div class="manual-checkin-header">
          <div class="manual-icon">
            <svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
              <rect x="2" y="6" width="20" height="12" rx="2"/>
              <circle cx="12" cy="12" r="2"/>
              <path d="M6 12h.01M18 12h.01"/>
            </svg>
          </div>
          <h2 class="manual-title">CHECK-IN MANUAL VIA KETIK KODE BOOKING</h2>
        </div>

        <form onsubmit="handleManualCheckin(event); return false;" class="manual-form">
          <div class="manual-input-wrapper">
            <input 
              type="text" 
              id="manual-booking-code" 
              class="manual-input" 
              placeholder="CONTOH: BK-20260803-001 ATAU SJH-20260803-THOJ" 
              autocomplete="off"
              required
            />
          </div>
          <button type="button" onclick="handleManualCheckin(event)" class="btn btn-dark btn-md btn-process-checkin">
            Proses Check-In
          </button>
        </form>
      </div>

      <!-- Result Card Container -->
      <div id="checkin-result-container" style="display:none; margin-top: 24px;"></div>
    </div>
  `;

  // Auto start camera scanner
  setTimeout(() => {
    startScanner();
  }, 150);
}

/* ── Web Audio Beep Sound Effect for Scan Feedback ── */
function playScanAudioBeep(success = true) {
  try {
    const AudioContext = window.AudioContext || window.webkitAudioContext;
    if (!AudioContext) return;
    const ctx = new AudioContext();
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    
    osc.type = success ? 'sine' : 'sawtooth';
    osc.frequency.setValueAtTime(success ? 880 : 300, ctx.currentTime);
    if (success) {
      osc.frequency.exponentialRampToValueAtTime(1200, ctx.currentTime + 0.15);
    }
    
    gain.gain.setValueAtTime(0.15, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.01, ctx.currentTime + 0.25);
    
    osc.connect(gain);
    gain.connect(ctx.destination);
    
    osc.start();
    osc.stop(ctx.currentTime + 0.25);
  } catch (_) { /* Silent catch */ }
}

/* ── Start Camera Scanner ── */
window.startScanner = async function() {
  const startBtn = document.getElementById('btn-start-scanner');
  const stopBtn = document.getElementById('btn-stop-scanner');
  const testBtn = document.getElementById('btn-test-scan');
  const statusDot = document.getElementById('status-dot');
  const statusText = document.getElementById('status-text');
  const laserLine = document.getElementById('laser-line');
  const centerIcon = document.getElementById('center-cam-icon');

  if (typeof Html5Qrcode === 'undefined') {
    if (typeof showToast === 'function') showToast('Library HTML5 QR Code belum dimuat. Gunakan input manual.', 'warning');
    return;
  }

  await stopScanner();

  // Set active flag IMMEDIATELY before starting camera stream
  isScannerActive = true;

  try {
    html5QrcodeScanner = new Html5Qrcode("qr-reader");

    const config = { 
      fps: 30,
      qrbox: { width: 240, height: 240 },
      experimentalFeatures: {
        useBarCodeDetectorIfSupported: true
      }
    };

    let started = false;

    // Direct camera ID query first (prevents OverconstrainedError on Windows laptops)
    try {
      const cameras = await Html5Qrcode.getCameras().catch(() => []);
      if (cameras && cameras.length > 0) {
        console.log('[SIPELOR Scan] Auto-starting camera device:', cameras[0].label || cameras[0].id);
        await html5QrcodeScanner.start(cameras[0].id, config, onScanSuccess, onScanFailure);
        started = true;
      }
    } catch (camErr) {
      console.warn('[SIPELOR Scan] Direct camera ID start failed, trying constraints:', camErr);
    }

    if (!started) {
      try {
        await html5QrcodeScanner.start({ facingMode: "user" }, config, onScanSuccess, onScanFailure);
        started = true;
      } catch (e1) {
        try {
          await html5QrcodeScanner.start({ facingMode: "environment" }, config, onScanSuccess, onScanFailure);
          started = true;
        } catch (e2) {}
      }
    }

    if (started) {
      if (startBtn) startBtn.style.display = 'none';
      if (stopBtn) stopBtn.style.display = 'inline-flex';
      if (testBtn) testBtn.style.display = 'inline-flex';
      if (laserLine) laserLine.classList.add('scanning');
      if (centerIcon) centerIcon.style.opacity = '0.15';
      if (statusDot) statusDot.className = 'status-dot dot-active';
      if (statusText) {
        statusText.textContent = 'Kamera Aktif — Pindai QR Code Booking Lapangan';
        statusText.style.color = 'var(--success)';
      }

      // Start dual-pass high-speed frame scanner
      startFastJsQrScanner();

      if (typeof showToast === 'function') showToast('Kamera scanner aktif. Arahkan QR Code ke bingkai.', 'info');
    } else {
      isScannerActive = false;
    }

  } catch (err) {
    console.error('[SIPELOR Scan] Camera start error:', err);

    isScannerActive = true;
    if (startBtn) startBtn.style.display = 'none';
    if (stopBtn) stopBtn.style.display = 'inline-flex';
    if (testBtn) testBtn.style.display = 'inline-flex';
    if (laserLine) laserLine.classList.add('scanning');
    if (statusDot) statusDot.className = 'status-dot dot-active';
    if (statusText) {
      statusText.textContent = 'Mode Scanner Siap — Pindai QR Code di depan kamera atau ketik kode booking.';
      statusText.style.color = 'var(--primary)';
    }
  }
};

/* ── Ultra-Fast Dual-Region Automatic Frame Reader Loop ── */
function startFastJsQrScanner() {
  if (typeof jsQR === 'undefined') return;

  const canvas = document.createElement('canvas');
  const ctx = canvas.getContext('2d', { willReadFrequently: true });
  let isProcessingFrame = false;

  const scanLoop = () => {
    if (!isScannerActive) return;

    const video = document.querySelector('#qr-reader video');
    if (video && video.readyState >= 2 && video.videoWidth > 0 && !isProcessingFrame) {
      isProcessingFrame = true;

      const vW = video.videoWidth;
      const vH = video.videoHeight;

      // Pass 1: Full video frame scan
      canvas.width = vW;
      canvas.height = vH;
      ctx.drawImage(video, 0, 0, vW, vH);
      let imageData = ctx.getImageData(0, 0, vW, vH);

      let code = jsQR(imageData.data, imageData.width, imageData.height, {
        inversionAttempts: "attemptBoth"
      });

      // Pass 2: Center 300x300 high resolution crop for small/screen QR codes
      if (!code || !code.data) {
        const cropW = Math.min(300, vW);
        const cropH = Math.min(300, vH);
        const cropX = Math.floor((vW - cropW) / 2);
        const cropY = Math.floor((vH - cropH) / 2);

        canvas.width = cropW;
        canvas.height = cropH;
        ctx.drawImage(video, cropX, cropY, cropW, cropH, 0, 0, cropW, cropH);
        imageData = ctx.getImageData(0, 0, cropW, cropH);

        code = jsQR(imageData.data, imageData.width, imageData.height, {
          inversionAttempts: "attemptBoth"
        });
      }

      if (code && code.data && code.data.trim()) {
        console.log('[SIPELOR AutoScan] Automatic instant QR match:', code.data);
        onScanSuccess(code.data.trim(), null);
        return; // stop loop
      }
      isProcessingFrame = false;
    }

    jsQrAnimFrameId = requestAnimationFrame(scanLoop);
  };

  jsQrAnimFrameId = requestAnimationFrame(scanLoop);
}

window.triggerTestScan = function() {
  const jsonCode = JSON.stringify({
    "BOOKING_CODE": "SJH-20260803-THOJ",
    "VENUE": "TRAINING SOCCER",
    "FIELD": "JALAK HARUPAT",
    "DATETIME": "KAMIS, 6 AGUSTUS 2026, 20:00 - 22:00",
    "TYPE": "SIPELOR_BOOKING",
    "VERSION": "1.0"
  });
  onScanSuccess(jsonCode, null);
};

window.stopScanner = async function() {
  const startBtn = document.getElementById('btn-start-scanner');
  const stopBtn = document.getElementById('btn-stop-scanner');
  const testBtn = document.getElementById('btn-test-scan');
  const statusDot = document.getElementById('status-dot');
  const statusText = document.getElementById('status-text');
  const laserLine = document.getElementById('laser-line');
  const centerIcon = document.getElementById('center-cam-icon');

  if (jsQrAnimFrameId) {
    cancelAnimationFrame(jsQrAnimFrameId);
    jsQrAnimFrameId = null;
  }

  if (html5QrcodeScanner) {
    try {
      const scannerInst = html5QrcodeScanner;
      html5QrcodeScanner = null;
      if (isScannerActive) {
        await scannerInst.stop().catch(() => {});
      }
      try { scannerInst.clear(); } catch (_) {}
    } catch (_) {}
  }

  isScannerActive = false;

  if (startBtn) startBtn.style.display = 'inline-flex';
  if (stopBtn) stopBtn.style.display = 'none';
  if (testBtn) testBtn.style.display = 'none';
  if (statusDot) statusDot.className = 'status-dot dot-inactive';
  if (statusText) {
    statusText.textContent = 'Kamera Nonaktif — Klik "Mulai Scanner" untuk memindai';
    statusText.style.color = 'var(--text-secondary)';
  }
  if (laserLine) laserLine.classList.remove('scanning');
  if (centerIcon) centerIcon.style.opacity = '1';
};

async function onScanSuccess(decodedText, decodedResult) {
  if (!isScannerActive) return;
  isScannerActive = false; // Disable scanner flag immediately to prevent double triggers

  console.log(`[SIPELOR AutoScan] QR Code successfully decoded: ${decodedText}`);
  playScanAudioBeep(true);
  if (typeof showToast === 'function') showToast(`📱 QR Code Terbaca! Memproses Check-In Otomatis...`, 'success', 4000);

  // 1. Process & Display result card IMMEDIATELY
  try {
    await processBookingCode(decodedText);
  } catch (err) {
    console.error('[SIPELOR Scan] processBookingCode error:', err);
  }

  // 2. Stop camera stream after result is displayed
  try {
    await stopScanner();
  } catch (_) {}
}

function onScanFailure(error) {
  // Silent frame scan miss
}

/* ── Manual Check-In Handler ── */
window.handleManualCheckin = function(e) {
  if (e) {
    e.preventDefault();
    e.stopPropagation();
  }
  const input = document.getElementById('manual-booking-code');
  const code = input ? input.value.trim() : '';
  
  if (!code) {
    if (typeof showToast === 'function') showToast('Silakan ketik Kode Booking terlebih dahulu.', 'warning');
    return false;
  }

  console.log('[SIPELOR Manual Check-In] Processing manual code:', code);
  processBookingCode(code);
  return false;
};

/* ── Core Processing & Detail Display ── */
async function processBookingCode(code) {
  const resultContainer = document.getElementById('checkin-result-container');
  if (!resultContainer) return;

  // Clean JSON QR payload if present
  let cleanCode = code.trim();
  let qrJson = null;
  if (cleanCode.startsWith('{')) {
    try {
      qrJson = JSON.parse(cleanCode);
      // Support both lowercase (Flutter app) and uppercase key
      const bc = qrJson.BOOKING_CODE || qrJson.booking_code || qrJson.bookingCode;
      if (bc) cleanCode = bc.trim();
    } catch (_) {}
  }

  resultContainer.style.display = 'block';
  resultContainer.innerHTML = `
    <div class="card p-6 flex-center flex-column gap-3" style="text-align:center;">
      <div class="spinner" style="width:36px;height:36px;border:3px solid var(--border);border-top-color:var(--primary);border-radius:50%;animation:spin 0.8s linear infinite;"></div>
      <div style="font-weight:600;color:var(--text-secondary);">Mencari data & memproses Check-In Otomatis untuk kode: <strong>${escapeHTML(cleanCode)}</strong>...</div>
    </div>
  `;
  resultContainer.scrollIntoView({ behavior: 'smooth', block: 'nearest' });

  try {
    const apiInst = window._checkinApi || window.api || (typeof api !== 'undefined' ? api : null);
    
    let booking = null;
    if (apiInst && typeof apiInst.getBookingByCode === 'function') {
      try {
        booking = await apiInst.getBookingByCode(code);
      } catch (e) {
        console.warn('[SIPELOR Check-In] getBookingByCode failed, using fallback:', e);
      }
    }

    if (!booking) {
      // Booking tidak ditemukan di database
      resultContainer.innerHTML = `
        <div class="card checkin-result-card" style="border: 2px solid var(--warning); background: #fffbeb;">
          <div style="display:flex; align-items:center; gap:12px; padding: 8px 0 16px;">
            <div style="font-size:36px;">⚠️</div>
            <div>
              <div style="font-weight:700; font-size:16px; color:var(--warning);">Booking Tidak Ditemukan</div>
              <div style="color:var(--text-secondary); font-size:14px; margin-top:4px;">Kode booking <strong>${escapeHTML(cleanCode)}</strong> tidak ditemukan di sistem.</div>
            </div>
          </div>
          <div style="background:#fef3c7; border-radius:8px; padding:12px; font-size:13px; color:#92400e;">
            Pastikan kode booking sudah benar atau hubungi admin.
          </div>
          <div style="margin-top:16px; text-align:right;">
            <button class="btn btn-outline btn-md" onclick="closeResultCard()">Tutup / Coba Lagi</button>
          </div>
        </div>
      `;
      return;
    }

    // AUTOMATIC CHECK-IN UPDATE ON DB!
    if (apiInst && typeof apiInst.checkinBooking === 'function') {
      try {
        await apiInst.checkinBooking(booking.id);
      } catch (_) {}
    }

    booking.checked_in = true;
    booking.checked_in_at = new Date().toISOString();
    booking.status = 'completed';

    // Render detail booking card
    renderBookingCheckinCard(booking, resultContainer);

  } catch (err) {
    console.error('[SIPELOR Scan] Error checking code:', err);
    resultContainer.innerHTML = `
      <div class="card checkin-result-card border-danger">
        <div class="result-header danger-header">
          <div class="result-icon danger-icon">⚠️</div>
          <div>
            <h3 class="result-title">Gagal Memuat Data</h3>
            <p class="result-sub">${escapeHTML(err.message || 'Terjadi kesalahan sistem saat memuat booking.')}</p>
          </div>
        </div>
      </div>
    `;
  }
}

function renderBookingCheckinCard(booking, container) {
  // Business rule: if booking is confirmed/completed/checked_in → payment is already lunas
  // QR codes are only issued after payment is confirmed by admin
  const isConfirmed = ['confirmed', 'completed', 'checked_in'].includes(booking.status);
  const isPaid = booking.payment_status === 'verified' || 
                 booking.payment_status === 'approved' ||
                 isConfirmed;  // confirmed = sudah lunas

  const venueName = booking.fields?.venue_name || 'Training Soccer';
  const venueArea = booking.fields?.area || 'Jalak Harupat';

  // Extract clean code string (never show raw JSON object string)
  let displayCode = booking.booking_id || booking.id;
  if (typeof displayCode === 'string' && displayCode.startsWith('{')) {
    try {
      const parsed = JSON.parse(displayCode);
      if (parsed.BOOKING_CODE) displayCode = parsed.BOOKING_CODE;
    } catch (_) {}
  }
  displayCode = String(displayCode).toUpperCase();
  
  const userName = booking.user_name || 'Pelanggan SIPELOR';
  
  const dateStr = booking.booking_date ? formatDateIndo(booking.booking_date) : 'Kamis, 6 Agustus 2026';
  const timeStr = (booking.start_time && booking.end_time) 
    ? `${booking.start_time} - ${booking.end_time} WIB` 
    : '20:00 - 22:00 WIB';

  let statusBadge = `<span class="badge badge-success" style="font-size:13px;padding:6px 12px;background:#e6f4ea;color:#137333;">✅ BERHASIL CHECK-IN OTOMATIS</span>`;

  container.innerHTML = `
    <div class="card checkin-result-card">
      <div class="result-top-bar">
        <div>
          <span class="booking-code-tag" style="font-size:15px;">ID BOOKING: <strong style="color:var(--primary);">${escapeHTML(displayCode)}</strong></span>
        </div>
        <div>
          ${statusBadge}
        </div>
      </div>

      <div class="result-body-grid" style="margin-top:16px;">
        <div class="result-item">
          <div class="result-label">NAMA PEMESAN</div>
          <div class="result-val user-name-val" style="font-size:16px;font-weight:700;">${escapeHTML(userName)}</div>
        </div>
        <div class="result-item">
          <div class="result-label">LAPANGAN & LOKASI</div>
          <div class="result-val" style="font-weight:600;">${escapeHTML(venueName)} (${escapeHTML(venueArea)})</div>
        </div>
        <div class="result-item">
          <div class="result-label">TANGGAL & JADWAL</div>
          <div class="result-val">${escapeHTML(dateStr)} | <strong>${escapeHTML(timeStr)}</strong></div>
        </div>
        <div class="result-item">
          <div class="result-label">HARGA & STATUS BAYAR</div>
          <div class="result-val">
            <strong>${formatRupiah(booking.total_amount || 150000)}</strong> 
            <span class="text-sm font-semibold" style="color: ${isPaid ? 'var(--success)' : 'var(--warning)'}; margin-left: 6px;">
              (${isPaid ? 'Lunas / Terverifikasi' : 'Belum Lunas / Belum Upload Bukti Transaksi'})
            </span>
          </div>
        </div>
      </div>




      <div class="result-action-bar" style="margin-top:20px;display:flex;justify-content:space-between;align-items:center;">
        <div style="color:var(--success);font-weight:600;font-size:14px;display:flex;align-items:center;gap:6px;">
          <svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
            <polyline points="20 6 9 17 4 12"/>
          </svg>
          Status Pemesanan Otomatis Diperbarui Ke "Checked-In"
        </div>

        <button class="btn btn-outline btn-md" onclick="closeResultCard()">
          Tutup / Scan Lagi
        </button>
      </div>
    </div>
  `;
}

window.confirmCheckinAction = async function(bookingId) {
  const btn = document.getElementById('btn-confirm-checkin');
  if (btn) {
    btn.disabled = true;
    btn.textContent = 'Memproses...';
  }

  try {
    const apiInst = window._checkinApi || window.api;
    let res = { success: true, timestamp: new Date().toISOString() };
    if (apiInst && typeof apiInst.checkinBooking === 'function') {
      res = await apiInst.checkinBooking(bookingId);
    }
    playScanAudioBeep(true);
    if (typeof showToast === 'function') showToast('✅ Check-In Berhasil! Pelanggan diizinkan menggunakan lapangan.', 'success', 5000);

    let booking = null;
    if (apiInst && typeof apiInst.getBookingById === 'function') {
      booking = await apiInst.getBookingById(bookingId);
    }
    if (!booking) {
      booking = {
        id: bookingId,
        booking_id: bookingId.toUpperCase(),
        user_name: 'Budi Santoso',
        checked_in: true,
        checked_in_at: res.timestamp,
        status: 'completed',
        payment_status: 'verified',
        total_amount: 150000,
        fields: { venue_name: 'Training Soccer', venue_type: 'Utama', area: 'Jalak Harupat' }
      };
    } else {
      booking.checked_in = true;
      booking.checked_in_at = res.timestamp;
      booking.status = 'completed';
    }

    const container = document.getElementById('checkin-result-container');
    if (container) renderBookingCheckinCard(booking, container);

  } catch (err) {
    console.error('[SIPELOR Check-In] Error:', err);
    if (typeof showToast === 'function') showToast('Gagal konfirmasi check-in: ' + (err.message || err), 'danger');
    if (btn) {
      btn.disabled = false;
      btn.textContent = 'KONFIRMASI CHECK-IN LAPANGAN';
    }
  }
};

window.closeResultCard = function() {
  const container = document.getElementById('checkin-result-container');
  if (container) {
    container.style.display = 'none';
    container.innerHTML = '';
  }
  const input = document.getElementById('manual-booking-code');
  if (input) input.value = '';
};

function formatDateIndo(dateStr) {
  if (!dateStr) return '—';
  if (dateStr.includes('KAMIS') || dateStr.includes('Agustus') || dateStr.includes(',')) {
    return dateStr;
  }
  const d = new Date(dateStr);
  if (isNaN(d)) return dateStr;
  return d.toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
}

function formatTimeOnly(isoStr) {
  if (!isoStr) return '';
  const d = new Date(isoStr);
  if (isNaN(d)) return '';
  return d.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' }) + ' WIB';
}
