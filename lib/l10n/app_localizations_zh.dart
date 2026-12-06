// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get cancel => '取消';

  @override
  String get undo => '復原';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get add => 'Add';

  @override
  String get name => 'Name';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get catGroceries => '日常採買';

  @override
  String get catRestaurants => 'Restaurants & bars';

  @override
  String get catTransport => '交通通勤';

  @override
  String get catHome => '居住帳單';

  @override
  String get catHealth => '醫療保健';

  @override
  String get catShopping => '購物消費';

  @override
  String get catLeisure => 'Leisure';

  @override
  String get catOther => '其他';

  @override
  String get accountCard => '刷卡';

  @override
  String get accountCash => '現金';

  @override
  String get accountOther => 'Other';

  @override
  String get navSummary => 'Summary';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navCategories => '分類';

  @override
  String get addScanTitle => 'Photograph a receipt';

  @override
  String get addScanSubtitle => 'Amount, date and shop read automatically';

  @override
  String get addGalleryTitle => 'Choose from gallery';

  @override
  String get addGallerySubtitle => 'Use a photo of a receipt you already took';

  @override
  String get addManualTitle => 'Enter manually';

  @override
  String get addManualSubtitle => 'For expenses without a receipt, e.g. cash';

  @override
  String get previousMonth => '上個月';

  @override
  String get nextMonth => '下個月';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get scanPreparing => 'Getting the reader ready…';

  @override
  String get scanReading => 'Reading the receipt…';

  @override
  String get scanOffline => 'Everything happens on your phone, offline.';

  @override
  String get scanFailed => 'Couldn\'t read the receipt';

  @override
  String get scanWarnNoText =>
      'No text found: try a sharper, straighter photo.';

  @override
  String get scanWarnNoTotal => 'Total not found: enter it manually.';

  @override
  String get scanWarnNoMerchant => 'Shop not found.';

  @override
  String expenseDeleted(String amount) {
    return '已刪除';
  }

  @override
  String get searchHint => '搜尋店家、備註或分類';

  @override
  String get noTransactionsTitle => 'No transactions';

  @override
  String get noTransactionsMessage =>
      'Expenses you add will appear here, grouped by day.';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsMessage => 'Try changing the search or filters.';

  @override
  String get chooseCategory => '請選擇分類';

  @override
  String get expenseUpdated => 'Expense updated';

  @override
  String get expenseSaved => '已儲存';

  @override
  String expenseSavedIn(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.yMMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Expense saved in $monthString';
  }

  @override
  String get deleteExpenseTitle => '刪除此筆支出？';

  @override
  String get deleteExpenseMessage => '刪除後無法復原。';

  @override
  String get editExpense => '編輯支出';

  @override
  String get checkReceipt => 'Check the receipt';

  @override
  String get newExpense => '新增支出';

  @override
  String get amount => '金額';

  @override
  String get enterAmount => '請輸入金額';

  @override
  String get merchant => '店家名稱';

  @override
  String get merchantHint => 'E.g. Tesco, Corner Café';

  @override
  String get category => '分類';

  @override
  String get paidWith => 'Paid with';

  @override
  String get dateNotFound => 'Date not found on the receipt';

  @override
  String get noteOptional => '備註（選填）';

  @override
  String get suggestedLearned => 'Suggested: you used it before for this shop';

  @override
  String suggestedKeyword(String word) {
    return 'Suggested by the word \"$word\"';
  }

  @override
  String suggestedKeywordReceipt(String word) {
    return 'Suggested by the word \"$word\" on the receipt';
  }

  @override
  String get receiptText => 'Text read from the receipt';

  @override
  String budgetNear(String category, int percent, String left) {
    return '$category: $percent% of the limit used, $left left';
  }

  @override
  String budgetExhausted(String category) {
    return '$category: monthly limit used up';
  }

  @override
  String budgetOver(String category, String over) {
    return '$category: $over over the limit';
  }

  @override
  String budgetReachedTitle(String category) {
    return '$category limit reached';
  }

  @override
  String budgetReachedExact(String limit) {
    return 'This month you spent exactly your limit of $limit.';
  }

  @override
  String budgetReachedOver(String spent, String limit, String over) {
    return 'This month you spent $spent against a limit of $limit: $over over.';
  }

  @override
  String get gotIt => 'Got it';

  @override
  String get summaryTitle => 'Monthly summary';

  @override
  String get settings => '設定';

  @override
  String get noSpendingTitle => 'No expenses this month';

  @override
  String get noSpendingMessage =>
      'Tap \"Add\" to photograph a receipt or enter an expense manually.';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String sameAsMonth(String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Same as $monthString';
  }

  @override
  String percentVsMonth(String change, String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$change% vs $monthString';
  }

  @override
  String amountVsMonth(String change, String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$change vs $monthString';
  }

  @override
  String nothingInMonth(String prep, DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Nothing in $monthString';
  }

  @override
  String get last6Months => 'Last 6 months';

  @override
  String get byCategory => 'By category';

  @override
  String get legendLimit => 'limit';

  @override
  String remaining(String amount) {
    return '$amount left';
  }

  @override
  String get limitExhausted => 'Limit used up';

  @override
  String overBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get seeAll => '查看全部';

  @override
  String get newCategory => '新分類';

  @override
  String get editCategory => '編輯分類';

  @override
  String categoriesIntro(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.yMMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Totals for $monthString. Tap a category to change its name, icon, colour or the words used to recognise it on receipts.';
  }

  @override
  String expenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: 'No expenses',
    );
    return '$_temp0';
  }

  @override
  String monthlyLimitPerMonth(String amount) {
    return 'Limit $amount per month';
  }

  @override
  String get limitInvalid => 'Enter an amount, e.g. 100';

  @override
  String get onlyCategory => '至少需要保留一個分類。';

  @override
  String deleteCategoryTitle(String name) {
    return '刪除此分類？';
  }

  @override
  String get categoryEmpty => 'There are no expenses in this category.';

  @override
  String moveExpensesTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name has $count expenses. Move them to:',
      one: '$name has 1 expense. Move it to:',
    );
    return '$_temp0';
  }

  @override
  String get moveAndDelete => 'Move and delete';

  @override
  String get monthlyLimitLabel => 'Monthly limit (optional)';

  @override
  String get monthlyLimitHelper =>
      'You\'ll be warned at 80% and when you reach it. Leave empty for no limit.';

  @override
  String get icon => 'Icon';

  @override
  String get color => 'Colour';

  @override
  String get keywords => 'Keywords';

  @override
  String get keywordsHelper =>
      'Words that appear on receipts, separated by commas (e.g. pharmacy, chemist). They help with shops you\'ve never used: for the others the app remembers your choice.';

  @override
  String get sectionAppearance => '外觀';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get appLanguage => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageIndonesian => 'Indonesia';

  @override
  String get languageItalian => 'Taiwan';

  @override
  String get languageEnglish => 'English';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentPurple => 'Purple';

  @override
  String get accentPink => 'Pink';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentGraphite => 'Graphite';

  @override
  String get accentCustom => 'Other colour';

  @override
  String get customColorTitle => 'Choose a colour';

  @override
  String get useColor => 'Use';

  @override
  String get colorBrightness => 'Brightness';

  @override
  String get sectionSecurity => '安全性';

  @override
  String get changePassword => '變更 PIN 碼';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get repeatNewPassword => 'Repeat the new password';

  @override
  String get newPasswordTooShort =>
      'The new password must be at least 4 characters';

  @override
  String get newPasswordsMismatch => 'The new passwords don\'t match';

  @override
  String get currentPasswordWrong => 'The current password is wrong';

  @override
  String get passwordChanged => 'PIN 碼已更新';

  @override
  String get biometricUnlock => 'Unlock with fingerprint';

  @override
  String get biometricKeepsPassword => 'Your password always keeps working';

  @override
  String get biometricNone => 'No fingerprint registered on this phone';

  @override
  String get sectionReceipts => 'Receipts';

  @override
  String get receiptLanguage => 'Receipt language';

  @override
  String get receiptLanguageHint =>
      'Changes the words the reader looks for to find the total and date';

  @override
  String get receiptLangChineseTw => 'Taiwan';

  @override
  String get receiptLangItalian => 'Indonesia';

  @override
  String get receiptLangEnglish => '英文';

  @override
  String get tryReader => '測試發票辨識';

  @override
  String get tryReaderHint => '預覽 OCR 辨識結果，不會儲存紀錄';

  @override
  String get sectionAccounts => '付款方式';

  @override
  String get addAccount => '新增付款方式';

  @override
  String get newAccount => 'New account';

  @override
  String get editAccount => '編輯付款方式';

  @override
  String get accountNameHint => 'E.g. Prepaid card';

  @override
  String get archive => 'Archive';

  @override
  String get sectionData => '資料與備份';

  @override
  String get dataStaysOnPhone => '所有資料僅存在本機';

  @override
  String get dataStaysOnPhoneHint => '記帳紀錄、發票照片與辨識全程離線並加密儲存。';

  @override
  String get exportData => '備份資料';

  @override
  String get exportDataHint => '將資料庫與照片打包為 .zip 檔案，需驗證 PIN 碼。';

  @override
  String get exportShareTitle => 'HaiBill 備份';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get importBackup => '還原備份';

  @override
  String get importBackupHint => '從 .zip 備份檔還原，將覆蓋目前的資料。';

  @override
  String get chooseBackup => '選擇備份檔 (.zip)';

  @override
  String get restoreTitle => '確定還原備份？';

  @override
  String restoreSummary(int expenses, int photos) {
    String _temp0 = intl.Intl.pluralLogic(
      expenses,
      locale: localeName,
      other: '$expenses expenses',
      one: '1 expense',
    );
    String _temp1 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos photos',
      one: '1 photo',
    );
    return 'Backup: $_temp0, $_temp1.';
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
      other: '$expenses expenses',
      one: '1 expense',
    );
    String _temp1 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos photos',
      one: '1 photo',
    );
    return 'Backup from $dateString: $_temp0, $_temp1.';
  }

  @override
  String restoreReplaceWarning(int current) {
    String _temp0 = intl.Intl.pluralLogic(
      current,
      locale: localeName,
      other: '$current expenses',
      one: '1 expense',
    );
    return 'All current data ($_temp0, categories, accounts, limits) will be replaced. If you want to keep it, export it first.';
  }

  @override
  String get replace => '覆蓋還原';

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Data restored: $count expenses',
      one: 'Data restored: 1 expense',
    );
    return '$_temp0';
  }

  @override
  String restoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get backupNotZip => '這不是有效的 .zip 檔案。';

  @override
  String get backupNotReceipt => '這個 .zip 不是 HaiBill 的備份檔。';

  @override
  String get backupDamaged => '備份檔已損壞。';

  @override
  String get backupNewer => '此備份由較新版本建立，請先更新應用程式。';

  @override
  String get autoBackup => 'Encrypted automatic backup';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get loadDemo => 'Load demo data';

  @override
  String get loadDemoHint =>
      'Made-up expenses in October and September 2026 with some limits, and two full islands';

  @override
  String get hidePassword => '隱藏';

  @override
  String get showPassword => '顯示';

  @override
  String get passwordTooShort => '至少 4 個字元';

  @override
  String get passwordsMismatch => '兩次輸入的 PIN 碼不同';

  @override
  String get useBiometricTitle => '使用指紋解鎖？';

  @override
  String get useBiometricMessage => '下次開啟 HaiBill 可直接使用指紋解鎖，PIN 碼仍隨時有效。';

  @override
  String get useBiometric => '指紋解鎖';

  @override
  String get notNow => '暫時不用';

  @override
  String get setupTitle => '保護你的記帳資料';

  @override
  String get setupMessage => '設定一組 PIN 碼來加密並保護 HaiBill 裡的支出與發票照片。';

  @override
  String get password => 'PIN 碼';

  @override
  String get repeatPassword => '再次輸入 PIN 碼';

  @override
  String get continueLabel => '繼續';

  @override
  String get wrongPassword => 'PIN 碼錯誤';

  @override
  String get lockedTitle => 'HaiBill 已鎖定';

  @override
  String get lockedMessage => '請輸入 PIN 碼以繼續。';

  @override
  String tooManyAttempts(int seconds) {
    return 'Too many attempts: try again in $seconds s';
  }

  @override
  String get unlock => '解鎖';

  @override
  String get biometricPromptUnlock => '解鎖 HaiBill';

  @override
  String get biometricPromptConfirm => '確認指紋';

  @override
  String get biometricUsePassword => '改用 PIN 碼';

  @override
  String get ocrTitle => '發票辨識測試';

  @override
  String get copyText => '複製文字';

  @override
  String get textCopied => '已複製文字';

  @override
  String get takePhoto => '拍照';

  @override
  String get gallery => '相簿';

  @override
  String get ocrIntro => '文字直接在手機上離線辨識。';

  @override
  String ocrLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String get ocrBoxes => '文字框';

  @override
  String updateAvailable(String version, String size) {
    return 'HaiBill $version is available ($size)';
  }

  @override
  String get updateLater => '稍後';

  @override
  String get updateNow => '立即更新';

  @override
  String updateTitle(String version) {
    return 'Update to $version';
  }

  @override
  String get updateDownloading => '正在下載更新…';

  @override
  String updateProgress(String done, String total) {
    return '$done of $total';
  }

  @override
  String get updatePermission =>
      'To install the update, Android asks you to allow HaiBill to install apps. You only need to do this once.';

  @override
  String get updateAllow => '允許';

  @override
  String get updateInstalling => '點擊 Android 安裝程式的「更新」即可完成。';

  @override
  String get updateErrorNetwork => '下載失敗，請檢查網路連線後重試。';

  @override
  String get updateErrorCorrupted => '下載檔案驗證失敗，請重試。';

  @override
  String get retry => '重試';

  @override
  String get close => '關閉';

  @override
  String get sectionUpdates => '應用程式更新';

  @override
  String get updateCheckOnStart => '啟動時檢查更新';

  @override
  String get updateCheckOnStartHint => '僅檢查最新版本號，不會上傳任何個人資料。';

  @override
  String get updateCheckNow => '立即檢查';

  @override
  String updateInstalledVersion(String version) {
    return 'Installed version: $version';
  }

  @override
  String get licenseTitle => '授權條款';

  @override
  String licenseNotice(String copyright) {
    return '$copyright. Receipt is free software: you can use, change and redistribute it under the GNU GPL v3, with no warranty. Tap to read the licence and those of third-party software.';
  }

  @override
  String get updateUpToDate => '已是最新版本';

  @override
  String get updateCheckFailed => '無法檢查更新，請確認網路連線。';

  @override
  String get scanRecovered =>
      'Android closed Receipt while you were taking the photo: here it is, reading it now.';

  @override
  String get chooseMonth => '選擇月份';

  @override
  String get thisMonth => '本月';

  @override
  String get previousYear => '去年';

  @override
  String get nextYear => '明年';

  @override
  String get updateConsentTitle => 'Automatic updates';

  @override
  String get updateConsentMessage =>
      'Receipt runs entirely on your phone and does not collect your data. Should it check online for a new version every time it opens? It only reads the version number from the Receipt website. You can change your mind in Settings.';

  @override
  String get updateConsentNo => 'No, thanks';

  @override
  String get updateConsentYes => 'Yes, check';

  @override
  String get dailyArt => 'Painting of the day';

  @override
  String get dailyArtHint =>
      'A painting from The Metropolitan Museum of Art as the background, a new one every day out of 600 in the public domain. Downloads one image a day from Wikimedia Commons (about 0.7 MB); none of your data is sent.';

  @override
  String get dailyArtDownloading => 'Downloading today\'s painting…';

  @override
  String get dailyArtFailed =>
      'Couldn\'t download today\'s painting: I\'ll try again when you come back to the app.';

  @override
  String dailyArtToday(String title, String artist) {
    return 'Today: $title, $artist. Tap the “i” at the top to learn more.';
  }

  @override
  String get paintingOfTheDay => 'Today\'s painting';

  @override
  String get paintingDate => 'Date';

  @override
  String get paintingMedium => 'Medium';

  @override
  String get paintingDimensions => 'Dimensions';

  @override
  String paintingCredit(String credit) {
    return 'The Metropolitan Museum of Art, New York. $credit';
  }

  @override
  String get paintingOpenMet => 'The Met\'s page';

  @override
  String paintingFromWikipedia(String title) {
    return 'From Wikipedia, article “$title” (CC BY-SA 4.0)';
  }

  @override
  String get paintingFromWikidata => 'From Wikidata (CC0)';

  @override
  String paintingSources(String license) {
    return 'Artwork data: The Met Open Access and Wikidata (CC0). Image: Wikimedia Commons ($license).';
  }

  @override
  String get paintingOpenWikipedia => 'Wikipedia';

  @override
  String get paintingOpenCommons => 'Image on Commons';

  @override
  String get dailyArtConsentMessage =>
      'Would you like a painting from The Metropolitan Museum of Art as the background, a different one every day? Receipt downloads one image a day from Wikimedia Commons (about 0.7 MB) and sends none of your data. You can change your mind in Settings.';

  @override
  String get dailyArtConsentInternet =>
      'You chose not to let Receipt use the internet for updates. The painting of the day needs the internet: if you turn it on, the app will connect only to download today\'s image.';

  @override
  String get dailyArtConsentYes => 'Yes, turn it on';

  @override
  String dailyArtVisibility(String percent) {
    return 'Painting visibility: $percent%';
  }

  @override
  String backupNotZipNamed(String file) {
    return '“$file” is not a valid zip file.';
  }

  @override
  String backupNotReceiptDetail(String file, String missing, String found) {
    return '“$file” is not a HaiBill backup: $missing not found. The zip contains: $found.';
  }

  @override
  String get lockedUpgradeMessage =>
      'This time Receipt needs your password, not your fingerprint: from this version it uses it to encrypt your expenses and photos on the phone.';

  @override
  String get biometricChangedMessage =>
      'The fingerprints on this phone have changed: enter your password, then you can turn the fingerprint back on.';

  @override
  String get biometricConfirmTitle => 'Keep using your fingerprint?';

  @override
  String get biometricConfirmMessage =>
      'Your expenses and photos are encrypted with your password. To open them with your fingerprint too, confirm it once.';

  @override
  String get exportPasswordTitle => 'Confirm with your password';

  @override
  String get exportPasswordMessage =>
      'The exported file is not encrypted: anyone who opens it sees your expenses and photos. Your password is needed to create it.';

  @override
  String get exportAction => 'Export';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String updateDownloadSize(String size) {
    return '$size download';
  }

  @override
  String get islandTooltip => 'Your island';

  @override
  String islandTitle(String year) {
    return 'Island $year';
  }

  @override
  String get islandHowTitle => 'How it works';

  @override
  String get islandHowBody =>
      'Every month you stay within your limits you can plant something on the island: you choose what and where.\n\nWhat counts is the total of the categories that have a limit: if one goes over but the others make up for it, the month still counts. You need at least one limit.\n\nThe month must be recorded as regularly as usual: not recording is not saving. The date of the expense counts, not when you enter it.\n\nThe limits of the 5th are the ones that count: if you change them later, for the island they apply from the next month.\n\nEvery year is a new island. If by the end of the year you have planted more than half of its spots, a surprise appears in the middle.';

  @override
  String get islandPreviousYear => 'Previous year\'s island';

  @override
  String get islandNextYear => 'Next year\'s island';

  @override
  String islandPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count plants to place',
      one: 'You have a plant to place',
    );
    return '$_temp0';
  }

  @override
  String islandChoosePlant(String month) {
    return 'Choose the plant for $month';
  }

  @override
  String islandGiftNote(String month) {
    return 'The plant for $month is a gift, to show how it works.';
  }

  @override
  String get islandTapSpot => 'Tap a free spot on the island';

  @override
  String islandPlaced(String plant) {
    return '$plant is on the island';
  }

  @override
  String get islandPlantFailed =>
      'Couldn\'t plant it: something changed, try again.';

  @override
  String get islandPickerTitle => 'What do you want to plant?';

  @override
  String get islandGroupTree => 'Trees';

  @override
  String get islandGroupFruitTree => 'Fruit trees';

  @override
  String get islandGroupConifer => 'Conifers';

  @override
  String get islandGroupPalm => 'Palms';

  @override
  String get islandGroupShrub => 'Shrubs';

  @override
  String get islandGroupFlower => 'Flowers';

  @override
  String get islandGroupSucculent => 'Succulents';

  @override
  String islandBlooms(String range) {
    return 'Flowers $range';
  }

  @override
  String islandFruits(String range) {
    return 'Fruit $range';
  }

  @override
  String get islandFruitsAllYear => 'Fruit all year';

  @override
  String get islandEvergreen => 'Evergreen';

  @override
  String get islandDeciduous => 'Bare in winter';

  @override
  String get islandGiftLabel => 'gift';

  @override
  String islandRewardProgress(int planted, int needed) {
    return 'Plants: $planted of $needed. With $needed by the end of the year, a surprise appears in the middle.';
  }

  @override
  String get islandRewardReady =>
      'You made it: at the end of the year a surprise appears in the middle.';

  @override
  String islandRewardEarned(String name) {
    return 'This year\'s reward: $name';
  }

  @override
  String islandRewardMissed(int needed) {
    return 'No reward this year: it took $needed plants.';
  }

  @override
  String get islandComplete => 'Complete island!';

  @override
  String islandCurrentMonth(String month, String spent, String limit) {
    return '$month so far: $spent of $limit';
  }

  @override
  String get islandCurrentOver =>
      'You\'re over the limits: no plant this month.';

  @override
  String islandCurrentGap(int days, int max) {
    return '$days days in a row without expenses: the most for the month is $max.';
  }

  @override
  String get islandCurrentOk => 'Recording regularly';

  @override
  String get islandNoLimits =>
      'To plant you need at least one monthly limit: set one in Categories.';

  @override
  String islandNoLimitsThisMonth(String month) {
    return 'No limits count for the island this month: those set after the 5th count from $month.';
  }

  @override
  String get islandMonthPending => 'To plant';

  @override
  String islandMonthOver(String spent, String limit) {
    return 'Over the limits: $spent of $limit';
  }

  @override
  String get islandMonthNoLimits => 'No limits';

  @override
  String get islandMonthNoRecords => 'No expenses recorded';

  @override
  String islandMonthGap(int days) {
    return '$days days in a row without expenses';
  }

  @override
  String islandMonthFew(int records, int minimum) {
    return 'Few expenses recorded: $records, $minimum needed';
  }

  @override
  String get islandMonthInProgress => 'In progress';

  @override
  String islandLimitChangeTitle(String month) {
    return 'For the island it counts from $month';
  }

  @override
  String islandLimitChangeBody(String month) {
    return 'Limits changed after the 5th count for the island from the next month: for $month the ones from the start of the month stay. Warnings use the new limit right away.';
  }

  @override
  String get plantOak => 'Oak';

  @override
  String get plantOlive => 'Olive tree';

  @override
  String get plantMaple => 'Maple';

  @override
  String get plantBirch => 'Birch';

  @override
  String get plantWillow => 'Weeping willow';

  @override
  String get plantStonePine => 'Stone pine';

  @override
  String get plantLemon => 'Lemon tree';

  @override
  String get plantOrange => 'Orange tree';

  @override
  String get plantApple => 'Apple tree';

  @override
  String get plantCherry => 'Cherry tree';

  @override
  String get plantAlmond => 'Almond tree';

  @override
  String get plantFig => 'Fig tree';

  @override
  String get plantFir => 'Fir';

  @override
  String get plantCypress => 'Cypress';

  @override
  String get plantDatePalm => 'Date palm';

  @override
  String get plantFanPalm => 'Dwarf fan palm';

  @override
  String get plantLavender => 'Lavender';

  @override
  String get plantRosemary => 'Rosemary';

  @override
  String get plantOleander => 'Oleander';

  @override
  String get plantHydrangea => 'Hydrangea';

  @override
  String get plantBougainvillea => 'Bougainvillea';

  @override
  String get plantSunflower => 'Sunflower';

  @override
  String get plantPoppy => 'Poppy';

  @override
  String get plantDaisy => 'Daisy';

  @override
  String get plantTulip => 'Tulip';

  @override
  String get plantRose => 'Rose';

  @override
  String get plantIris => 'Iris';

  @override
  String get plantJasmine => 'Jasmine';

  @override
  String get plantPricklyPear => 'Prickly pear';

  @override
  String get plantAgave => 'Agave';

  @override
  String get plantAloe => 'Aloe';

  @override
  String get plantCactus => 'Cactus';

  @override
  String get centerpieceLighthouse => 'a lighthouse';

  @override
  String get centerpieceFountain => 'a fountain';

  @override
  String get centerpieceTemple => 'a small temple';

  @override
  String get centerpieceStatue => 'a statue';

  @override
  String get centerpieceObelisk => 'an obelisk';
}
