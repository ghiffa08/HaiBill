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
    heroBadge: 'Gratis · Tanpa Akun · Jalan Offline',
    heroTitle: 'Habis Jajan?<br />Foto Struknya Aja.',
    heroSubtitle:
      'Malas catat pengeluaran satu-satu? Jepret aja struknya. Nama toko, tanggal belanja, sampai daftar barang langsung beres otomatis. Simpel, privat, dan aman di HP kamu.',
    heroPrimaryCta: 'Download buat Android',
    pillOffline: 'Jalan Tanpa Kuota',
    pillLang: 'Cocok Buat Struk Taiwan & Indo',
    pillVault: 'Kunci PIN & Sidik Jari',
    float1Title: 'Potong Otomatis',
    float1Sub: 'Struk miring tetap rapi',
    float2Title: 'Rincian Bersih',
    float2Sub: 'Cuma catat yang dibeli',
    featEyebrow: 'Kenapa Pakai HaiBill?',
    featHeading: 'Biar gak bingung uang bulanan tiba-tiba habis.',
    f1Title: 'Tinggal Jepret, Otomatis Kepotong Rapi',
    f1Desc:
      'Gak perlu pas-pasin kotak lama-lama. Kamera langsung ngenalin kertas struk dan motong bagian pentingnya aja tanpa ribet.',
    f2Title: 'Cuma Catat Barang yang Kamu Beli',
    f2Desc:
      'Nomor seri kasir, alamat toko, atau tulisan panjang di bawah struk otomatis dibuang. Catatanmu tetap bersih dan enak dilihat.',
    f3Title: 'Pas Buat Anak Rantau & Kos',
    f3Desc:
      'Mau struk 7-ELEVEN atau PX Mart di Taiwan, struk minimarket di Indo, sampai struk bahasa Inggris—semuanya langsung kebaca.',
    f4Title: 'Privasi Aman, Tanpa Daftar Akun',
    f4Desc:
      'Gak ada login email, gak ada iklan, dan datamu gak dikirim kemana-mana. Bisa dikunci pakai PIN atau sidik jari HP.',
    f5Title: 'Rem Jajan Sebelum Tanggal Tua',
    f5Desc:
      'Pasang batas bulanan buat makan, ngopi, atau belanja harian biar uang bulanan tetap aman sampai akhir bulan.',
    stepEyebrow: 'Gampang Banget',
    stepHeading: 'Tiga detik langsung beres.',
    s1Title: 'Foto Struknya',
    s1Desc: 'Habis bayar di kasir, langsung foto struknya atau pilih foto struk dari galeri HP kamu.',
    s2Title: 'Cek Sebentar',
    s2Desc: 'Nominal, tanggal asli di struk, dan kategorinya udah keisi otomatis. Tinggal ganti kalau perlu.',
    s3Title: 'Simpan & Pantau',
    s3Desc: 'Klik simpan, beres! Kamu bisa cek ringkasan pengeluaran & sisa budget kapan aja.',
    faqHeading: 'Yang Sering Ditanyain',
    q1: 'Harus nyalain internet gak pas foto struk?',
    a1: 'Gak perlu! Pas lagi di basement atau lagi hemat kuota pun tetap lancar. Fitur AI pembersih tambahan juga cukup diunduh sekali aja di Pengaturan kalau mau dipakai.',
    q2: 'Kalau ganti HP gimana? Catatannya hilang?',
    a2: 'Aman! Tinggal buka Pengaturan → Backup Data buat nyimpan semua catatan & foto struk ke satu file .zip, terus pulihin lagi di HP baru.',
    q3: 'Beneran gratis nih? Ada iklannya gak?',
    a3: '100% gratis dan open-source. Gak ada langganan bulanan, gak ada fitur yang dikunci, dan bebas iklan.',
    dlHeading: 'Mulai rapihin pengeluaran dari hari ini.',
    dlSub: 'Gratis selamanya, ringan, tanpa iklan, dan tanpa ribet bikin akun.',
    dlNotes: 'Lihat Info Update',
    dlCountLabel: 'kali diunduh',
  },
  en: {
    navFeatures: 'Why HaiBill',
    navWorkflow: 'How It Works',
    navFaq: 'FAQ',
    navDownload: 'Download',
    ctaShort: 'Download',
    heroBadge: 'Free · No Sign-Up · Works Offline',
    heroTitle: 'Done Shopping?<br />Just Snap the Receipt.',
    heroSubtitle:
      'Too busy to type every coffee or grocery run? Snap the receipt and let HaiBill fill in the store, date, and items automatically. Simple, private, and stays on your phone.',
    heroPrimaryCta: 'Download for Android',
    pillOffline: 'Works Without Data',
    pillLang: 'Taiwan · Indo · English Receipts',
    pillVault: 'PIN & Fingerprint Lock',
    float1Title: 'Smart Auto-Crop',
    float1Sub: 'Messy desk? Still clean',
    float2Title: 'Clean Item List',
    float2Sub: 'Only real items kept',
    featEyebrow: 'Why HaiBill?',
    featHeading: 'Stop wondering where your monthly budget went.',
    f1Title: 'Point & Shoot, Cropped Cleanly',
    f1Desc:
      'No tedious manual cropping. The camera spots the receipt paper right away and trims out the background.',
    f2Title: 'Only What You Actually Bought',
    f2Desc:
      'Store serial numbers, addresses, and long footer notes are filtered out automatically so your history stays clean.',
    f3Title: 'Built for Campus & Study Abroad Life',
    f3Desc:
      'Whether it is 7-ELEVEN or PX Mart in Taiwan, a convenience store in Indonesia, or an English cafe bill—it just works.',
    f4Title: 'Private by Default, Zero Sign-Up',
    f4Desc:
      'No email login, no ads, and nothing uploaded anywhere. Lock your notes anytime with your PIN or fingerprint.',
    f5Title: 'Keep Spending in Check',
    f5Desc:
      'Set simple monthly targets for food, coffee, or groceries so you never run dry before the end of the month.',
    stepEyebrow: 'Super Simple',
    stepHeading: 'Done in three seconds.',
    s1Title: 'Snap the Receipt',
    s1Desc: 'Right after checkout, take a quick photo or pick one from your gallery.',
    s2Title: 'Quick Glance',
    s2Desc: 'Total, receipt date, and category are already filled in. Tweak anything if needed.',
    s3Title: 'Save & Chill',
    s3Desc: 'Tap save and you are done. Check your monthly breakdown whenever you want.',
    faqHeading: 'Common Questions',
    q1: 'Do I need internet to scan receipts?',
    a1: 'Nope! Even in a basement or with mobile data off, scanning works offline. The optional AI cleaner downloads once in Settings if you want extra polish.',
    q2: 'What happens if I switch phones?',
    a2: 'Easy—open Settings → Backup Data to pack all your records and receipt photos into one .zip file, then restore it on your new phone.',
    q3: 'Is it really free with no ads?',
    a3: '100% free and open-source. No subscriptions, no paywalls, and zero ads.',
    dlHeading: 'Start keeping cleaner tabs on your money.',
    dlSub: 'Free forever, lightweight, ad-free, and no account needed.',
    dlNotes: 'What’s New',
    dlCountLabel: 'downloads',
  },
  zh: {
    navFeatures: '為什麼選 HaiBill',
    navWorkflow: '怎麼用',
    navFaq: '常見問題',
    navDownload: '免費下載',
    ctaShort: '下載',
    heroBadge: '免費 · 免註冊 · 沒網路也能用',
    heroTitle: '買完東西？<br />拍張發票就記好了。',
    heroSubtitle:
      '懶得每次買完飲料、逛完全聯還要手動打字？直接拍下發票，店家、消費日期跟品項自動幫你整理好，乾淨又私密。',
    heroPrimaryCta: '下載 Android 版',
    pillOffline: '免連網省流量',
    pillLang: '台灣 · 印尼 · 英文發票都通',
    pillVault: 'PIN 碼與指紋上鎖',
    float1Title: '自動對齊裁切',
    float1Sub: '隨手拍也整齊',
    float2Title: '明細超乾淨',
    float2Sub: '自動濾掉廢話雜訊',
    featEyebrow: '為什麼選 HaiBill？',
    featHeading: '月底不再納悶生活費跑去哪了。',
    f1Title: '隨手一拍，自動裁好發票',
    f1Desc:
      '不用自己慢慢拉框對齊，鏡頭會自動抓出發票範圍，把桌面背景裁得乾乾淨淨。',
    f2Title: '只留買了什麼，雜訊通通濾掉',
    f2Desc:
      '店號、序號或落落長的備註文字都會自動過濾，帳本裡只留下真正的消費品項。',
    f3Title: '學生與留學生都超順手',
    f3Desc:
      '不管是 7-ELEVEN、全聯、悠遊卡加值證明，還是印尼與英文收據都能直接讀懂。',
    f4Title: '免辦帳號，隱私只留手機裡',
    f4Desc:
      '不用信箱登入、沒有廣告，帳務也不會上傳雲端，還能用指紋或 PIN 碼上鎖。',
    f5Title: '輕鬆守住每月生活費',
    f5Desc:
      '幫伙食、飲料或日用品設個簡單的月預算，隨時一眼看懂還剩多少扣打。',
    stepEyebrow: '超直覺',
    stepHeading: '三秒鐘搞定一筆記帳。',
    s1Title: '拍下發票',
    s1Desc: '結完帳順手拍一張，或從手機相簿選照片都可以。',
    s2Title: '瞄一眼確認',
    s2Desc: '金額、發票日期跟分類都幫你填好了，想改隨時能改。',
    s3Title: '儲存收工',
    s3Desc: '按下儲存就完成！隨時打開就能看這個月花去哪。',
    faqHeading: '大家常問的',
    q1: '拍發票的時候需要網路嗎？',
    a1: '完全不用！在地下室或沒網路的地方也能照常掃描記帳；進階 AI 整理功能也只需在設定裡下載一次就能離線用。',
    q2: '以後換新手機怎麼辦？資料會不見嗎？',
    a2: '放心！到「設定 → 備份資料」就能把所有帳務跟發票照片打包成一個 .zip 檔，換新手機直接還原就好。',
    q3: '真的完全免費、沒廣告嗎？',
    a3: '100% 免費且開源，沒有訂閱制、沒有付費牆，也完全沒有廣告。',
    dlHeading: '今天就開始無痛記帳吧。',
    dlSub: '永久免費、輕巧無廣告、打開就能直接用。',
    dlNotes: '更新紀錄',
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
