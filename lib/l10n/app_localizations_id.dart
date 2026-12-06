// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get cancel => 'Batal';

  @override
  String get undo => 'Urungkan';

  @override
  String get save => 'Simpan';

  @override
  String get delete => 'Hapus';

  @override
  String get add => 'Tambah';

  @override
  String get name => 'Nama';

  @override
  String get today => 'Hari ini';

  @override
  String get yesterday => 'Kemarin';

  @override
  String get catGroceries => 'Belanja Harian';

  @override
  String get catRestaurants => 'Makan & Minum';

  @override
  String get catTransport => 'Transport & MRT';

  @override
  String get catHome => 'Tagihan & Kos';

  @override
  String get catHealth => 'Kesehatan';

  @override
  String get catShopping => 'Belanja';

  @override
  String get catLeisure => 'Hiburan';

  @override
  String get catOther => 'Lainnya';

  @override
  String get accountCard => 'Kartu / E-Wallet';

  @override
  String get accountCash => 'Tunai';

  @override
  String get accountOther => 'Lainnya';

  @override
  String get navSummary => 'Beranda';

  @override
  String get navTransactions => 'Riwayat';

  @override
  String get navCategories => 'Kategori';

  @override
  String get addScanTitle => 'Scan Struk';

  @override
  String get addScanSubtitle =>
      'Total, tanggal, dan nama toko terbaca otomatis';

  @override
  String get addGalleryTitle => 'Pilih dari Galeri';

  @override
  String get addGallerySubtitle => 'Pakai foto struk yang sudah tersimpan';

  @override
  String get addManualTitle => 'Catat Manual';

  @override
  String get addManualSubtitle => 'Untuk transaksi tanpa struk';

  @override
  String get previousMonth => 'Bulan lalu';

  @override
  String get nextMonth => 'Bulan depan';

  @override
  String get receiptTitle => 'Foto Struk';

  @override
  String get scanPreparing => 'Menyiapkan pembaca struk...';

  @override
  String get scanReading => 'Membaca struk...';

  @override
  String get scanOffline => 'Diproses langsung di HP, 100% offline.';

  @override
  String get scanFailed => 'Struk gagal dibaca';

  @override
  String get scanWarnNoText =>
      'Teks tidak terbaca. Coba foto ulang yang lebih jelas.';

  @override
  String get scanWarnNoTotal => 'Total tidak ketemu, isi manual saja.';

  @override
  String get scanWarnNoMerchant => 'Nama toko tidak ketemu.';

  @override
  String expenseDeleted(String amount) {
    return 'Transaksi dihapus ($amount)';
  }

  @override
  String get searchHint => 'Cari toko, catatan, atau kategori';

  @override
  String get noTransactionsTitle => 'Belum ada transaksi';

  @override
  String get noTransactionsMessage =>
      'Transaksi yang kamu catat akan muncul di sini.';

  @override
  String get noResultsTitle => 'Tidak ditemukan';

  @override
  String get noResultsMessage => 'Coba kata kunci atau filter lain.';

  @override
  String get chooseCategory => 'Pilih Kategori';

  @override
  String get expenseUpdated => 'Transaksi diperbarui';

  @override
  String get expenseSaved => 'Transaksi disimpan';

  @override
  String expenseSavedIn(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.yMMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Transaksi disimpan ke $monthString';
  }

  @override
  String get deleteExpenseTitle => 'Hapus transaksi ini?';

  @override
  String get deleteExpenseMessage =>
      'Catatan transaksi dan foto struk akan ikut dihapus.';

  @override
  String get editExpense => 'Edit Transaksi';

  @override
  String get checkReceipt => 'Cek Struk';

  @override
  String get newExpense => 'Tambah Transaksi';

  @override
  String get amount => 'Nominal (NT\$)';

  @override
  String get enterAmount => 'Isi nominal dulu';

  @override
  String get merchant => 'Nama Toko / Tempat';

  @override
  String get merchantHint => 'Contoh: 7-ELEVEN, PX Mart, Kafe';

  @override
  String get category => 'Kategori';

  @override
  String get paidWith => 'Bayar pakai';

  @override
  String get dateNotFound => 'Tanggal di struk tidak ketemu';

  @override
  String get noteOptional => 'Catatan (opsional)';

  @override
  String get suggestedLearned => 'Dipilih otomatis dari transaksi sebelumnya';

  @override
  String suggestedKeyword(String word) {
    return 'Cocok dengan kata \"$word\"';
  }

  @override
  String suggestedKeywordReceipt(String word) {
    return 'Ketemu kata \"$word\" di struk';
  }

  @override
  String get receiptText => 'Teks Struk';

  @override
  String budgetNear(String category, int percent, String left) {
    return '$category: sudah $percent% dari limit (sisa $left).';
  }

  @override
  String budgetExhausted(String category) {
    return '$category: limit bulan ini sudah habis.';
  }

  @override
  String budgetOver(String category, String over) {
    return '$category: melewati limit sebesar $over.';
  }

  @override
  String budgetReachedTitle(String category) {
    return 'Limit $category Tercapai';
  }

  @override
  String budgetReachedExact(String limit) {
    return 'Pengeluaran bulan ini pas di batas limit $limit.';
  }

  @override
  String budgetReachedOver(String spent, String limit, String over) {
    return 'Pengeluaran bulan ini $spent dari limit $limit (lebih $over).';
  }

  @override
  String get gotIt => 'Oke';

  @override
  String get summaryTitle => 'Beranda';

  @override
  String get settings => 'Pengaturan';

  @override
  String get noSpendingTitle => 'Belum ada transaksi bulan ini';

  @override
  String get noSpendingMessage => 'Scan struk atau catat manual untuk mulai.';

  @override
  String get spentThisMonth => 'Pengeluaran Bulan Ini';

  @override
  String sameAsMonth(String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Sama dengan $monthString';
  }

  @override
  String percentVsMonth(String change, String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$change% dibanding $monthString';
  }

  @override
  String amountVsMonth(String change, String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$change dibanding $monthString';
  }

  @override
  String nothingInMonth(String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Belum ada di $monthString';
  }

  @override
  String get last6Months => '6 Bulan Terakhir';

  @override
  String get byCategory => 'Per Kategori';

  @override
  String get legendLimit => 'limit';

  @override
  String remaining(String amount) {
    return 'Sisa $amount';
  }

  @override
  String get limitExhausted => 'Limit habis';

  @override
  String overBy(String amount) {
    return 'Lebih $amount';
  }

  @override
  String get recentTransactions => 'Transaksi Terbaru';

  @override
  String get seeAll => 'Lihat Semua';

  @override
  String get newCategory => 'Kategori Baru';

  @override
  String get editCategory => 'Edit Kategori';

  @override
  String categoriesIntro(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.yMMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Total pengeluaran $monthString. Ketuk kategori untuk ubah nama, ikon, atau limit.';
  }

  @override
  String expenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
      one: '1 transaksi',
      zero: 'Belum ada transaksi',
    );
    return '$_temp0';
  }

  @override
  String monthlyLimitPerMonth(String amount) {
    return 'Limit $amount / bulan';
  }

  @override
  String get limitInvalid => 'Masukkan angka yang benar, misal 5000';

  @override
  String get onlyCategory =>
      'Ini kategori terakhir. Buat kategori lain dulu sebelum menghapus.';

  @override
  String deleteCategoryTitle(String name) {
    return 'Hapus kategori $name?';
  }

  @override
  String get categoryEmpty => 'Belum ada transaksi di kategori ini.';

  @override
  String moveExpensesTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name punya $count transaksi. Pindahkan ke:',
      one: '$name punya 1 transaksi. Pindahkan ke:',
    );
    return '$_temp0';
  }

  @override
  String get moveAndDelete => 'Pindahkan & Hapus';

  @override
  String get monthlyLimitLabel => 'Limit Bulanan (opsional)';

  @override
  String get monthlyLimitHelper =>
      'Kamu akan diingatkan saat menyentuh 80% dan 100% limit. Kosongkan jika tanpa batas.';

  @override
  String get icon => 'Ikon';

  @override
  String get color => 'Warna';

  @override
  String get keywords => 'Kata Kunci Struk';

  @override
  String get keywordsHelper =>
      'Pisahkan dengan koma (misal: 7-eleven, 全聯, kopi). Toko yang pernah dicatat akan diingat otomatis.';

  @override
  String get sectionAppearance => 'Tampilan';

  @override
  String get themeSystem => 'Ikut HP';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get appLanguage => 'Bahasa';

  @override
  String get languageSystem => 'Ikut HP';

  @override
  String get languageIndonesian => 'Indonesia';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'English';

  @override
  String get accentGreen => 'Hijau';

  @override
  String get accentBlue => 'Biru';

  @override
  String get accentPurple => 'Ungu';

  @override
  String get accentPink => 'Pink';

  @override
  String get accentOrange => 'Oranye';

  @override
  String get accentGraphite => 'Abu Gelap';

  @override
  String get accentCustom => 'Warna lain';

  @override
  String get customColorTitle => 'Pilih Warna';

  @override
  String get useColor => 'Pakai';

  @override
  String get colorBrightness => 'Kecerahan';

  @override
  String get sectionSecurity => 'Keamanan';

  @override
  String get changePassword => 'Ganti PIN';

  @override
  String get currentPassword => 'PIN Sekarang';

  @override
  String get newPassword => 'PIN Baru';

  @override
  String get repeatNewPassword => 'Ulangi PIN Baru';

  @override
  String get newPasswordTooShort => 'PIN minimal 4 angka';

  @override
  String get newPasswordsMismatch => 'PIN baru tidak sama';

  @override
  String get currentPasswordWrong => 'PIN sekarang salah';

  @override
  String get passwordChanged => 'PIN berhasil diganti';

  @override
  String get biometricUnlock => 'Sidik Jari';

  @override
  String get biometricKeepsPassword => 'PIN tetap bisa dipakai kapan saja';

  @override
  String get biometricNone => 'Belum ada sidik jari terdaftar di HP ini';

  @override
  String get sectionReceipts => 'Pembaca Struk';

  @override
  String get receiptLanguage => 'Bahasa Struk';

  @override
  String get receiptLanguageHint =>
      'Menyesuaikan format pembacaan total dan tanggal struk';

  @override
  String get receiptLangChineseTw => 'Taiwan (zh-TW)';

  @override
  String get receiptLangItalian => 'Italia';

  @override
  String get receiptLangEnglish => 'Inggris';

  @override
  String get tryReader => 'Tes Pembaca Struk';

  @override
  String get tryReaderHint =>
      'Coba lihat hasil bacaan OCR tanpa menyimpan transaksi';

  @override
  String get sectionAccounts => 'Metode Bayar';

  @override
  String get addAccount => 'Tambah Metode Bayar';

  @override
  String get newAccount => 'Metode Bayar Baru';

  @override
  String get editAccount => 'Edit Metode Bayar';

  @override
  String get accountNameHint => 'Contoh: EasyCard, LINE Pay, Tunai';

  @override
  String get archive => 'Arsipkan';

  @override
  String get sectionData => 'Data & Backup';

  @override
  String get dataStaysOnPhone => 'Data tersimpan di HP';

  @override
  String get dataStaysOnPhoneHint =>
      'Catatan, foto struk, dan OCR berjalan 100% offline dan terenkripsi.';

  @override
  String get exportData => 'Backup Data';

  @override
  String get exportDataHint =>
      'Simpan database & foto ke satu file .zip. Butuh PIN untuk membuatnya.';

  @override
  String get exportShareTitle => 'Backup HaiBill';

  @override
  String exportFailed(String error) {
    return 'Gagal backup: $error';
  }

  @override
  String get importBackup => 'Pulihkan Backup';

  @override
  String get importBackupHint =>
      'Pulihkan data dari file .zip backup. Data saat ini akan diganti.';

  @override
  String get chooseBackup => 'Pilih file backup (.zip)';

  @override
  String get restoreTitle => 'Pulihkan backup?';

  @override
  String restoreSummary(int expenses, int photos) {
    String _temp0 = intl.Intl.pluralLogic(
      expenses,
      locale: localeName,
      other: '$expenses transaksi',
      one: '1 transaksi',
    );
    String _temp1 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos foto',
      one: '1 foto',
    );
    return 'Isi backup: $_temp0, $_temp1.';
  }

  @override
  String restoreSummaryDated(DateTime date, int expenses, int photos) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'd MMMM y, HH:mm',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    String _temp0 = intl.Intl.pluralLogic(
      expenses,
      locale: localeName,
      other: '$expenses transaksi',
      one: '1 transaksi',
    );
    String _temp1 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos foto',
      one: '1 foto',
    );
    return 'Backup $dateString: $_temp0, $_temp1.';
  }

  @override
  String restoreReplaceWarning(int current) {
    String _temp0 = intl.Intl.pluralLogic(
      current,
      locale: localeName,
      other: '$current transaksi',
      one: '1 transaksi',
    );
    return 'Semua data saat ini ($_temp0, kategori, metode bayar, dan limit) akan diganti.';
  }

  @override
  String get replace => 'Pulihkan';

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi berhasil dipulihkan',
      one: '1 transaksi berhasil dipulihkan',
    );
    return '$_temp0';
  }

  @override
  String restoreFailed(String error) {
    return 'Gagal memulihkan: $error';
  }

  @override
  String get backupNotZip => 'File bukan .zip yang valid.';

  @override
  String get backupNotReceipt => 'File .zip ini bukan backup HaiBill.';

  @override
  String get backupDamaged => 'File backup rusak.';

  @override
  String get backupNewer =>
      'Backup dibuat di versi lebih baru. Perbarui aplikasi dulu.';

  @override
  String get autoBackup => 'Backup otomatis';

  @override
  String get comingSoon => 'Segera hadir';

  @override
  String get loadDemo => 'Muat Data Contoh';

  @override
  String get loadDemoHint => 'Isi beberapa transaksi contoh untuk uji coba';

  @override
  String get hidePassword => 'Sembunyikan';

  @override
  String get showPassword => 'Lihat';

  @override
  String get passwordTooShort => 'PIN minimal 4 angka';

  @override
  String get passwordsMismatch => 'PIN tidak cocok';

  @override
  String get useBiometricTitle => 'Pakai Sidik Jari?';

  @override
  String get useBiometricMessage =>
      'Buka aplikasi lebih cepat dengan sidik jari. PIN tetap bisa dipakai.';

  @override
  String get useBiometric => 'Aktifkan';

  @override
  String get notNow => 'Nanti saja';

  @override
  String get setupTitle => 'Buat PIN';

  @override
  String get setupMessage =>
      'Buat PIN minimal 4 angka untuk melindungi data dan foto struk di HP. Simpan baik-baik karena PIN tidak bisa direset.';

  @override
  String get password => 'PIN';

  @override
  String get repeatPassword => 'Ulangi PIN';

  @override
  String get continueLabel => 'Lanjut';

  @override
  String get wrongPassword => 'PIN salah';

  @override
  String get lockedTitle => 'HaiBill Terkunci';

  @override
  String get lockedMessage => 'Masukkan PIN untuk membuka.';

  @override
  String tooManyAttempts(int seconds) {
    return 'Terlalu banyak percobaan. Coba lagi dalam $seconds detik.';
  }

  @override
  String get unlock => 'Buka';

  @override
  String get biometricPromptUnlock => 'Buka HaiBill';

  @override
  String get biometricPromptConfirm => 'Konfirmasi sidik jari';

  @override
  String get biometricUsePassword => 'Pakai PIN';

  @override
  String get ocrTitle => 'Tes Pembaca Struk';

  @override
  String get copyText => 'Salin Teks';

  @override
  String get textCopied => 'Teks disalin';

  @override
  String get takePhoto => 'Kamera';

  @override
  String get gallery => 'Galeri';

  @override
  String get ocrIntro => 'Teks dibaca langsung di HP secara offline.';

  @override
  String ocrLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris',
      one: '1 baris',
    );
    return '$_temp0';
  }

  @override
  String get ocrBoxes => 'Kotak Teks';

  @override
  String updateAvailable(String version, String size) {
    return 'HaiBill $version tersedia ($size)';
  }

  @override
  String get updateLater => 'Nanti';

  @override
  String get updateNow => 'Update';

  @override
  String updateTitle(String version) {
    return 'Update ke $version';
  }

  @override
  String get updateDownloading => 'Mengunduh update...';

  @override
  String updateProgress(String done, String total) {
    return '$done dari $total';
  }

  @override
  String get updatePermission =>
      'Izinkan HaiBill memasang update aplikasi (cukup sekali).';

  @override
  String get updateAllow => 'Izinkan';

  @override
  String get updateInstalling =>
      'Ketuk “Update” pada installer Android untuk melanjutkan.';

  @override
  String get updateErrorNetwork =>
      'Gagal mengunduh. Cek koneksi internet lalu coba lagi.';

  @override
  String get updateErrorCorrupted => 'File unduhan rusak. Coba lagi.';

  @override
  String get retry => 'Coba Lagi';

  @override
  String get close => 'Tutup';

  @override
  String get sectionUpdates => 'Pembaruan';

  @override
  String get updateCheckOnStart => 'Cek saat dibuka';

  @override
  String get updateCheckOnStartHint =>
      'Cek versi terbaru otomatis tanpa mengirim data pribadi.';

  @override
  String get updateCheckNow => 'Cek Sekarang';

  @override
  String updateInstalledVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get licenseTitle => 'Lisensi';

  @override
  String licenseNotice(String copyright) {
    return '$copyright. Perangkat lunak bebas (GNU GPL v3). Ketuk untuk detail.';
  }

  @override
  String get updateUpToDate => 'Sudah versi terbaru';

  @override
  String get updateCheckFailed => 'Gagal cek update. Cek koneksi internet.';

  @override
  String get scanRecovered =>
      'Foto struk berhasil dipulihkan, sedang dibaca...';

  @override
  String get chooseMonth => 'Pilih Bulan';

  @override
  String get thisMonth => 'Bulan ini';

  @override
  String get previousYear => 'Tahun lalu';

  @override
  String get nextYear => 'Tahun depan';

  @override
  String get updateConsentTitle => 'Cek Update Otomatis?';

  @override
  String get updateConsentMessage =>
      'Mau cek versi terbaru secara otomatis saat aplikasi dibuka? Bisa diubah kapan saja di Pengaturan.';

  @override
  String get updateConsentNo => 'Tidak usah';

  @override
  String get updateConsentYes => 'Aktifkan';

  @override
  String get dailyArt => 'Latar Harian';

  @override
  String get dailyArtHint => 'Tampilkan lukisan sebagai latar belakang.';

  @override
  String get dailyArtDownloading => 'Mengunduh...';

  @override
  String get dailyArtFailed => 'Gagal mengunduh.';

  @override
  String dailyArtToday(String title, String artist) {
    return 'Hari ini: $title, $artist.';
  }

  @override
  String get paintingOfTheDay => 'Lukisan Hari Ini';

  @override
  String get paintingDate => 'Tahun';

  @override
  String get paintingMedium => 'Media';

  @override
  String get paintingDimensions => 'Ukuran';

  @override
  String paintingCredit(String credit) {
    return 'The Metropolitan Museum of Art. $credit';
  }

  @override
  String get paintingOpenMet => 'Buka di The Met';

  @override
  String paintingFromWikipedia(String title) {
    return 'Dari Wikipedia: “$title”';
  }

  @override
  String get paintingFromWikidata => 'Dari Wikidata';

  @override
  String paintingSources(String license) {
    return 'Sumber: The Met & Wikimedia Commons ($license).';
  }

  @override
  String get paintingOpenWikipedia => 'Wikipedia';

  @override
  String get paintingOpenCommons => 'Wikimedia Commons';

  @override
  String get dailyArtConsentMessage =>
      'Aktifkan latar belakang lukisan harian?';

  @override
  String get dailyArtConsentInternet =>
      'Butuh koneksi internet untuk mengunduh gambar.';

  @override
  String get dailyArtConsentYes => 'Aktifkan';

  @override
  String dailyArtVisibility(String percent) {
    return 'Kecerahan: $percent%';
  }

  @override
  String backupNotZipNamed(String file) {
    return '“$file” bukan file zip yang valid.';
  }

  @override
  String backupNotReceiptDetail(String file, String missing, String found) {
    return '“$file” bukan backup HaiBill ($missing tidak ada). Isi: $found.';
  }

  @override
  String get lockedUpgradeMessage =>
      'Masukkan PIN dulu (bukan sidik jari) untuk mengenkripsi data di HP.';

  @override
  String get biometricChangedMessage =>
      'Sidik jari di HP berubah. Masukkan PIN dulu untuk mengaktifkannya lagi.';

  @override
  String get biometricConfirmTitle => 'Tetap pakai sidik jari?';

  @override
  String get biometricConfirmMessage =>
      'Konfirmasi sidik jari sekali lagi untuk membuka aplikasi.';

  @override
  String get exportPasswordTitle => 'Konfirmasi PIN';

  @override
  String get exportPasswordMessage =>
      'File backup tidak terenkripsi. Masukkan PIN untuk melanjutkan.';

  @override
  String get exportAction => 'Backup';

  @override
  String get updateWhatsNew => 'Yang Baru';

  @override
  String updateDownloadSize(String size) {
    return 'Unduh $size';
  }

  @override
  String get islandTooltip => 'Pulau';

  @override
  String islandTitle(String year) {
    return 'Pulau $year';
  }

  @override
  String get islandHowTitle => 'Cara Kerja';

  @override
  String get islandHowBody =>
      'Setiap bulan pengeluaranmu tetap di bawah limit, kamu bisa menanam 1 tanaman di pulau.\n\nYang dihitung adalah total kategori yang punya limit aktif (minimal 1 kategori).\n\nCatat transaksi rutin tiap bulan. Limit yang dipakai adalah limit per tanggal 5.\n\nSetiap tahun ada pulau baru. Jika lebih dari separuh pulau terisi di akhir tahun, ada hadiah di tengah pulau.';

  @override
  String get islandPreviousYear => 'Tahun lalu';

  @override
  String get islandNextYear => 'Tahun depan';

  @override
  String islandPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tanaman siap ditanam',
      one: '1 tanaman siap ditanam',
    );
    return '$_temp0';
  }

  @override
  String islandChoosePlant(String month) {
    return 'Pilih tanaman untuk $month';
  }

  @override
  String islandGiftNote(String month) {
    return 'Hadiah perkenalan untuk bulan $month.';
  }

  @override
  String get islandTapSpot => 'Ketuk area kosong di pulau';

  @override
  String islandPlaced(String plant) {
    return '$plant berhasil ditanam';
  }

  @override
  String get islandPlantFailed => 'Gagal menanam, coba lagi.';

  @override
  String get islandPickerTitle => 'Pilih tanaman';

  @override
  String get islandGroupTree => 'Pohon';

  @override
  String get islandGroupFruitTree => 'Pohon Buah';

  @override
  String get islandGroupConifer => 'Konifer';

  @override
  String get islandGroupPalm => 'Palem';

  @override
  String get islandGroupShrub => 'Semak';

  @override
  String get islandGroupFlower => 'Bunga';

  @override
  String get islandGroupSucculent => 'Sukulen';

  @override
  String islandBlooms(String range) {
    return 'Berbunga $range';
  }

  @override
  String islandFruits(String range) {
    return 'Berbuah $range';
  }

  @override
  String get islandFruitsAllYear => 'Berbuah sepanjang tahun';

  @override
  String get islandEvergreen => 'Hijau sepanjang tahun';

  @override
  String get islandDeciduous => 'Gugur di musim dingin';

  @override
  String get islandGiftLabel => 'hadiah';

  @override
  String islandRewardProgress(int planted, int needed) {
    return 'Tanaman: $planted dari $needed. Capai $needed di akhir tahun untuk membuka hadiah.';
  }

  @override
  String get islandRewardReady =>
      'Target tercapai! Hadiah akan muncul di akhir tahun.';

  @override
  String islandRewardEarned(String name) {
    return 'Hadiah tahun ini: $name';
  }

  @override
  String islandRewardMissed(int needed) {
    return 'Belum dapat hadiah tahun ini (butuh $needed tanaman).';
  }

  @override
  String get islandComplete => 'Pulau lengkap';

  @override
  String islandCurrentMonth(String month, String spent, String limit) {
    return 'Progres $month: $spent dari $limit';
  }

  @override
  String get islandCurrentOver => 'Pengeluaran melewati limit bulan ini.';

  @override
  String islandCurrentGap(int days, int max) {
    return '$days hari tanpa catatan (maks $max hari).';
  }

  @override
  String get islandCurrentOk => 'Catatan rutin terjaga';

  @override
  String get islandNoLimits =>
      'Pasang minimal 1 limit bulanan di Kategori untuk mulai menanam.';

  @override
  String islandNoLimitsThisMonth(String month) {
    return 'Belum ada limit yang dihitung bulan ini (berlaku mulai $month).';
  }

  @override
  String get islandMonthPending => 'Siap ditanam';

  @override
  String islandMonthOver(String spent, String limit) {
    return 'Lewat limit: $spent dari $limit';
  }

  @override
  String get islandMonthNoLimits => 'Tanpa limit';

  @override
  String get islandMonthNoRecords => 'Belum ada catatan';

  @override
  String islandMonthGap(int days) {
    return '$days hari tanpa catatan';
  }

  @override
  String islandMonthFew(int records, int minimum) {
    return 'Catatan masih sedikit ($records/$minimum)';
  }

  @override
  String get islandMonthInProgress => 'Sedang berjalan';

  @override
  String islandLimitChangeTitle(String month) {
    return 'Berlaku di pulau mulai $month';
  }

  @override
  String islandLimitChangeBody(String month) {
    return 'Perubahan limit setelah tanggal 5 baru dihitung untuk pulau bulan depan. Peringatan limit langsung pakai angka baru.';
  }

  @override
  String get plantOak => 'Ek';

  @override
  String get plantOlive => 'Zaitun';

  @override
  String get plantMaple => 'Maple';

  @override
  String get plantBirch => 'Birch';

  @override
  String get plantWillow => 'Willow';

  @override
  String get plantStonePine => 'Pinus Batu';

  @override
  String get plantLemon => 'Pohon Lemon';

  @override
  String get plantOrange => 'Pohon Jeruk';

  @override
  String get plantApple => 'Pohon Apel';

  @override
  String get plantCherry => 'Pohon Ceri';

  @override
  String get plantAlmond => 'Pohon Almond';

  @override
  String get plantFig => 'Pohon Ara';

  @override
  String get plantFir => 'Cemara';

  @override
  String get plantCypress => 'Sipres';

  @override
  String get plantDatePalm => 'Kurma';

  @override
  String get plantFanPalm => 'Palem Kipas';

  @override
  String get plantLavender => 'Lavender';

  @override
  String get plantRosemary => 'Rosemary';

  @override
  String get plantOleander => 'Oleander';

  @override
  String get plantHydrangea => 'Hortensia';

  @override
  String get plantBougainvillea => 'Bugenvil';

  @override
  String get plantSunflower => 'Bunga Matahari';

  @override
  String get plantPoppy => 'Poppy';

  @override
  String get plantDaisy => 'Aster';

  @override
  String get plantTulip => 'Tulip';

  @override
  String get plantRose => 'Mawar';

  @override
  String get plantIris => 'Iris';

  @override
  String get plantJasmine => 'Melati';

  @override
  String get plantPricklyPear => 'Kaktus Pir';

  @override
  String get plantAgave => 'Agave';

  @override
  String get plantAloe => 'Lidah Buaya';

  @override
  String get plantCactus => 'Kaktus';

  @override
  String get centerpieceLighthouse => 'mercusuar';

  @override
  String get centerpieceFountain => 'air mancur';

  @override
  String get centerpieceTemple => 'kuil kecil';

  @override
  String get centerpieceStatue => 'patung';

  @override
  String get centerpieceObelisk => 'obelisk';
}
