<p align="center">
  <img src="site/public/favicon.svg" width="88" height="88" alt="HaiBill Logo" />
</p>

<h1 align="center">HaiBill</h1>

<p align="center">
  <strong>On-device AI receipt scanner & minimalist expense tracker for Android.</strong><br />
  100% Offline · Encrypted Vault · Supports Taiwan (繁體中文), Indonesian, and English receipts.
</p>

<p align="center">
  <a href="https://ghiffa08.github.io/HaiBill/"><strong>🌐 Live Website</strong></a> ·
  <a href="https://github.com/ghiffa08/HaiBill/releases/latest/download/haibill.apk"><strong>📦 Download APK (v1.0.0)</strong></a> ·
  <a href="https://github.com/ghiffa08/HaiBill/releases"><strong>📋 Releases</strong></a>
</p>

---

## ✨ Key Highlights

- **60fps Live Auto-Framing & Smart Auto-Crop** — Zero-allocation YUV paper boundary detection locks onto receipts smoothly and crops cleanly while preserving Taiwan e-Invoice QR headers.
- **100% Offline Dual-Engine (RapidOCR + Qwen2.5-0.5B INT4)** — Fast bundled PP-OCRv4 recognition paired with an optional on-device Qwen2.5 LLM that strips serial codes, store numbers, and footnotes—leaving only real purchased items.
- **Taiwan · Indonesia · English** — Native support for Taiwan ROC/Minguo dates (`115年`), EasyCard (`悠遊卡加值`) top-ups, 7-ELEVEN / PX Mart / FamilyMart invoices, Indonesian (`Rp`) receipts, and English bills.
- **Zero Cloud & Full Local Encryption** — Database encrypted via `SQLite3MultipleCiphers` and protected with PIN + Android Keystore biometrics. No accounts, no servers, no telemetry.
- **Portable `.zip` Backup** — Export and restore your database and receipt photos anytime.

## 🛠️ Build from Source

```bash
flutter pub get
flutter gen-l10n
flutter build apk --release --target-platform android-arm64
```

### Landing Page (`site/`)

```bash
cd site
npm ci
npm run build
```

## 📄 License

Released under the [GNU GPL v3](LICENSE). Built upon the open-source foundation of Receipt / PyReceipt.
