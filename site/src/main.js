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
  Sparkles,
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
    navFeatures: 'Kenapa HaiBill',
    navWorkflow: 'Cara Pakai',
    navFaq: 'Tanya Jawab',
    navDownload: 'Download',
    ctaShort: 'Download',
    heroBadge: 'Gratis · Tanpa Akun · Privasi Penuh',
    heroTitle: 'Catat Pengeluaran,<br />Secepat Foto Struk.',
    heroSubtitle:
      'Niat rajin catat pengeluaran sering berhenti di hari ketiga? Cukup foto struk belanja atau jajanmu—nominal, tanggal, dan kategorinya langsung rapi di HP.',
    heroPrimaryCta: 'Download untuk Android',
    pillOffline: 'Bisa Dipakai Offline',
    pillLang: 'Struk Taiwan, Indo & Inggris',
    pillVault: 'Terkunci PIN & Sidik Jari',
    float1Title: 'Scan Instan',
    float1Sub: 'Langsung rapi otomatis',
    float2Title: 'Bebas Ribet',
    float2Sub: 'Tanpa ketik manual',
    featEyebrow: 'Kenapa HaiBill',
    featHeading: 'Biar kamu selalu tau uangmu pergi ke mana.',
    f1Title: 'Jepret Sekali, Langsung Jadi Catatan',
    f1Desc:
      'Gak perlu repot mengetik nominal atau milih tanggal lagi. Cukup arahkan kamera ke struk, HaiBill langsung menyimpannya dengan rapi.',
    f2Title: 'Catatan Bersih, Fokus ke Intinya',
    f2Desc:
      'Semua rincian belanjamu dirangkum otomatis jadi daftar yang ringkas dan nyaman dibaca saat kamu ingin mengecek pengeluaran minggu lalu.',
    f3Title: 'Nyaman Buat Harian di Mana Aja',
    f3Desc:
      'Dari jajan harian di 7-ELEVEN atau PX Mart Taiwan, belanja di Indonesia, sampai transaksi berbahasa Inggris—semuanya terasa natural.',
    f4Title: 'Privat Sepenuhnya di HP Kamu',
    f4Desc:
      'Tanpa daftar akun, tanpa iklan, dan tanpa kirim data ke luar. Catatan keuanganmu cuma bisa dibuka pakai PIN atau sidik jarimu sendiri.',
    f5Title: 'Jaga Ritme Pengeluaran Bulanan',
    f5Desc:
      'Pasang target sederhana untuk makan, transport, atau belanja harian—biar akhir bulan tetap tenang tanpa drama.',
    stepEyebrow: 'Cara Pakai',
    stepHeading: 'Tiga langkah, langsung selesai.',
    s1Title: 'Foto Struk',
    s1Desc: 'Sehabis bayar, ambil foto struk langsung dari kamera atau pilih dari galeri.',
    s2Title: 'Cek Singkat',
    s2Desc: 'Toko, tanggal, dan nominal sudah terisi. Tinggal sesuaikan kalau perlu.',
    s3Title: 'Simpan & Tenang',
    s3Desc: 'Selesai. Ringkasan pengeluaran bulananmu langsung terbarui otomatis.',
    faqHeading: 'Tanya Jawab',
    q1: 'Bisa dipakai tanpa koneksi internet?',
    a1: 'Bisa banget. Pemindaian struk dan semua catatan berjalan langsung di HP kamu, jadi tetap lancar meski tanpa sinyal atau hemat kuota.',
    q2: 'Kalau suatu saat ganti HP, datanya aman?',
    a2: 'Aman. Kamu bisa membuat cadangan seluruh catatan dan foto struk dalam satu file .zip lewat Pengaturan, lalu memulihkannya di HP baru.',
    q3: 'Apakah benar-benar gratis?',
    a3: 'Ya, 100% gratis dan open-source. Tidak ada langganan, tidak ada fitur berbayar, dan tidak ada iklan.',
    dlHeading: 'Mulai kebiasaan finansial yang lebih tenang.',
    dlSub: 'Ringan, gratis selamanya, dan dibuat untuk dipakai setiap hari.',
    dlNotes: 'Info Versi',
    dlCountLabel: 'kali diunduh',
  },
  en: {
    navFeatures: 'Why HaiBill',
    navWorkflow: 'How It Works',
    navFaq: 'FAQ',
    navDownload: 'Download',
    ctaShort: 'Download',
    heroBadge: 'Free · No Account · Fully Private',
    heroTitle: 'Track Every Expense,<br />As Fast as a Photo.',
    heroSubtitle:
      'Good budgeting habits usually fade by day three. With HaiBill, just snap your receipt—store, date, and totals are neatly sorted right on your phone.',
    heroPrimaryCta: 'Download for Android',
    pillOffline: 'Works Offline',
    pillLang: 'Taiwan, Indo & English',
    pillVault: 'PIN & Fingerprint Lock',
    float1Title: 'Instant Scan',
    float1Sub: 'Sorted automatically',
    float2Title: 'Zero Friction',
    float2Sub: 'No manual typing',
    featEyebrow: 'Why HaiBill',
    featHeading: 'Always know where your money goes—without the chore.',
    f1Title: 'One Snap, Neatly Logged',
    f1Desc:
      'Skip typing totals and dates after every purchase. Point your camera at the receipt and HaiBill turns it into a clean entry in seconds.',
    f2Title: 'Clean Summaries, Easy to Review',
    f2Desc:
      'Your purchases are organized into a crisp, readable breakdown so checking last week’s spending actually feels effortless.',
    f3Title: 'Fits Your Everyday Routine',
    f3Desc:
      'From daily 7-ELEVEN or PX Mart runs in Taiwan to local shops in Indonesia and English receipts—it adapts naturally.',
    f4Title: 'Completely Private on Your Phone',
    f4Desc:
      'No sign-up, no ads, and nothing sent to external servers. Everything stays protected behind your own PIN or fingerprint.',
    f5Title: 'Stay Calm Until Month-End',
    f5Desc:
      'Set simple monthly budgets for food, transit, or daily essentials so your spending stays comfortably on track.',
    stepEyebrow: 'How It Works',
    stepHeading: 'Three steps, done.',
    s1Title: 'Snap a Receipt',
    s1Desc: 'Right after checkout, take a quick photo or pick one from your gallery.',
    s2Title: 'Quick Review',
    s2Desc: 'Merchant, date, and amount are already filled in. Adjust anything if needed.',
    s3Title: 'Save & Move On',
    s3Desc: 'That’s it. Your monthly overview updates automatically.',
    faqHeading: 'Frequently Asked Questions',
    q1: 'Does it work without internet?',
    a1: 'Yes. Scanning and tracking run directly on your phone, so it works smoothly even offline or when saving mobile data.',
    q2: 'What if I switch to a new phone?',
    a2: 'You can export all your records and receipt photos into a single .zip backup from Settings and restore them anytime.',
    q3: 'Is HaiBill really free?',
    a3: 'Yes—100% free and open-source. No subscriptions, no locked features, and no ads.',
    dlHeading: 'Build a calmer money habit today.',
    dlSub: 'Lightweight, free forever, and designed for everyday life.',
    dlNotes: 'Release Info',
    dlCountLabel: 'downloads',
  },
  zh: {
    navFeatures: '為什麼選 HaiBill',
    navWorkflow: '使用方式',
    navFaq: '常見問題',
    navDownload: '下載',
    ctaShort: '下載',
    heroBadge: '免費 · 免註冊 · 完全私密',
    heroTitle: '記帳這件事，<br />拍張發票就好。',
    heroSubtitle:
      '想養成記帳習慣卻總是在第三天放棄？結帳後順手拍張發票，店家、日期與消費分類自動幫你整理好。',
    heroPrimaryCta: '下載 Android 版',
    pillOffline: '離線也能使用',
    pillLang: '台灣 · 印尼 · 英文發票',
    pillVault: 'PIN 碼與指紋保護',
    float1Title: '一拍即記',
    float1Sub: '自動整理歸類',
    float2Title: '輕鬆無負擔',
    float2Sub: '免手動輸入',
    featEyebrow: '為什麼選 HaiBill',
    featHeading: '隨時掌握花費流向，不再為月底焦慮。',
    f1Title: '隨手一拍，馬上變成一筆記帳',
    f1Desc:
      '省去逐筆輸入金額與日期的麻煩。對準發票按下快門，幾秒內就幫你整齊收錄。',
    f2Title: '清爽摘要，回顧花費更輕鬆',
    f2Desc:
      '每筆消費自動整理成一目了然的清單，隨時想看上週花了什麼都舒服直覺。',
    f3Title: '融入你每天的生活日常',
    f3Desc:
      '無論是台灣 7-ELEVEN、全聯日常採買，或是印尼與英文收據，都能自然順手地記錄。',
    f4Title: '資料只屬於你的手機',
    f4Desc:
      '免辦帳號、零廣告、不上傳雲端。所有帳務都在本機受到你的 PIN 碼與指紋保護。',
    f5Title: '穩穩守住每月生活節奏',
    f5Desc:
      '替飲食、交通與日常採買設下簡單預算，讓月底依然從容安心。',
    stepEyebrow: '使用方式',
    stepHeading: '三個步驟，輕鬆完成。',
    s1Title: '拍下發票',
    s1Desc: '結帳後直接拍照，或從相簿匯入都沒問題。',
    s2Title: '快速確認',
    s2Desc: '店家、日期與金額已自動帶入，有需要隨時微調。',
    s3Title: '儲存完成',
    s3Desc: '按下儲存，本月消費總覽立即自動更新。',
    faqHeading: '常見問題',
    q1: '沒有網路也可以使用嗎？',
    a1: '完全可以。掃描與記帳都在你的手機本機完成，離線或省流量時依然流暢。',
    q2: '換新手機時資料怎麼辦？',
    a2: '可隨時在設定中將所有帳務與發票照片匯出為單一 .zip 備份，換機一鍵還原。',
    q3: '真的完全免費嗎？',
    a3: '是的，100% 免費且開源，沒有訂閱費、沒有解鎖付費，也沒有廣告。',
    dlHeading: '從今天開始，讓記帳變得輕鬆自在。',
    dlSub: '輕巧、永久免費，專為日常而生。',
    dlNotes: '版本資訊',
    dlCountLabel: '次下載',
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
        const mb = Math.round(meta.apk.size / (1024 * 1024));
        const sizeEl = document.getElementById('apk-size');
        if (sizeEl) sizeEl.textContent = `~${mb} MB`;
      }
    }
  } catch (_) {}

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
      Sparkles,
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
