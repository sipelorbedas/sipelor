// ─────────────────────────────────────────────────────
// DASHBOARD VIEW
// ─────────────────────────────────────────────────────

async function renderDashboard(api, container) {
  container.innerHTML = `<div class="page-loader"><span class="spinner spinner-lg"></span><span>Memuat dashboard...</span></div>`;

  const [stats, recent, monthly, byStatus, annualMonthly, annualTarget, manualRevenue] = await Promise.all([
    api.getDashboardStats(),
    api.getRecentBookings(7),
    api.getMonthlyRevenue(7),
    api.getBookingsByStatus(),
    api.getAnnualRevenue(),
    api.getAnnualTarget(),
    api.getManualRevenue(),
  ]);

  const bookingsTotal = annualMonthly.reduce((s, m) => s + m.revenue, 0);
  const annualTotal   = bookingsTotal + manualRevenue;
  const annualPct     = annualTarget > 0 ? Math.min((annualTotal / annualTarget) * 100, 100) : 0;

  // Store for edit/save callbacks
  window._api           = api;
  window._bookingsTotal = bookingsTotal;

  const pendingBadge = stats.pendingPayments > 0
    ? `<span class="badge" style="background:#F5C518;color:#0A2550;font-weight:800;font-size:11.5px;padding:6px 12px;">${stats.pendingPayments} Menunggu Verifikasi</span>` : '';

  container.innerHTML = `
  <div class="dash-hero-banner">
    <div>
      <div style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:0.08em;color:#F5C518;margin-bottom:4px;">Panel Administrasi · DISPORA Kab. Bandung</div>
      <div style="font-size:22px;font-weight:800;line-height:1.2;">Dashboard SIPELOR BEDAS</div>
      <div style="font-size:13px;color:rgba(255,255,255,0.82);margin-top:4px;">Selamat datang kembali! Pantau pemesanan lapangan, pendapatan, dan tiket 3D secara real-time.</div>
    </div>
    <div class="flex gap-2 items-center" style="position:relative;z-index:1;">
      ${pendingBadge}
      <button class="btn btn-sm" style="background:#F5C518;color:#0A2550;font-weight:800;border-radius:10px;padding:9px 14px;" onclick="navigate('bookings')">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 5v14M5 12l7 7 7-7"/></svg>
        Lihat Semua Pemesanan
      </button>
    </div>
  </div>

  <!-- Stat Cards -->
  <div class="stats-grid">
    ${statCard('<svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/><path d="M9 12h6M9 16h4"/></svg>', 'Total Pemesanan', stats.totalBookings.toLocaleString('id-ID'), 'blue',
        '<svg width="12" height="12" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M18 15l-6-6-6 6"/></svg> +12 bulan ini', 'up')}
    ${statCard('<svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24"><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 12h.01M18 12h.01"/></svg>', 'Pendapatan Bulan ini', fmtRp(stats.totalRevenue), 'green',
        '<svg width="12" height="12" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M18 15l-6-6-6 6"/></svg> +8.5% vs bulan lalu', 'up')}
    ${statCard('<svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M3 10.5C3 8.5 7 7 12 7s9 1.5 9 3.5v6c0 1.8-4 3.5-9 3.5s-9-1.7-9-3.5v-6z"/><path d="M3 10.5c0 1.9 4 3.5 9 3.5s9-1.6 9-3.5"/></svg>', 'Total Lapangan', stats.totalFields.toString(), 'orange',
        `<span style="color:var(--text-muted)">Aktif & tersedia</span>`, 'neutral')}
    ${statCard('<svg width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg>', 'Total Pengguna', stats.totalUsers.toLocaleString('id-ID'), 'purple',
        '<svg width="12" height="12" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24"><path d="M18 15l-6-6-6 6"/></svg> +23 minggu ini', 'up')}
  </div>

  <!-- Annual Revenue + Target Cards -->
  <div class="grid-2" style="margin-bottom:20px;">
    ${annualRevenueCard(annualMonthly, bookingsTotal)}
    ${annualTargetCard(bookingsTotal, manualRevenue, annualTarget, annualPct)}
  </div>

  <!-- Charts + Recent -->
  <div class="grid-2" style="margin-bottom:20px;">
    <div class="card col-span-2" style="min-width:0;">
      <div class="card-header">
        <div>
          <div class="card-title">Grafik Pendapatan</div>
          <div class="card-subtitle">7 bulan terakhir</div>
        </div>
        <div class="flex gap-2">
          <button class="btn btn-outline btn-sm" id="chart-toggle-revenue" onclick="toggleChartView('revenue')">Revenue</button>
          <button class="btn btn-outline btn-sm" id="chart-toggle-bookings" onclick="toggleChartView('bookings')">Pemesanan</button>
        </div>
      </div>
      <div class="card-body">
        <div class="chart-container">
          <canvas id="chart-revenue"></canvas>
        </div>
      </div>
    </div>
  </div>

  <div class="grid-2">
    <!-- Recent Bookings -->
    <div class="card">
      <div class="card-header">
        <div>
          <div class="card-title">Pemesanan Terbaru</div>
          <div class="card-subtitle">Perlu tindakan segera</div>
        </div>
        <button class="btn btn-ghost btn-sm" onclick="navigate('bookings')">Lihat semua →</button>
      </div>
      <div class="card-body" style="padding:0;">
        <ul class="recent-list" style="padding:0 18px;">
          ${recent.map(b => {
            const displayName = b.user_name || b.booking_id || 'Pengguna';
            const avatarChar  = displayName[0].toUpperCase();
            return `
          <li class="recent-item">
            <div class="recent-avatar">${avatarChar}</div>
            <div class="recent-info">
              <div class="recent-name">${displayName}</div>
              <div class="recent-meta">${b.fields?.venue_name || '—'} · ${fmtDate(b.booking_date)}</div>
            </div>
            <div style="display:flex;flex-direction:column;align-items:flex-end;gap:4px;">
              <div class="recent-amount">${fmtRp(b.total_amount)}</div>
              ${bookingStatusBadge(b.status)}
            </div>
          </li>`;
          }).join('')}
        </ul>
      </div>
    </div>

    <!-- Status + Quick actions -->
    <div style="display:flex;flex-direction:column;gap:18px;">
      <!-- Booking Status Pie -->
      <div class="card" style="flex:1;">
        <div class="card-header">
          <div class="card-title">Status Pemesanan</div>
        </div>
        <div class="card-body" style="display:flex;align-items:center;gap:20px;">
          <div class="chart-container sm" style="width:160px;flex-shrink:0;">
            <canvas id="chart-status"></canvas>
          </div>
          <div style="flex:1;">
            ${legendItem('Dikonfirmasi', byStatus.confirmed, 'var(--success)')}
            ${legendItem('Selesai',      byStatus.completed, 'var(--info)')}
            ${legendItem('Menunggu',     byStatus.pending,   'var(--warning)')}
            ${legendItem('Dibatalkan',   byStatus.cancelled, 'var(--danger)')}
          </div>
        </div>
      </div>

      <!-- Quick Actions -->
      <div class="card">
        <div class="card-header">
          <div class="card-title">Aksi Cepat</div>
        </div>
        <div class="card-body" style="display:grid;grid-template-columns:1fr 1fr;gap:10px;">
          ${quickAction('<svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" viewBox="0 0 24 24"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/></svg>','Kelola Pemesanan','bookings','btn-primary')}
          ${quickAction('<svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>','Tambah Lapangan','fields','btn-success')}
          ${quickAction('<svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" viewBox="0 0 24 24"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>','Kelola Staff','staff','btn-outline')}
          ${quickAction('<svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" viewBox="0 0 24 24"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>','Laporan Analitik','analytics','btn-outline')}
          ${quickAction('<svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" viewBox="0 0 24 24"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>','Moderasi Review','reviews','btn-outline')}
          ${quickAction('<svg width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.9" viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>','Audit Log','audit','btn-outline')}
        </div>
      </div>
    </div>
  </div>`;

  // ── Draw Charts ─────────────────────────────────────
  window._monthlyData = monthly;
  window._chartMode   = 'revenue';
  drawRevenueChart(monthly, 'revenue');

  // Pie chart — status
  const pie = document.getElementById('chart-status');
  if (pie && window.Chart) {
    const total = Object.values(byStatus).reduce((a, b) => a + b, 0) || 1;
    new Chart(pie, {
      type: 'doughnut',
      data: {
        labels: ['Dikonfirmasi','Selesai','Menunggu','Dibatalkan'],
        datasets: [{
          data: [byStatus.confirmed, byStatus.completed, byStatus.pending, byStatus.cancelled],
          backgroundColor: ['#10B981','#3B82F6','#F59E0B','#EF4444'],
          borderWidth: 0,
          hoverOffset: 6,
        }],
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        cutout: '70%',
        plugins: { legend: { display: false }, tooltip: { callbacks: {
          label: ctx => ` ${ctx.label}: ${ctx.parsed} (${Math.round(ctx.parsed/total*100)}%)`
        }}},
      },
    });
  }
}

function drawRevenueChart(data, mode) {
  const ctx = document.getElementById('chart-revenue');
  if (!ctx || !window.Chart) return;
  if (window._revenueChart) { window._revenueChart.destroy(); }

  const isRevenue = mode === 'revenue';
  const label  = isRevenue ? 'Pendapatan (Rp)' : 'Jumlah Pemesanan';
  const values = data.map(d => isRevenue ? d.revenue : d.bookings);
  const grad   = ctx.getContext('2d').createLinearGradient(0, 0, 0, 300);
  grad.addColorStop(0, 'rgba(21, 101, 216, 0.85)');
  grad.addColorStop(0.6, 'rgba(14, 165, 233, 0.55)');
  grad.addColorStop(1, 'rgba(16, 185, 129, 0.25)');

  window._revenueChart = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: data.map(d => d.month),
      datasets: [{
        label,
        data: values,
        backgroundColor: isRevenue ? grad : 'rgba(245, 158, 11, 0.82)',
        borderColor:     isRevenue ? '#1565D8' : '#D97706',
        borderWidth: 2,
        borderRadius: 8,
        borderSkipped: false,
      }],
    },
    options: {
      responsive: true, maintainAspectRatio: false,
      plugins: { legend: { display: false }, tooltip: { callbacks: {
        label: ctx => isRevenue ? ` ${fmtRp(ctx.parsed.y)}` : ` ${ctx.parsed.y} pemesanan`
      }}},
      scales: {
        x: { grid: { display: false }, border: { display: false } },
        y: {
          beginAtZero: true, border: { display: false },
          grid: { color: '#F0F2F8' },
          ticks: { callback: v => isRevenue ? `Rp${(v/1000).toFixed(0)}k` : v },
        },
      },
    },
  });
}

window.toggleChartView = function(mode) {
  window._chartMode = mode;
  drawRevenueChart(window._monthlyData, mode);
  document.getElementById('chart-toggle-revenue')?.classList.toggle('btn-primary', mode === 'revenue');
  document.getElementById('chart-toggle-revenue')?.classList.toggle('btn-outline', mode !== 'revenue');
  document.getElementById('chart-toggle-bookings')?.classList.toggle('btn-primary', mode === 'bookings');
  document.getElementById('chart-toggle-bookings')?.classList.toggle('btn-outline', mode !== 'bookings');
};

// ── Helpers ──────────────────────────────────────────
function statCard(icon, label, value, color, changeHtml, dir) {
  return `
  <div class="stat-card">
    <div class="stat-icon ${color}">${icon}</div>
    <div class="stat-info">
      <div class="stat-label">${label}</div>
      <div class="stat-value">${value}</div>
      <div class="stat-change ${dir}">${changeHtml}</div>
    </div>
  </div>`;
}

function legendItem(label, count, color) {
  return `
  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;">
    <div style="display:flex;align-items:center;gap:8px;font-size:13px;">
      <span style="width:10px;height:10px;border-radius:50%;background:${color};flex-shrink:0;display:inline-block;"></span>
      ${label}
    </div>
    <span style="font-weight:700;font-size:13px;">${count}</span>
  </div>`;
}

function quickAction(icon, label, view, btnClass) {
  return `<button class="btn ${btnClass} btn-sm" style="flex-direction:column;gap:6px;padding:14px 8px;height:auto;" onclick="navigate('${view}')">
    <span style="font-size:20px;">${icon}</span>
    <span style="font-size:11px;font-weight:600;">${label}</span>
  </button>`;
}

// ── Annual Revenue Card ───────────────────────────────────
function annualRevenueCard(monthlyData, total) {
  const year     = new Date().getFullYear();
  const nowMonth = new Date().getMonth(); // 0-based
  const maxRev   = Math.max(...monthlyData.map(m => m.revenue), 1);
  const hasMons  = monthlyData.filter(m => m.revenue > 0);
  const avgRev   = hasMons.length > 0
    ? Math.round(hasMons.reduce((s, m) => s + m.revenue, 0) / hasMons.length) : 0;
  const bestMonth = monthlyData.reduce((b, m) => m.revenue > b.revenue ? m : b, monthlyData[0]);

  const bars = monthlyData.map((m, i) => {
    const h       = Math.max(Math.round((m.revenue / maxRev) * 56), m.revenue > 0 ? 3 : 0);
    const cls     = i === nowMonth ? ' current' : i > nowMonth ? ' future' : '';
    const lblCls  = i === nowMonth ? ' current' : '';
    return `<div class="mbar-col" title="${m.month}: ${fmtRp(m.revenue)}">
      <div class="mbar-outer"><div class="mbar-fill${cls}" style="height:${h}px;"></div></div>
      <div class="mbar-lbl${lblCls}">${m.month.slice(0, 3)}</div>
    </div>`;
  }).join('');

  return `
  <div class="card">
    <div class="card-header" style="background:linear-gradient(135deg,rgba(16,185,129,0.06) 0%,transparent 100%);">
      <div>
        <div class="card-title" style="display:flex;align-items:center;gap:8px;">
          <svg width="18" height="18" fill="none" stroke="var(--success)" stroke-width="2" viewBox="0 0 24 24"><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/></svg>
          Total Pendapatan ${year}
        </div>
        <div class="card-subtitle">Akumulasi pendapatan terverifikasi tahun ini</div>
      </div>
      <span class="badge badge-success" style="font-size:12px;">${year}</span>
    </div>
    <div class="card-body">
      <div style="font-size:28px;font-weight:800;color:var(--success);margin-bottom:6px;">${fmtRp(total)}</div>
      <div style="display:flex;gap:20px;flex-wrap:wrap;margin-bottom:16px;">
        <div>
          <div style="font-size:10px;font-weight:700;color:var(--text-muted);text-transform:uppercase;letter-spacing:.4px;">Rata-rata / Bln</div>
          <div style="font-size:13px;font-weight:700;color:var(--text-primary);">${fmtRp(avgRev)}</div>
        </div>
        ${bestMonth.revenue > 0 ? `<div>
          <div style="font-size:10px;font-weight:700;color:var(--text-muted);text-transform:uppercase;letter-spacing:.4px;">Bulan Terbaik</div>
          <div style="font-size:13px;font-weight:700;color:var(--text-primary);">${bestMonth.month} · ${fmtRp(bestMonth.revenue)}</div>
        </div>` : ''}
        <div>
          <div style="font-size:10px;font-weight:700;color:var(--text-muted);text-transform:uppercase;letter-spacing:.4px;">Bulan Tercatat</div>
          <div style="font-size:13px;font-weight:700;color:var(--text-primary);">${hasMons.length} / 12</div>
        </div>
      </div>
      <div class="monthly-bars-wrap">${bars}</div>
    </div>
  </div>`;
}

// ── Annual Target Card ────────────────────────────────────
function annualTargetCard(bookingsTotal, manualRevenue, target, pct) {
  const year          = new Date().getFullYear();
  const total         = bookingsTotal + manualRevenue;
  const remaining     = Math.max(0, target - total);
  const pctColor      = pct >= 100 ? 'var(--success)' : pct >= 75 ? 'var(--info)' : pct >= 50 ? 'var(--warning)' : 'var(--danger)';
  const pctBadgeCls   = pct >= 100 ? 'badge-success' : pct >= 75 ? 'badge-info' : pct >= 50 ? 'badge-warning' : 'badge-danger';
  const pctDisplay    = pct.toFixed(1);

  return `
  <div class="card" id="target-card">
    <div class="card-header">
      <div>
        <div class="card-title" style="display:flex;align-items:center;gap:8px;">
          <svg width="18" height="18" fill="none" stroke="var(--primary)" stroke-width="2" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1.5" fill="var(--primary)"/></svg>
          Target Pendapatan Tahunan
        </div>
        <div class="card-subtitle">Target tahun ${year} · Dapat diedit</div>
      </div>
      <button class="btn btn-outline btn-sm" onclick="window.editAnnualTarget()" id="target-edit-btn">
        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
        Edit
      </button>
    </div>
    <div class="card-body">
      <!-- Display mode -->
      <div id="target-display-mode">
        <div style="display:flex;align-items:center;gap:10px;margin-bottom:14px;">
          <div id="target-amount-display" style="font-size:26px;font-weight:800;color:var(--text-primary);">${fmtRp(target)}</div>
          <span class="badge ${pctBadgeCls}" id="target-pct-badge" style="font-size:13px;padding:5px 12px;">${pctDisplay}%</span>
        </div>
        <div style="margin-bottom:12px;">
          <div style="display:flex;justify-content:space-between;font-size:12px;font-weight:600;color:var(--text-secondary);margin-bottom:6px;">
            <span>Pencapaian (Sistem + Manual)</span>
            <span id="target-progress-label">${fmtRp(total)} dari ${fmtRp(target)}</span>
          </div>
          <div class="target-progress-track">
            <div class="target-progress-fill" id="target-progress-fill" style="width:${Math.min(pct,100)}%;background:${pctColor};"></div>
          </div>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;font-size:12.5px;">
          <span style="color:var(--text-secondary);">
            ${pct >= 100
              ? '<span style="color:var(--success);font-weight:700;">🎉 Target Tercapai!</span>'
              : `Sisa: <strong id="target-remaining">${fmtRp(remaining)}</strong>`}
          </span>
          <span style="color:var(--text-muted);font-size:11px;">💾 Tersinkronisasi cloud</span>
        </div>
      </div>
      <!-- Edit mode -->
      <div id="target-edit-mode" style="display:none;">
        <div class="form-group" style="margin-bottom:12px;">
          <div class="form-label" style="margin-bottom:6px;font-weight:600;">Nominal Target Pendapatan (Rp)</div>
          <input type="number" id="target-input" class="form-control"
            placeholder="Contoh: 120000000" value="${target}"
            style="font-size:16px;font-weight:700;">
        </div>
        <div class="form-group" style="margin-bottom:12px;">
          <div class="form-label" style="margin-bottom:6px;font-weight:600;">Pemasukan Manual Tambahan (Rp)</div>
          <input type="number" id="manual-revenue-input" class="form-control"
            placeholder="Contoh: 15000000" value="${manualRevenue}"
            style="font-size:16px;font-weight:700;">
          <div style="font-size:11.5px;color:var(--text-muted);margin-top:4px;">Masukkan nominal pendapatan di luar sistem (misal: sebelum aplikasi digunakan).</div>
        </div>
        <div style="font-size:11.5px;color:var(--text-muted);margin-bottom:14px;">Target disimpan di database dan tersinkronisasi untuk semua perangkat admin.</div>
        <div style="display:flex;gap:10px;">
          <button class="btn btn-success btn-sm" onclick="window.saveAnnualTarget()">
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M20 6L9 17l-5-5"/></svg>
            <span class="btn-text">Simpan Target</span>
          </button>
          <button class="btn btn-outline btn-sm" onclick="window.cancelEditTarget()">Batal</button>
        </div>
      </div>
    </div>
  </div>`;
}

// ── Target edit / save / cancel ───────────────────────────
window.editAnnualTarget = function() {
  document.getElementById('target-display-mode').style.display = 'none';
  document.getElementById('target-edit-mode').style.display   = 'block';
  document.getElementById('target-edit-btn').style.display    = 'none';
  const inp = document.getElementById('target-input');
  if (inp) { inp.focus(); inp.select(); }
};

window.cancelEditTarget = function() {
  document.getElementById('target-display-mode').style.display = 'block';
  document.getElementById('target-edit-mode').style.display   = 'none';
  document.getElementById('target-edit-btn').style.display    = '';
};

window.saveAnnualTarget = async function() {
  const rawTarget = document.getElementById('target-input')?.value || '';
  const amountTarget = parseInt(String(rawTarget).replace(/\D/g, ''), 10);
  if (!amountTarget || amountTarget <= 0) {
    document.getElementById('target-input')?.classList.add('error');
    return;
  }
  document.getElementById('target-input')?.classList.remove('error');

  const rawManual = document.getElementById('manual-revenue-input')?.value || '0';
  const amountManual = parseInt(String(rawManual).replace(/\D/g, ''), 10) || 0;
  if (amountManual < 0) {
    document.getElementById('manual-revenue-input')?.classList.add('error');
    return;
  }
  document.getElementById('manual-revenue-input')?.classList.remove('error');

  const btn = document.querySelector('#target-edit-mode .btn-success');
  const btnText = btn?.querySelector('.btn-text');
  if (btn) btn.disabled = true;
  if (btnText) btnText.textContent = 'Menyimpan...';

  try {
    if (window._api) {
      await Promise.all([
        window._api.setAnnualTarget(amountTarget),
        window._api.setManualRevenue(amountManual)
      ]);
    }
  } catch (e) {
    console.error('[SIPELOR] Gagal menyimpan data:', e);
    window.showToast('Gagal menyimpan data ke database ❌', 'error');
    if (btn) btn.disabled = false;
    if (btnText) btnText.textContent = 'Simpan Target';
    return;
  }

  // Update cached manual revenue
  window._manualRevenue = amountManual;

  const bookingsTotal = window._bookingsTotal || 0;
  const total         = bookingsTotal + amountManual;
  const pct           = Math.min((total / amountTarget) * 100, 100);
  const rem           = Math.max(0, amountTarget - total);
  const pctColor      = pct >= 100 ? 'var(--success)' : pct >= 75 ? 'var(--info)' : pct >= 50 ? 'var(--warning)' : 'var(--danger)';
  const pctBadgeCls   = pct >= 100 ? 'badge-success' : pct >= 75 ? 'badge-info' : pct >= 50 ? 'badge-warning' : 'badge-danger';

  const amtEl  = document.getElementById('target-amount-display');
  const lblEl  = document.getElementById('target-progress-label');
  const fill   = document.getElementById('target-progress-fill');
  const badge  = document.getElementById('target-pct-badge');
  const remEl  = document.getElementById('target-remaining');

  if (amtEl)  amtEl.textContent  = fmtRp(amountTarget);
  if (lblEl)  lblEl.textContent  = `${fmtRp(total)} dari ${fmtRp(amountTarget)}`;
  if (fill)  { fill.style.width = `${pct}%`; fill.style.background = pctColor; }
  if (badge) { badge.textContent = `${pct.toFixed(1)}%`; badge.className = `badge ${pctBadgeCls}`; badge.style.cssText = 'font-size:13px;padding:5px 12px;'; }
  if (remEl)  remEl.textContent  = fmtRp(rem);

  if (btn) btn.disabled = false;
  if (btnText) btnText.textContent = 'Simpan Target';

  window.cancelEditTarget();
  window.showToast('Target dan pemasukan manual berhasil disimpan! 🎯', 'success');
};
