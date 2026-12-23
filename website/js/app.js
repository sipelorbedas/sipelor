// ============================================================================
// SIPELOR BEDAS — Shared Supabase Client, Navbar, Footer, Auth & Scroll Reveal
// ============================================================================

const SIPELOR_CONFIG = {
  SUPABASE_URL: 'https://gbhprmibbcqfwjgrkfzq.supabase.co',
  SUPABASE_ANON_KEY: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdiaHBybWliYmNxZndqZ3JrZnpxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg5MDgwNTcsImV4cCI6MjA4NDQ4NDA1N30.vMuV0A4NEC5IhA34TrVmJGBtB4UerOt2Dk8fe4uxwrY'
};

const sb = window.supabase.createClient(
  SIPELOR_CONFIG.SUPABASE_URL,
  SIPELOR_CONFIG.SUPABASE_ANON_KEY
);

function formatRupiah(num) {
  return 'Rp ' + Number(num || 0).toLocaleString('id-ID');
}

function formatTanggalID(dateStr) {
  if (!dateStr) return '-';
  const d = new Date(dateStr);
  return d.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' });
}

function escapeHtml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

const FALLBACK_FIELDS = [
  { id: 'demo-1', venue_id: 'demo-1', venue_name: 'Stadion Utama Si Jalak Harupat', venue_type: 'Sepak Bola', area: 'Lapangan Utama Standar Internasional', price_per_hour: 750000, image_url: 'images/stadium_jalak_harupat.jpg', status: 'available' },
  { id: 'demo-2', venue_id: 'demo-2', venue_name: 'Lapangan Latihan 1', venue_type: 'Sepak Bola', area: 'Kawasan Latihan SJH', price_per_hour: 300000, image_url: 'images/stadium_jalak_harupat.jpg', status: 'available' },
  { id: 'demo-3', venue_id: 'demo-3', venue_name: 'Lapangan Latihan 2', venue_type: 'Sepak Bola', area: 'Kawasan Latihan SJH', price_per_hour: 300000, image_url: 'images/stadium_jalak_harupat.jpg', status: 'available' },
  { id: 'demo-4', venue_id: 'demo-4', venue_name: 'Lapangan Mini Soccer', venue_type: 'Mini Soccer', area: 'Arena Mini Serbaguna SJH', price_per_hour: 200000, image_url: 'images/stadium_jalak_harupat.jpg', status: 'available' }
];

async function fetchActiveFields() {
  try {
    const { data, error } = await sb
      .from('fields')
      .select('*')
      .order('price_per_hour', { ascending: false });
    if (error || !data || !data.length) return FALLBACK_FIELDS;
    return data;
  } catch {
    return FALLBACK_FIELDS;
  }
}

async function getCurrentUser() {
  const { data } = await sb.auth.getUser();
  return data?.user || null;
}

function initScrollReveal() {
  const els = document.querySelectorAll('.reveal');
  if (!('IntersectionObserver' in window)) {
    els.forEach(el => el.classList.add('visible'));
    return;
  }
  const io = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        entry.target.classList.add('visible');
        io.unobserve(entry.target);
      }
    });
  }, { threshold: 0.1 });
  els.forEach(el => io.observe(el));
}

function renderSiteChrome(activePage) {
  const nav = document.getElementById('site-navbar');
  const footer = document.getElementById('site-footer');

  const links = [
    { id: 'home', label: 'Beranda', href: 'index.html' },
    { id: 'venue', label: 'Venue & Tarif', href: 'index.html#venue' },
    { id: 'booking', label: 'Jadwal & Sewa', href: 'booking.html' },
    { id: 'pesanan', label: 'Cek E-Tiket', href: 'pesanan.html' }
  ];

  if (nav) {
    const deskLinks = links.map(l => {
      const cls = l.id === activePage
        ? 'px-4 py-2 rounded-full bg-[#0A2550] text-white font-bold shadow-xs'
        : 'px-3.5 py-2 rounded-full text-slate-700 hover:text-[#1565D8] hover:bg-blue-50/70 font-semibold transition';
      return `<a href="${l.href}" class="${cls} text-xs xl:text-sm">${l.label}</a>`;
    }).join('');

    const mobLinks = links.map(l => {
      const cls = l.id === activePage
        ? 'bg-[#1565D8] text-white font-bold'
        : 'text-blue-100 hover:bg-white/10 font-medium';
      return `<a href="${l.href}" onclick="toggleMobileNav(false)" class="block px-4 py-3 rounded-xl text-sm ${cls}">${l.label}</a>`;
    }).join('');

    nav.innerHTML = `
      <header class="sticky top-0 z-40 bg-white/92 backdrop-blur-md border-b border-slate-200/80 shadow-xs">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 h-[72px] flex items-center justify-between gap-4">
          <a href="index.html" class="flex items-center gap-3 shrink-0">
            <img src="images/sipelor.png" alt="DISPORA" class="w-10 h-10 object-contain rounded-lg" />
            <div class="leading-tight">
              <div class="text-sm font-extrabold text-[#0A2550] tracking-tight">SIPELOR BEDAS</div>
              <div class="text-[11px] text-slate-500 font-medium">Si Jalak Harupat • DISPORA</div>
            </div>
          </a>

          <nav class="hidden lg:flex items-center gap-1">${deskLinks}</nav>

          <div class="flex items-center gap-2.5">
            <button id="nav-auth-btn" onclick="openAuthModal()"
                    class="btn-press px-4 py-2 rounded-full bg-gradient-to-r from-[#1565D8] to-[#0A2550] text-white text-xs sm:text-sm font-bold shadow cursor-pointer">
              Masuk / Daftar
            </button>
            <button onclick="toggleMobileNav(true)" class="lg:hidden p-2 rounded-xl border border-slate-200 text-[#0A2550] hover:bg-slate-100 cursor-pointer" aria-label="Menu">
              <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" d="M4 6h16M4 12h16M4 18h16"/>
              </svg>
            </button>
          </div>
        </div>
      </header>

      <!-- Smooth Slide-In Mobile/Tablet Drawer -->
      <div id="mob-backdrop" onclick="toggleMobileNav(false)" class="hidden fixed inset-0 z-50 bg-slate-950/60 backdrop-blur-xs lg:hidden"></div>
      <aside id="mob-drawer" class="mobile-drawer fixed top-0 right-0 bottom-0 z-50 w-72 bg-[#0A2550] text-white p-5 flex flex-col justify-between translate-x-full lg:hidden shadow-2xl">
        <div class="space-y-5">
          <div class="flex items-center justify-between pb-4 border-b border-white/10">
            <div class="font-extrabold text-sm text-[#F5C518]">Menu SIPELOR</div>
            <button onclick="toggleMobileNav(false)" class="text-blue-200 hover:text-white text-lg px-2 cursor-pointer">✕</button>
          </div>
          <nav class="space-y-1.5">${mobLinks}</nav>
        </div>
        <div class="pt-4 border-t border-white/10 text-center text-xs text-blue-200">
          <div class="font-extrabold italic text-[#F5C518]">Olahraga Maju, Bandung Juara</div>
        </div>
      </aside>
    `;
  }

  if (footer) {
    footer.innerHTML = `
      <footer class="bg-[#0A2550] text-white mt-16">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 py-10 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-8 items-start">
          <div class="flex items-center gap-3">
            <img src="images/sipelor.png" alt="DISPORA" class="w-11 h-11 object-contain bg-white rounded-xl p-1" />
            <div>
              <div class="font-extrabold text-base text-[#F5C518]">SIPELOR BEDAS</div>
              <div class="text-xs text-blue-200">DISPORA Kabupaten Bandung</div>
            </div>
          </div>
          <div class="text-xs text-blue-100 space-y-1.5 leading-relaxed">
            <div class="font-bold text-white">Alamat Kawasan</div>
            <div>Stadion Si Jalak Harupat</div>
            <div>Jl. Raya Soreang - Bandung, Kab. Bandung 40911</div>
          </div>
          <div class="text-xs text-blue-100 space-y-1.5">
            <div class="font-bold text-white">Layanan &amp; Kontak</div>
            <div>(022) 5890999</div>
            <div>dispora@bandungkab.go.id</div>
          </div>
          <div class="lg:text-right">
            <div class="inline-block px-4 py-2.5 rounded-xl bg-white/10 border border-white/15">
              <div class="text-sm font-extrabold text-[#F5C518] italic">Olahraga Maju</div>
              <div class="text-sm font-extrabold text-white italic">Bandung Juara</div>
            </div>
          </div>
        </div>
        <div class="border-t border-white/10 py-4 text-center text-xs text-blue-200">
          © ${new Date().getFullYear()} Dinas Pemuda dan Olahraga Kabupaten Bandung. All Rights Reserved.
        </div>
      </footer>
    `;
  }

  injectAuthModal();
  refreshAuthUI();
  initScrollReveal();
}

function toggleMobileNav(open) {
  const drawer = document.getElementById('mob-drawer');
  const backdrop = document.getElementById('mob-backdrop');
  if (!drawer || !backdrop) return;
  drawer.classList.toggle('translate-x-full', !open);
  backdrop.classList.toggle('hidden', !open);
}

function injectAuthModal() {
  if (document.getElementById('sipelor-auth-modal')) return;
  const div = document.createElement('div');
  div.id = 'sipelor-auth-modal';
  div.className = 'hidden fixed inset-0 z-50 bg-slate-950/60 backdrop-blur-sm flex items-center justify-center p-4';
  div.innerHTML = `
    <div class="bg-white rounded-2xl max-w-md w-full p-6 shadow-2xl border border-slate-200 anim-enter">
      <div class="flex items-center justify-between mb-4">
        <h3 id="auth-modal-title" class="text-lg font-extrabold text-[#0A2550]">Masuk Akun SIPELOR</h3>
        <button onclick="closeAuthModal()" class="text-slate-400 hover:text-slate-700 text-lg font-bold cursor-pointer">✕</button>
      </div>
      <div class="flex gap-2 mb-4 bg-slate-100 p-1 rounded-xl">
        <button id="tab-login" onclick="switchAuthTab('login')" class="flex-1 py-2 rounded-lg text-xs font-bold bg-[#1565D8] text-white cursor-pointer">Masuk</button>
        <button id="tab-register" onclick="switchAuthTab('register')" class="flex-1 py-2 rounded-lg text-xs font-bold text-slate-600 cursor-pointer">Daftar Baru</button>
      </div>
      <form id="auth-form" onsubmit="submitAuthForm(event)" class="space-y-3">
        <div id="auth-name-wrap" class="hidden">
          <label class="block text-xs font-bold text-slate-700 mb-1">Nama Lengkap</label>
          <input id="auth-name" type="text" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:border-[#1565D8]" placeholder="Nama lengkap Anda" />
        </div>
        <div>
          <label class="block text-xs font-bold text-slate-700 mb-1">Email</label>
          <input id="auth-email" type="email" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:border-[#1565D8]" placeholder="nama@email.com" />
        </div>
        <div>
          <label class="block text-xs font-bold text-slate-700 mb-1">Kata Sandi</label>
          <input id="auth-password" type="password" required minlength="6" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm focus:outline-none focus:border-[#1565D8]" placeholder="Minimal 6 karakter" />
        </div>
        <div id="auth-error" class="hidden text-xs text-red-600 bg-red-50 border border-red-200 rounded-lg p-2.5"></div>
        <button type="submit" class="btn-press w-full py-3 rounded-xl bg-[#1565D8] hover:bg-[#0A2550] text-white font-bold text-sm cursor-pointer">
          <span id="auth-submit-label">Masuk Sekarang</span>
        </button>
      </form>
    </div>
  `;
  document.body.appendChild(div);
}

let _authMode = 'login';
function switchAuthTab(mode) {
  _authMode = mode;
  document.getElementById('auth-name-wrap').classList.toggle('hidden', mode === 'login');
  document.getElementById('auth-modal-title').textContent = mode === 'login' ? 'Masuk Akun SIPELOR' : 'Daftar Akun Baru';
  document.getElementById('auth-submit-label').textContent = mode === 'login' ? 'Masuk Sekarang' : 'Daftar Sekarang';
  document.getElementById('tab-login').className = mode === 'login'
    ? 'flex-1 py-2 rounded-lg text-xs font-bold bg-[#1565D8] text-white cursor-pointer'
    : 'flex-1 py-2 rounded-lg text-xs font-bold text-slate-600 cursor-pointer';
  document.getElementById('tab-register').className = mode === 'register'
    ? 'flex-1 py-2 rounded-lg text-xs font-bold bg-[#1565D8] text-white cursor-pointer'
    : 'flex-1 py-2 rounded-lg text-xs font-bold text-slate-600 cursor-pointer';
}

async function openAuthModal() {
  const user = await getCurrentUser();
  if (user) {
    if (confirm(`Masuk sebagai ${user.email}.\nIngin keluar (Logout)?`)) {
      await sb.auth.signOut();
      refreshAuthUI();
      window.location.reload();
    }
    return;
  }
  document.getElementById('sipelor-auth-modal').classList.remove('hidden');
}

function closeAuthModal() {
  document.getElementById('sipelor-auth-modal').classList.add('hidden');
}

async function submitAuthForm(e) {
  e.preventDefault();
  const errEl = document.getElementById('auth-error');
  errEl.classList.add('hidden');
  const email = document.getElementById('auth-email').value.trim();
  const password = document.getElementById('auth-password').value;
  const fullName = document.getElementById('auth-name').value.trim();

  try {
    if (_authMode === 'login') {
      const { error } = await sb.auth.signInWithPassword({ email, password });
      if (error) throw error;
    } else {
      const { error } = await sb.auth.signUp({
        email,
        password,
        options: { data: { full_name: fullName || email.split('@')[0] } }
      });
      if (error) throw error;
      alert('Pendaftaran berhasil! Silakan cek email atau langsung masuk.');
    }
    closeAuthModal();
    refreshAuthUI();
    window.dispatchEvent(new CustomEvent('sipelor-auth-changed'));
  } catch (err) {
    errEl.textContent = err.message || 'Terjadi kesalahan autentikasi';
    errEl.classList.remove('hidden');
  }
}

async function refreshAuthUI() {
  const btn = document.getElementById('nav-auth-btn');
  if (!btn) return;
  const user = await getCurrentUser();
  btn.textContent = user
    ? `👤 ${user.user_metadata?.full_name || user.email?.split('@')[0] || 'Akun'}`
    : 'Masuk / Daftar';
}
