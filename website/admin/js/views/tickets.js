// =============================================
// SIPELOR BEDAS — Manajemen Tiket 3D Stadion SJH
// Atur event Pertandingan & Konser + kuota per zona
// =============================================

let _ticketEvents = [];
let _ticketEditId = null;

const DEFAULT_MATCH_ZONES = [
  { zone_id: 'barat', label: 'Barat VIP', price: 150000, quota: 5000, disability_quota: 60, has_blocks: true, color_hex: '#e11d48' },
  { zone_id: 'timur', label: 'Timur', price: 85000, quota: 8000, disability_quota: 0, has_blocks: true, color_hex: '#10b981' },
  { zone_id: 'utara', label: 'Utara', price: 60000, quota: 7000, disability_quota: 0, has_blocks: false, color_hex: '#3b82f6' },
  { zone_id: 'selatan', label: 'Selatan', price: 60000, quota: 7000, disability_quota: 0, has_blocks: false, color_hex: '#8b5cf6' }
];

const DEFAULT_CONCERT_ZONES = [
  { zone_id: 'fest1', label: 'Festival 1', price: 350000, quota: 2500, disability_quota: 0, has_blocks: false, color_hex: '#ec4899' },
  { zone_id: 'fest2', label: 'Festival 2', price: 220000, quota: 3500, disability_quota: 0, has_blocks: false, color_hex: '#f59e0b' },
  { zone_id: 'barat', label: 'Barat', price: 280000, quota: 7000, disability_quota: 0, has_blocks: false, color_hex: '#e11d48' },
  { zone_id: 'timur', label: 'Timur', price: 280000, quota: 7000, disability_quota: 0, has_blocks: false, color_hex: '#10b981' },
  { zone_id: 'selatan', label: 'Selatan', price: 180000, quota: 7000, disability_quota: 0, has_blocks: false, color_hex: '#8b5cf6' }
];

async function renderTickets(api, container) {
  window._ticketsAPI = api;
  container.innerHTML = `
    <div class="page-header">
      <div class="page-header-left">
        <div class="page-title">🎟️ Tiket Stadion 3D (SJH)</div>
        <div class="page-subtitle">Atur jadwal Pertandingan & Konser beserta kuota kursi/tiket tiap tribun dari Admin.</div>
      </div>
      <button class="btn btn-gradient" onclick="openTicketEventModal()">
        + Buat Event Tiket
      </button>
    </div>

    <div class="card">
      <div id="ticket-events-list">
        <div class="page-loader"><span class="spinner"></span></div>
      </div>
    </div>

    <!-- Modal Tambah/Edit Event Tiket -->
    <div id="ticket-modal" class="modal-overlay" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.6);z-index:999;align-items:center;justify-content:center;padding:16px;">
      <div class="card" style="width:100%;max-width:680px;max-height:90vh;overflow-y:auto;padding:22px;">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:16px;">
          <h3 id="ticket-modal-title" style="margin:0;">Buat Event Tiket SJH</h3>
          <button class="btn" onclick="closeTicketEventModal()">✕</button>
        </div>

        <div class="form-group">
          <label class="form-label">Judul Pertandingan / Konser</label>
          <input id="tkt-title" class="form-control" placeholder="Contoh: Big Match Kab. Bandung vs ..." />
        </div>

        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Tipe Layout 3D</label>
            <select id="tkt-mode" class="form-control" onchange="onTicketModeChange()">
              <option value="match">Pertandingan (Barat/Timur Blok, Utara/Selatan Tanpa Blok)</option>
              <option value="concert">Konser (Festival 1/2 + Tribun, Tanpa Titik Kursi)</option>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label">Tanggal & Jam</label>
            <input id="tkt-date" type="datetime-local" class="form-control" />
          </div>
        </div>

        <div class="form-group">
          <label class="form-label">Deskripsi Singkat</label>
          <input id="tkt-desc" class="form-control" placeholder="Informasi gate masuk / ketentuan penonton" />
        </div>

        <div style="margin:14px 0 8px;font-weight:700;font-size:13px;">Kuota & Harga per Zona (Total akan tampil di 3D User)</div>
        <div id="tkt-zones-editor" style="display:grid;gap:10px;"></div>

        <div style="display:flex;justify-content:flex-end;gap:10px;margin-top:18px;">
          <button class="btn" onclick="closeTicketEventModal()">Batal</button>
          <button class="btn btn-gradient" onclick="saveTicketEvent()">Simpan Event Tiket</button>
        </div>
      </div>
    </div>
  `;

  await loadTicketEvents();
}

async function loadTicketEvents() {
  const el = document.getElementById('ticket-events-list');
  const db = window._ticketsAPI?.db;
  if (!db) {
    el.innerHTML = '<p style="padding:16px;color:var(--text-muted);">Koneksi Supabase tidak tersedia.</p>';
    return;
  }

  try {
    const { data, error } = await db
      .from('ticket_events')
      .select('*, ticket_zones(*)')
      .order('event_date', { ascending: true });

    if (error) throw error;
    _ticketEvents = data || [];
    if (!_ticketEvents.length) {
      el.innerHTML = '<div style="padding:28px;text-align:center;color:var(--text-muted);">Belum ada event tiket. Klik <strong>+ Buat Event Tiket</strong> untuk menambahkan.</div>';
      return;
    }

    el.innerHTML = _ticketEvents.map(ev => {
      const zones = ev.ticket_zones || [];
      const totalQuota = zones.reduce((s, z) => s + (z.quota || 0), 0);
      const totalSold = zones.reduce((s, z) => s + (z.sold || 0), 0);
      const modeLabel = ev.mode === 'concert' ? 'Konser' : 'Pertandingan';
      return `
        <div style="padding:14px 16px;border-bottom:1px solid var(--border);display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:12px;">
          <div>
            <div style="font-weight:700;font-size:15px;">${ev.title}</div>
            <div style="font-size:12px;color:var(--text-muted);margin-top:3px;">
              ${modeLabel} • ${new Date(ev.event_date).toLocaleString('id-ID')} • Terjual ${totalSold.toLocaleString('id-ID')} / ${totalQuota.toLocaleString('id-ID')}
            </div>
          </div>
          <div style="display:flex;gap:8px;">
            <button class="btn" onclick="openTicketEventModal('${ev.id}')">Edit Kuota</button>
            <button class="btn" style="color:var(--danger);" onclick="deleteTicketEvent('${ev.id}')">Hapus</button>
          </div>
        </div>
      `;
    }).join('');
  } catch (e) {
    el.innerHTML = `<div style="padding:16px;color:var(--danger);">Gagal memuat data (pastikan SQL CREATE_TICKET_STADIUM_TABLES.sql sudah dijalankan): ${e.message}</div>`;
  }
}

function openTicketEventModal(editId = null) {
  _ticketEditId = editId;
  const modal = document.getElementById('ticket-modal');
  modal.style.display = 'flex';

  if (editId) {
    const ev = _ticketEvents.find(x => x.id === editId);
    document.getElementById('ticket-modal-title').textContent = 'Edit Event & Kuota Tiket';
    document.getElementById('tkt-title').value = ev.title || '';
    document.getElementById('tkt-mode').value = ev.mode || 'match';
    document.getElementById('tkt-date').value = (ev.event_date || '').slice(0, 16);
    document.getElementById('tkt-desc').value = ev.description || '';
    renderZoneEditor(ev.ticket_zones || []);
  } else {
    document.getElementById('ticket-modal-title').textContent = 'Buat Event Tiket SJH';
    document.getElementById('tkt-title').value = '';
    document.getElementById('tkt-mode').value = 'match';
    document.getElementById('tkt-date').value = '';
    document.getElementById('tkt-desc').value = '';
    renderZoneEditor(DEFAULT_MATCH_ZONES);
  }
}

function closeTicketEventModal() {
  document.getElementById('ticket-modal').style.display = 'none';
}

function onTicketModeChange() {
  const mode = document.getElementById('tkt-mode').value;
  renderZoneEditor(mode === 'concert' ? DEFAULT_CONCERT_ZONES : DEFAULT_MATCH_ZONES);
}

function renderZoneEditor(zones) {
  const mode = document.getElementById('tkt-mode').value;
  const wrap = document.getElementById('tkt-zones-editor');
  wrap.innerHTML = zones.map((z, idx) => `
    <div data-zone-idx="${idx}" data-zone-id="${z.zone_id}" data-has-blocks="${z.has_blocks}" data-color="${z.color_hex}"
         style="display:grid;grid-template-columns:1.2fr 1fr 1fr ${mode === 'match' && z.zone_id === 'barat' ? '1fr' : ''};gap:8px;align-items:center;padding:10px;border:1px solid var(--border);border-radius:10px;">
      <input class="form-control z-label" value="${z.label}" />
      <input type="number" class="form-control z-quota" value="${z.quota}" placeholder="Kuota" />
      <input type="number" class="form-control z-price" value="${z.price}" placeholder="Harga (Rp)" />
      ${mode === 'match' && z.zone_id === 'barat'
        ? `<input type="number" class="form-control z-dis" value="${z.disability_quota || 0}" placeholder="♿ Disabilitas" />`
        : ''}
    </div>
  `).join('');
}

async function saveTicketEvent() {
  const db = window._ticketsAPI?.db;
  if (!db) return;
  const title = document.getElementById('tkt-title').value.trim();
  const mode = document.getElementById('tkt-mode').value;
  const dateVal = document.getElementById('tkt-date').value;
  const desc = document.getElementById('tkt-desc').value.trim();
  if (!title || !dateVal) {
    alert('Judul dan tanggal wajib diisi.');
    return;
  }

  const eventPayload = {
    title,
    mode,
    event_date: new Date(dateVal).toISOString(),
    description: desc,
    is_active: true
  };

  let eventId = _ticketEditId;
  if (eventId) {
    await db.from('ticket_events').update(eventPayload).eq('id', eventId);
  } else {
    const { data, error } = await db.from('ticket_events').insert(eventPayload).select('id').single();
    if (error) { alert(error.message); return; }
    eventId = data.id;
  }

  const rows = [...document.querySelectorAll('#tkt-zones-editor > div')].map(el => ({
    event_id: eventId,
    zone_id: el.dataset.zoneId,
    label: el.querySelector('.z-label').value.trim(),
    quota: parseInt(el.querySelector('.z-quota').value || '0', 10),
    price: parseInt(el.querySelector('.z-price').value || '0', 10),
    disability_quota: parseInt(el.querySelector('.z-dis')?.value || '0', 10),
    has_blocks: el.dataset.hasBlocks === 'true',
    color_hex: el.dataset.color
  }));

  await db.from('ticket_zones').upsert(rows, { onConflict: 'event_id,zone_id' });
  closeTicketEventModal();
  await loadTicketEvents();
}

async function deleteTicketEvent(id) {
  const db = window._ticketsAPI?.db;
  if (!db || !confirm('Hapus event tiket ini?')) return;
  await db.from('ticket_events').delete().eq('id', id);
  await loadTicketEvents();
}
