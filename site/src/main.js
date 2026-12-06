import './style.css';
import {
  createIcons,
  Download,
  Github,
  SunMoon,
  WifiOff,
  Languages,
  ShieldCheck,
  ShoppingBag,
  Utensils,
  ShoppingCart,
  TrainFront,
  ScanLine,
  Cpu,
  Globe2,
  Fingerprint,
  PieChart,
  ChevronDown,
  ArrowUpRight,
  Plus,
  Trophy,
} from 'lucide';

/* global __APP_VERSION__ */

const I18N = {
  id: {
    navFeatures: 'Fitur',
    navWorkflow: 'Cara Kerja',
    navFaq: 'Tanya Jawab',
    navDownload: 'Unduh',
    ctaShort: 'Unduh APK',
    heroBadge: 'Android · 100% Offline AI',
    heroTitle: 'Foto Struk.<br />Langsung Rapi Tanpa Ribet.',
    heroSubtitle:
      'HaiBill memotong struk otomatis di 60fps, membaca nominal & tanggal asli struk dengan RapidOCR + Qwen2.5 langsung di HP kamu. Tanpa akun, tanpa server cloud, terenkripsi penuh.',
    heroPrimaryCta: 'Unduh untuk Android',
    pillOffline: '100% Lokal & Offline',
    pillLang: 'Struk Taiwan · Indonesia · Inggris',
    pillVault: 'SQLCipher + Sidik Jari',
    featEyebrow: 'Dirancang Sederhana',
    featHeading: 'Fokus ke pengeluaranmu, bukan mengetik satu-satu.',
    f1Title: 'Live Auto-Framing 60fps & Smart Crop',
    f1Desc:
      'Kamera mendeteksi batas kertas struk secara real-time tanpa lag, lalu memotong rapi hingga area QR e-Invoice Taiwan maupun nota panjang.',
    f2Title: 'RapidOCR + Qwen2.5 On-Device AI',
    f2Desc:
      'Kombinasi OCR cepat dan model Qwen2.5-0.5B INT4 lokal menyaring nomor seri, alamat, dan catatan kaki sehingga hanya menyisakan barang belanja asli.',
    f3Title: 'Taiwan · Indonesia · Inggris',
    f3Desc:
      'Paham kalender Minguo Taiwan (115年), top-up EasyCard, struk minimarket Indonesia (Rp), hingga receipt berbahasa Inggris.',
    f4Title: 'Enkripsi Lokal & Biometrik',
    f4Desc:
      'Database dienkripsi dengan SQLite3MultipleCiphers dan dikunci memakai PIN serta sidik jari Android Keystore.',
    f5Title: 'Target Bulanan Ringkas',
    f5Desc:
      'Atur batas pengeluaran tiap kategori, cek grafik bulanan bersih, dan ekspor/pulihkan backup dalam satu file .zip.',
    stepEyebrow: 'Cara Kerja',
    stepHeading: 'Tiga detik dari kertas ke catatan rapi.',
    s1Title: 'Arahkan Kamera',
    s1Desc: 'Bingkai pintar otomatis mengunci tepi kertas struk atau pilih gambar dari galeri HP.',
    s2Title: 'Otomatis Terbaca',
    s2Desc: 'Nama toko, tanggal struk, kategori, cara bayar, dan daftar barang langsung terisi bersih.',
    s3Title: 'Simpan Aman di HP',
    s3Desc: 'Semua foto struk dan transaksi tersimpan terenkripsi di perangkatmu, 0 byte dikirim ke internet.',
    faqHeading: 'Pertanyaan Umum',
    q1: 'Apakah HaiBill butuh koneksi internet saat scan struk?',
    a1: 'Tidak. RapidOCR sudah tertanam langsung di aplikasi. Model AI tambahan Qwen2.5 (~460 MB) bersifat opsional: cukup diunduh sekali di Pengaturan, lalu berjalan 100% offline selamanya.',
    q2: 'Bagaimana kalau ganti HP?',
    a2: 'Buka Pengaturan → Backup Data untuk menyimpan seluruh transaksi dan foto struk ke satu file .zip, lalu pulihkan kapan saja di HP baru.',
    q3: 'HP Android apa saja yang didukung?',
    a3: 'Semua smartphone Android modern 64-bit (arm64-v8a) dengan Android 8.0 ke atas.',
    dlHeading: 'Siap mencatat lebih rapi?',
    dlSub: 'Gratis, sumber terbuka (GPLv3), tanpa iklan, dan tanpa pelacak.',
    dlNotes: 'Catatan Rilis',
  },
  en: {
    navFeatures: 'Features',
    navWorkflow: 'How It Works',
    navFaq: 'FAQ',
    navDownload: 'Download',
    ctaShort: 'Download APK',
    heroBadge: 'Android · 100% On-Device AI',
    heroTitle: 'Snap a Receipt.<br />Instantly Clean & Sorted.',
    heroSubtitle:
      'HaiBill auto-frames receipts at 60fps and extracts real dates, totals, and clean items using RapidOCR + Qwen2.5 right on your phone. Zero cloud, zero accounts, fully encrypted.',
    heroPrimaryCta: 'Download for Android',
    pillOffline: '100% Offline & Private',
    pillLang: 'Taiwan · Indonesia · English Receipts',
    pillVault: 'SQLCipher + Biometric Lock',
    featEyebrow: 'Effortless by Design',
    featHeading: 'Track your spending, not your typing.',
    f1Title: '60fps Live Auto-Framing & Smart Crop',
    f1Desc:
      'Detects receipt paper edges in real time with zero frame drops and preserves Taiwan e-Invoice QR blocks as well as long thermal slips.',
    f2Title: 'RapidOCR + Qwen2.5 On-Device AI',
    f2Desc:
      'Pairs fast local OCR with quantized Qwen2.5-0.5B INT4 to strip store codes, addresses, and footnotes—leaving only real purchased items.',
    f3Title: 'Taiwan · Indonesia · English',
    f3Desc:
      'Understands Taiwan ROC dates (115年), EasyCard top-ups, Indonesian Rupiah (Rp) receipts, and standard English invoices.',
    f4Title: 'Encrypted Vault & Biometrics',
    f4Desc:
      'Every transaction and photo is encrypted locally with SQLite3MultipleCiphers and unlocked via PIN or Android Keystore fingerprint.',
    f5Title: 'Clean Monthly Budgets',
    f5Desc:
      'Set category spending limits, inspect clear monthly breakdowns, and export or restore everything in a single portable .zip.',
    stepEyebrow: 'Workflow',
    stepHeading: 'Three seconds from paper to clean ledger.',
    s1Title: 'Point the Camera',
    s1Desc: 'Smart framing locks onto the receipt paper automatically, or pick an image from your gallery.',
    s2Title: 'Parsed Cleanly',
    s2Desc: 'Merchant, receipt date, category, payment method, and line items are filled in without clutter.',
    s3Title: 'Encrypted on Phone',
    s3Desc: 'Photos and records stay encrypted on your device—zero bytes ever leave your phone.',
    faqHeading: 'Frequently Asked Questions',
    q1: 'Does HaiBill need internet to scan receipts?',
    a1: 'No. RapidOCR is bundled inside the APK. The optional Qwen2.5 AI model (~460 MB) downloads once in Settings and runs 100% offline forever.',
    q2: 'How do I move my data to a new phone?',
    a2: 'Go to Settings → Backup Data to export your database and receipt photos into one .zip file, then restore it on your new device.',
    q3: 'Which Android devices are supported?',
    a3: 'Any modern 64-bit Android phone (arm64-v8a) running Android 8.0 or newer.',
    dlHeading: 'Ready for cleaner expense tracking?',
    dlSub: 'Free, open source (GPLv3), zero ads, and zero telemetry.',
    dlNotes: 'Release Notes',
  },
  zh: {
    navFeatures: '特色功能',
    navWorkflow: '運作方式',
    navFaq: '常見問題',
    navDownload: '下載',
    ctaShort: '下載 APK',
    heroBadge: 'Android · 100% 本機離線 AI',
    heroTitle: '拍下發票，<br />自動整理乾淨俐落。',
    heroSubtitle:
      'HaiBill 以 60fps 即時自動框選發票，結合 RapidOCR 與本機 Qwen2.5 模型精準擷取日期、金額與品項。免註冊、不上傳雲端、全程加密保存。',
    heroPrimaryCta: '下載 Android 版',
    pillOffline: '100% 本機離線運算',
    pillLang: '支援台灣 · 印尼 · 英文發票',
    pillVault: 'SQLCipher 加密 + 指紋解鎖',
    featEyebrow: '極簡設計',
    featHeading: '專注掌握開銷，不再手動逐筆輸入。',
    f1Title: '60fps 即時框選與智慧裁切',
    f1Desc:
      '相機即時偵測紙張邊緣不卡頓，完整保留台灣電子發票證明聯與傳統長條收據。',
    f2Title: 'RapidOCR + Qwen2.5 本機 AI',
    f2Desc:
      '結合高速離線 OCR 與 Qwen2.5-0.5B INT4 模型，自動過濾統編、店號與備註雜訊，只保留真實消費品項。',
    f3Title: '台灣 · 印尼 · 英文多語系',
    f3Desc:
      '完整支援台灣民國年（115年）、悠遊卡加值證明、7-ELEVEN／全聯明細，以及印尼盾與英文收據。',
    f4Title: '本機資料庫加密與指紋防護',
    f4Desc:
      '透過 SQLite3MultipleCiphers 加密所有帳務與照片，並結合 Android Keystore 指紋與 PIN 碼保護。',
    f5Title: '清爽的每月分類預算',
    f5Desc:
      '設定各分類月度預算、檢視圓餅統計，並可隨時匯出或還原 .zip 完整備份。',
    stepEyebrow: '使用流程',
    stepHeading: '從紙本發票到乾淨帳本只需三秒。',
    s1Title: '對準發票拍照',
    s1Desc: '智慧取景框自動鎖定發票邊緣，也可直接從相簿匯入照片。',
    s2Title: 'AI 自動擷取明細',
    s2Desc: '店家名稱、發票日期、分類、付款方式與商品清單自動填入。',
    s3Title: '加密保存在手機',
    s3Desc: '照片與記帳資料僅儲存在你的裝置中，絕不外傳任何個人資訊。',
    faqHeading: '常見問題',
    q1: '掃描發票時需要連網嗎？',
    a1: '不需要。RapidOCR 已內建於應用程式中；選配的 Qwen2.5 AI 模型（約 460 MB）僅需在設定中下載一次，之後永久 100% 離線執行。',
    q2: '更換新手機時如何轉移資料？',
    a2: '前往「設定 → 備份資料」即可將資料庫與發票照片打包成單一 .zip 檔，在新手機直接還原。',
    q3: '支援哪些 Android 手機？',
    a3: '支援所有 Android 8.0 以上之 64 位元（arm64-v8a）智慧型手機。',
    dlHeading: '準備好開始清爽記帳了嗎？',
    dlSub: '完全免費、開源（GPLv3）、無廣告、無任何追蹤器。',
    dlNotes: '版本紀錄',
  },
};

const REPO = 'ghiffa08/HaiBill';
const RELEASES_API = `https://api.github.com/repos/${REPO}/releases?per_page=30`;

function applyLanguage(lang) {
  const dict = I18N[lang] || I18N.id;
  document.documentElement.lang = lang === 'zh' ? 'zh-Hant' : lang;
  document.querySelectorAll('[data-i18n]').forEach((el) => {
    const key = el.getAttribute('data-i18n');
    if (!dict[key]) return;
    if (key === 'heroTitle') {
      el.innerHTML = dict[key];
    } else {
      el.textContent = dict[key];
    }
  });
  document.querySelectorAll('[data-lang-btn]').forEach((btn) => {
    const active = btn.getAttribute('data-lang-btn') === lang;
    btn.className = active
      ? 'rounded-full px-2.5 py-1 bg-coral-500 text-white shadow-sm transition-all'
      : 'rounded-full px-2.5 py-1 text-muted-token hover:text-[color:var(--text-primary)] transition-all';
    btn.setAttribute('aria-pressed', String(active));
  });
  try {
    localStorage.setItem('haibill_lang', lang);
  } catch (_) {}
}

function initThemeToggle() {
  const btn = document.getElementById('theme-toggle');
  if (!btn) return;
  const mq = window.matchMedia('(prefers-color-scheme: dark)');

  const currentEffectiveTheme = () => {
    const explicit = document.documentElement.getAttribute('data-theme');
    if (explicit === 'light' || explicit === 'dark') return explicit;
    return mq.matches ? 'dark' : 'light';
  };

  btn.addEventListener('click', () => {
    const next = currentEffectiveTheme() === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', next);
    try {
      localStorage.setItem('haibill_theme', next);
    } catch (_) {}
  });

  mq.addEventListener('change', () => {
    let saved = null;
    try {
      saved = localStorage.getItem('haibill_theme');
    } catch (_) {}
    if (!saved) {
      document.documentElement.removeAttribute('data-theme');
    }
  });
}

function initMockTabs() {
  const tabs = document.querySelectorAll('[data-mock-tab]');
  const panels = document.querySelectorAll('[data-mock-panel]');
  const headerTitle = document.getElementById('mock-header-title');
  const headerSub = document.getElementById('mock-header-sub');
  if (!tabs.length || !panels.length) return;

  const meta = {
    scan: { title: 'HASIL SCAN', sub: '25 Nov 2026 · Struk Taiwan' },
    chart: { title: 'RIWAYAT', sub: 'Pengeluaran Desember 2026' },
    budget: { title: 'KATEGORI', sub: 'Pengeluaran Desember 2026' },
  };

  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      const target = tab.getAttribute('data-mock-tab');
      panels.forEach((p) => {
        p.classList.toggle('hidden', p.getAttribute('data-mock-panel') !== target);
      });
      if (meta[target]) {
        if (headerTitle) headerTitle.textContent = meta[target].title;
        if (headerSub) headerSub.textContent = meta[target].sub;
      }

      tabs.forEach((t) => {
        const active = t === tab;
        const name = t.getAttribute('data-mock-tab');
        t.setAttribute('aria-selected', String(active));
        if (name === 'scan') {
          t.className = active
            ? 'flex h-9 w-9 items-center justify-center rounded-full bg-coral-500 text-white shadow-coral-glow transition-transform scale-105'
            : 'flex h-9 w-9 items-center justify-center rounded-full bg-coral-500/85 text-white transition-transform hover:scale-105';
        } else {
          t.className = active
            ? 'flex flex-col items-center p-1 text-coral-500 transition-colors'
            : 'flex flex-col items-center p-1 text-slate-400 hover:text-coral-500 transition-colors';
          const dot = t.querySelector('.mock-dot');
          if (dot) {
            dot.className = active
              ? 'mock-dot mt-0.5 h-1 w-1 rounded-full bg-coral-500'
              : 'mock-dot mt-0.5 h-1 w-1 rounded-full bg-transparent';
          }
        }
      });
    });
  });
}

function initScrollRevealFallback() {
  const supportsScrollTimeline =
    typeof CSS !== 'undefined' &&
    CSS.supports('(animation-timeline: view()) and (animation-range: entry)');
  const allowMotion = window.matchMedia('(prefers-reduced-motion: no-preference)').matches;

  if (supportsScrollTimeline || !allowMotion) return;

  const cards = document.querySelectorAll('.reveal-card');
  cards.forEach((el) => el.classList.add('reveal-fallback-init'));

  const observer = new IntersectionObserver(
    (entries) => {
      for (const entry of entries) {
        if (entry.isIntersecting) {
          entry.target.classList.add('reveal-fallback-visible');
          observer.unobserve(entry.target);
        }
      }
    },
    { threshold: 0.12 }
  );
  cards.forEach((el) => observer.observe(el));
}

async function loadReleaseMetadata() {
  // 1. Check local version.json generated during Pages build
  try {
    const res = await fetch('./version.json', { cache: 'no-store' });
    if (res.ok) {
      const meta = await res.json();
      if (meta.version) {
        document.querySelectorAll('[data-version]').forEach((el) => {
          el.textContent = `v${meta.version}`;
        });
      }
      if (meta.apk?.url) {
        document.querySelectorAll('[data-apk-link]').forEach((a) => {
          a.setAttribute('href', meta.apk.url);
        });
      }
      if (meta.apk?.size) {
        const mb = (meta.apk.size / (1024 * 1024)).toFixed(1);
        const sizeEl = document.getElementById('apk-size');
        if (sizeEl) sizeEl.textContent = `${mb} MB`;
      }
      if (meta.apk?.sha256) {
        const shaEl = document.getElementById('apk-sha');
        if (shaEl) {
          shaEl.textContent = `SHA-256: ${meta.apk.sha256}`;
          shaEl.classList.remove('hidden');
        }
      }
    }
  } catch (_) {}

  // 2. Fetch public GitHub Releases download count
  try {
    const res = await fetch(RELEASES_API, { headers: { Accept: 'application/vnd.github+json' } });
    if (!res.ok) return;
    const releases = await res.json();
    const total = releases
      .flatMap((r) => r.assets || [])
      .filter((a) => a.name.endsWith('.apk'))
      .reduce((sum, a) => sum + (a.download_count || 0), 0);
    const countEl = document.getElementById('download-count');
    if (countEl) countEl.textContent = total.toLocaleString('en-US');
  } catch (_) {}
}

document.addEventListener('DOMContentLoaded', () => {
  createIcons({
    icons: {
      Download,
      Github,
      SunMoon,
      WifiOff,
      Languages,
      ShieldCheck,
      ShoppingBag,
      Utensils,
      ShoppingCart,
      TrainFront,
      ScanLine,
      Cpu,
      Globe2,
      Fingerprint,
      PieChart,
      ChevronDown,
      ArrowUpRight,
      Plus,
      Trophy,
    },
  });

  document.querySelectorAll('[data-version]').forEach((el) => {
    el.textContent = `v${__APP_VERSION__}`;
  });
  document.querySelectorAll('[data-year]').forEach((el) => {
    el.textContent = String(new Date().getFullYear());
  });

  // Initialize language (saved -> browser -> 'id')
  let initialLang = 'id';
  try {
    const saved = localStorage.getItem('haibill_lang');
    if (saved && I18N[saved]) {
      initialLang = saved;
    } else if (navigator.language?.startsWith('zh')) {
      initialLang = 'zh';
    } else if (navigator.language?.startsWith('en')) {
      initialLang = 'en';
    }
  } catch (_) {}
  applyLanguage(initialLang);

  document.querySelectorAll('[data-lang-btn]').forEach((btn) => {
    btn.addEventListener('click', () => applyLanguage(btn.getAttribute('data-lang-btn')));
  });

  initThemeToggle();
  initMockTabs();
  initScrollRevealFallback();
  loadReleaseMetadata();
});
