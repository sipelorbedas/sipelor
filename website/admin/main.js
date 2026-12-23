// =============================================
// SIPELOR BEDAS — Admin Panel (Electron Main)
// =============================================

const { app, BrowserWindow, shell, session } = require('electron');
const path = require('path');

// Prevent multiple instances
const gotLock = app.requestSingleInstanceLock();
if (!gotLock) {
  app.quit();
  process.exit(0);
}

let mainWindow;

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1366,
    height: 768,
    minWidth: 1100,
    minHeight: 650,
    title: 'SIPELOR BEDAS — Admin Panel',
    icon: path.join(__dirname, 'images', 'app_icon.ico'),
    autoHideMenuBar: true,      // Sembunyikan menu bar (Alt untuk tampilkan)
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      webSecurity: false,        // Izinkan load CDN (Supabase, Chart.js) dari file://
      allowRunningInsecureContent: false,
    },
  });

  // Load halaman login sebagai entry point
  mainWindow.loadFile(path.join(__dirname, 'login.html'));

  // Tangani pembukaan jendela baru (Cetak Laporan & Link Eksternal)
  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    // Izinkan jendela popup lokal/blank untuk fitur Cetak Laporan (window.print / print preview)
    if (!url || url === 'about:blank' || url.startsWith('about:') || url.startsWith('file://')) {
      return {
        action: 'allow',
        overrideBrowserWindowOptions: {
          width: 1100,
          height: 850,
          title: 'Cetak Laporan — SIPELOR BEDAS',
          autoHideMenuBar: true,
          webPreferences: {
            nodeIntegration: false,
            contextIsolation: true,
            sandbox: true,
          },
        },
      };
    }

    // Buka link web eksternal di browser default (Chrome/Edge sistem)
    if (url.startsWith('http://') || url.startsWith('https://')) {
      shell.openExternal(url);
    }
    return { action: 'deny' };
  });

  // Tangani navigasi login ↔ index secara lokal
  mainWindow.webContents.on('will-navigate', (event, url) => {
    // Izinkan navigasi lokal (file://) — blokir navigasi ke luar
    if (!url.startsWith('file://')) {
      event.preventDefault();
      shell.openExternal(url);
    }
  });

  mainWindow.on('closed', () => {
    mainWindow = null;
  });
}

// ── App Events ────────────────────────────────

app.on('ready', () => {
  // Izinkan CDN resources (Supabase, Chart.js, Google Fonts, Peta OpenStreetMap & CartoDB) via CSP
  session.defaultSession.webRequest.onHeadersReceived((details, callback) => {
    callback({
      responseHeaders: {
        ...details.responseHeaders,
        'Content-Security-Policy': [
          "default-src 'self' 'unsafe-inline' 'unsafe-eval' " +
          "https://*.supabase.co wss://*.supabase.co " +
          "https://cdn.jsdelivr.net " +
          "https://fonts.googleapis.com https://fonts.gstatic.com " +
          "https://*.google.com https://*.googleapis.com https://*.gstatic.com " +
          "https://*.basemaps.cartocdn.com https://basemaps.cartocdn.com " +
          "https://server.arcgisonline.com https://*.arcgisonline.com " +
          "https://*.tile.openstreetmap.org https://tile.openstreetmap.org https://*.openstreetmap.org " +
          "data: blob:; " +
          "img-src 'self' data: blob: https:; " +
          "connect-src 'self' https: wss:;"
        ],
      },
    });
  });

  createWindow();
});

app.on('second-instance', () => {
  // Fokus ke window yang sudah ada jika dibuka lagi
  if (mainWindow) {
    if (mainWindow.isMinimized()) mainWindow.restore();
    mainWindow.focus();
  }
});

app.on('window-all-closed', () => {
  app.quit();
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});
