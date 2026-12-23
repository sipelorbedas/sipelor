// =============================================
// SIPELOR BEDAS — Splash Screen Management View
// Upload and manage app splash screen images
// =============================================

class SplashView {
  constructor(api) {
    this.api = api;
    this.currentSplashUrl = null;
    this.isUploading = false;
    this.selectedFile = null;
  }

  async render(container) {
    const target = container || document.getElementById('page-content');
    if (!target) return;

    target.innerHTML = `
      <div class="page-header">
        <div class="page-header-left">
          <div class="page-title">📱 Splash Screen</div>
          <div class="page-subtitle">Kelola gambar splash screen yang ditampilkan saat aplikasi dibuka.</div>
        </div>
      </div>

      <div class="page-content">
        <div class="card">
          <div class="card-header">
            <div>
              <div style="font-size:15px;font-weight:700;color:var(--text-primary);">Upload Gambar Splash Screen</div>
              <div style="font-size:12px;color:var(--text-secondary);margin-top:2px;">Gambar akan ditampilkan sebagai splash screen setelah native launch screen</div>
            </div>
          </div>

          <div class="card-body">
            <div class="splash-upload-section">
              <div class="current-splash-preview">
                <h4>Gambar Splash Saat Ini</h4>
                <div class="splash-preview-container" id="splash-preview">
                  <div class="no-splash-message">
                    <svg width="48" height="48" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24">
                      <rect x="3" y="3" width="18" height="18" rx="2"/>
                      <circle cx="9" cy="9" r="2"/>
                      <path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21"/>
                    </svg>
                    <p>Belum ada gambar splash yang diupload</p>
                  </div>
                </div>
              </div>

              <div class="upload-form">
                <h4>Upload Gambar Baru</h4>
                <input type="file" id="splash-file-input" accept="image/*" style="display: none;">
                <div class="upload-area" id="upload-area">
                  <div class="upload-placeholder">
                    <svg width="32" height="32" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24">
                      <path d="M14.5 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7.5L14.5 2z"/>
                      <polyline points="14,2 14,8 20,8"/>
                      <line x1="16" y1="13" x2="8" y2="13"/>
                      <line x1="16" y1="17" x2="8" y2="17"/>
                      <polyline points="10,9 9,9 8,9"/>
                    </svg>
                    <p>Klik untuk memilih gambar atau drag & drop</p>
                    <small>Format: JPG, PNG, WebP. Ukuran maksimal: 5MB</small>
                  </div>
                </div>

                <div style="margin-top:12px;">
                  <label style="display:block;font-size:12px;font-weight:700;color:var(--text-primary);margin-bottom:6px;">
                    Berlaku Sampai (Opsional — otomatis kembali ke X-Banner Default setelah lewat)
                  </label>
                  <input type="datetime-local" id="splash-expires-at" class="form-control" style="max-width:280px;" />
                </div>

                <div class="upload-actions">
                  <button class="btn btn-primary" id="upload-btn" disabled>
                    <span class="btn-text">Upload Gambar</span>
                    <span class="btn-spinner" style="display: none;">
                      <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                        <path d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"/>
                      </svg>
                    </span>
                  </button>
                  <button class="btn btn-secondary" id="reset-btn">Aktifkan X-Banner Default</button>
                </div>
              </div>
            </div>

            <div class="splash-info">
              <div class="info-item">
                <h5>📱 Preview di Aplikasi</h5>
                <p>Gambar splash akan muncul saat aplikasi pertama kali dibuka.</p>
              </div>
              <div class="info-item">
                <h5>⚡ Update Real-time</h5>
                <p>Perubahan akan langsung tersinkronisasi ke aplikasi mobile.</p>
              </div>
              <div class="info-item">
                <h5>🎨 Rekomendasi</h5>
                <p>Gunakan gambar dengan rasio 9:16 (portrait) resolusi tinggi.</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    `;

    this.attachEventListeners();
    await this.loadCurrentSplash();
  }

  attachEventListeners() {
    const fileInput = document.getElementById('splash-file-input');
    const uploadArea = document.getElementById('upload-area');
    const uploadBtn = document.getElementById('upload-btn');
    const resetBtn = document.getElementById('reset-btn');

    if (!fileInput || !uploadArea || !uploadBtn) return;

    // File input change
    fileInput.addEventListener('change', (e) => {
      const file = e.target.files[0];
      if (file) {
        this.handleFileSelect(file);
      }
    });

    // Drag and drop
    uploadArea.addEventListener('dragover', (e) => {
      e.preventDefault();
      uploadArea.classList.add('drag-over');
    });

    uploadArea.addEventListener('dragleave', () => {
      uploadArea.classList.remove('drag-over');
    });

    uploadArea.addEventListener('drop', (e) => {
      e.preventDefault();
      uploadArea.classList.remove('drag-over');
      const files = e.dataTransfer.files;
      if (files.length > 0) {
        this.handleFileSelect(files[0]);
      }
    });

    // Click to select
    uploadArea.addEventListener('click', () => {
      fileInput.click();
    });

    // Upload button
    uploadBtn.addEventListener('click', () => {
      this.uploadSplashImage();
    });

    // Reset button
    if (resetBtn) {
      resetBtn.addEventListener('click', () => {
        this.resetSplashImage();
      });
    }
  }

  handleFileSelect(file) {
    if (!file.type.startsWith('image/')) {
      showToast('File harus berupa gambar', 'error');
      return;
    }

    if (file.size > 5 * 1024 * 1024) {
      showToast('Ukuran file maksimal 5MB', 'error');
      return;
    }

    const reader = new FileReader();
    reader.onload = (e) => {
      const uploadArea = document.getElementById('upload-area');
      if (uploadArea) {
        uploadArea.innerHTML = `
          <div class="upload-preview">
            <img src="${e.target.result}" alt="Preview" style="max-width: 100%; max-height: 200px; border-radius: 8px; object-fit: contain;">
            <div class="file-info">
              <strong>${file.name}</strong>
              <small>${(file.size / 1024 / 1024).toFixed(2)} MB — Klik untuk ganti</small>
            </div>
          </div>
        `;
      }
      const uploadBtn = document.getElementById('upload-btn');
      if (uploadBtn) uploadBtn.disabled = false;
    };
    reader.readAsDataURL(file);

    this.selectedFile = file;
  }

  async loadCurrentSplash() {
    try {
      let splashUrl = null;
      if (this.api && typeof this.api.getAppConfig === 'function') {
        splashUrl = await this.api.getAppConfig('splash_image_url');
      }

      if (!splashUrl) {
        splashUrl = localStorage.getItem('splash_image_url');
      }

      if (splashUrl) {
        let expiresAt = null;
        if (this.api && typeof this.api.getAppConfig === 'function') {
          expiresAt = await this.api.getAppConfig('splash_expires_at');
        }
        const isExpired = expiresAt && new Date() > new Date(expiresAt);
        if (isExpired) {
          this.showDefaultPreview();
          return;
        }
        this.currentSplashUrl = splashUrl;
        this.updateSplashPreview(splashUrl, expiresAt);
        const resetBtn = document.getElementById('reset-btn');
        if (resetBtn) resetBtn.style.display = '';
      } else {
        this.showDefaultPreview();
      }
    } catch (error) {
      console.error('Error loading current splash:', error);
    }
  }

  showDefaultPreview() {
    const preview = document.getElementById('splash-preview');
    if (!preview) return;
    preview.innerHTML = `
      <div style="display:flex;flex-direction:column;align-items:center;gap:12px;width:100%;">
        <img src="images/splash_default.jpg" alt="Default X-Banner Splash" style="max-width: 100%; max-height: 320px; border-radius: 8px; box-shadow: var(--shadow); object-fit: contain;">
        <div class="splash-status">
          <span class="status-active">✓ Default Aktif (X-Banner SIPELOR v2)</span>
        </div>
      </div>
    `;
  }

  updateSplashPreview(url, expiresAt = null) {
    const preview = document.getElementById('splash-preview');
    if (!preview) return;
    const expText = expiresAt ? `<small style="color:var(--text-secondary);">Berakhir: ${new Date(expiresAt).toLocaleString('id-ID')}</small>` : '';
    preview.innerHTML = `
      <div style="display:flex;flex-direction:column;align-items:center;gap:12px;width:100%;">
        <img src="${url}" alt="Current Splash" style="max-width: 100%; max-height: 320px; border-radius: 8px; box-shadow: var(--shadow); object-fit: contain;">
        <div class="splash-status" style="display:flex;flex-direction:column;align-items:center;gap:4px;">
          <span class="status-active">✓ Custom Splash Aktif</span>
          ${expText}
        </div>
      </div>
    `;
  }

  async uploadSplashImage() {
    if (!this.selectedFile) return;

    this.isUploading = true;
    const uploadBtn = document.getElementById('upload-btn');
    const btnText = uploadBtn?.querySelector('.btn-text');
    const btnSpinner = uploadBtn?.querySelector('.btn-spinner');

    if (uploadBtn) uploadBtn.disabled = true;
    if (btnText) btnText.textContent = 'Mengupload...';
    if (btnSpinner) btnSpinner.style.display = '';

    try {
      if (!supabaseClient) throw new Error('Supabase client tidak tersedia');

      const fileExt = this.selectedFile.name.split('.').pop();
      const fileName = `splash_${Date.now()}.${fileExt}`;
      const filePath = `splash/${fileName}`;

      const { data, error } = await supabaseClient.storage
        .from('assets')
        .upload(filePath, this.selectedFile, {
          cacheControl: '3600',
          upsert: true
        });

      if (error) throw error;

      const { data: urlData } = supabaseClient.storage
        .from('assets')
        .getPublicUrl(filePath);

      const splashUrl = urlData.publicUrl;

      const expInput = document.getElementById('splash-expires-at')?.value;
      const expIso = expInput ? new Date(expInput).toISOString() : '';

      if (this.api && typeof this.api.setAppConfig === 'function') {
        await this.api.setAppConfig('splash_image_url', splashUrl);
        await this.api.setAppConfig('splash_expires_at', expIso);
      }
      localStorage.setItem('splash_image_url', splashUrl);
      this.currentSplashUrl = splashUrl;

      this.updateSplashPreview(splashUrl, expIso || null);
      const resetBtn = document.getElementById('reset-btn');
      if (resetBtn) resetBtn.style.display = '';

      showToast('Gambar splash screen berhasil disimpan!', 'success');

      // Reset upload area
      const uploadArea = document.getElementById('upload-area');
      if (uploadArea) {
        uploadArea.innerHTML = `
          <div class="upload-placeholder">
            <svg width="32" height="32" fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24">
              <path d="M14.5 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7.5L14.5 2z"/>
              <polyline points="14,2 14,8 20,8"/>
              <line x1="16" y1="13" x2="8" y2="13"/>
              <line x1="16" y1="17" x2="8" y2="17"/>
              <polyline points="10,9 9,9 8,9"/>
            </svg>
            <p>Klik untuk memilih gambar atau drag & drop</p>
            <small>Format: JPG, PNG, WebP. Ukuran maksimal: 5MB</small>
          </div>
        `;
      }
      const fileInput = document.getElementById('splash-file-input');
      if (fileInput) fileInput.value = '';

    } catch (error) {
      console.error('Upload error:', error);
      showToast('Gagal mengupload gambar: ' + (error.message || error), 'error');
    } finally {
      this.isUploading = false;
      if (uploadBtn) uploadBtn.disabled = true;
      if (btnText) btnText.textContent = 'Upload Gambar';
      if (btnSpinner) btnSpinner.style.display = 'none';
      this.selectedFile = null;
    }
  }

  async resetSplashImage() {
    if (!confirm('Terapkan X-Banner SIPELOR v2 sebagai splash screen aktif di semua aplikasi (termasuk Play Store)?')) return;
    const resetBtn = document.getElementById('reset-btn');
    if (resetBtn) { resetBtn.disabled = true; resetBtn.textContent = 'Menerapkan...'; }
    try {
      if (!supabaseClient) throw new Error('Supabase client tidak tersedia');

      // Upload X-Banner default ke Supabase Storage agar APK di Play Store langsung otomatis berubah
      const resp = await fetch('images/splash_default.jpg');
      if (!resp.ok) throw new Error('File images/splash_default.jpg tidak ditemukan');
      const blob = await resp.blob();
      const filePath = 'splash/default_x_banner.jpg';

      const { error: upErr } = await supabaseClient.storage
        .from('assets')
        .upload(filePath, blob, { contentType: 'image/jpeg', cacheControl: '3600', upsert: true });
      if (upErr) throw upErr;

      const { data: urlData } = supabaseClient.storage.from('assets').getPublicUrl(filePath);
      const defaultUrl = urlData.publicUrl;

      if (this.api && typeof this.api.setAppConfig === 'function') {
        await this.api.setAppConfig('splash_image_url', defaultUrl);
        await this.api.deleteAppConfig('splash_expires_at');
      }
      localStorage.setItem('splash_image_url', defaultUrl);
      this.currentSplashUrl = defaultUrl;
      this.updateSplashPreview(defaultUrl, null);
      showToast('X-Banner Default berhasil diterapkan ke semua pengguna Play Store!', 'success');

    } catch (error) {
      console.error('Reset error:', error);
      showToast('Gagal menerapkan X-Banner default: ' + (error.message || error), 'error');
    } finally {
      if (resetBtn) { resetBtn.disabled = false; resetBtn.textContent = 'Aktifkan X-Banner Default'; }
    }
  }
}

// Export for global use
window.SplashView = SplashView;

// Global render function for the router
window.renderSplash = function (api, container) {
  const view = new SplashView(api);
  view.render(container);
};