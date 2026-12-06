import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
    Locale('zh'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @catGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// No description provided for @catRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants & bars'**
  String get catRestaurants;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home & bills'**
  String get catHome;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catLeisure.
  ///
  /// In en, this message translates to:
  /// **'Leisure'**
  String get catLeisure;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @accountCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get accountCard;

  /// No description provided for @accountCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountCash;

  /// No description provided for @accountOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountOther;

  /// No description provided for @navSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get navSummary;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @addScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph a receipt'**
  String get addScanTitle;

  /// No description provided for @addScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Amount, date and shop read automatically'**
  String get addScanSubtitle;

  /// No description provided for @addGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get addGalleryTitle;

  /// No description provided for @addGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use a photo of a receipt you already took'**
  String get addGallerySubtitle;

  /// No description provided for @addManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get addManualTitle;

  /// No description provided for @addManualSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For expenses without a receipt, e.g. cash'**
  String get addManualSubtitle;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// No description provided for @scanPreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting the reader ready…'**
  String get scanPreparing;

  /// No description provided for @scanReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the receipt…'**
  String get scanReading;

  /// No description provided for @scanOffline.
  ///
  /// In en, this message translates to:
  /// **'Everything happens on your phone, offline.'**
  String get scanOffline;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the receipt'**
  String get scanFailed;

  /// No description provided for @scanWarnNoText.
  ///
  /// In en, this message translates to:
  /// **'No text found: try a sharper, straighter photo.'**
  String get scanWarnNoText;

  /// No description provided for @scanWarnNoTotal.
  ///
  /// In en, this message translates to:
  /// **'Total not found: enter it manually.'**
  String get scanWarnNoTotal;

  /// No description provided for @scanWarnNoMerchant.
  ///
  /// In en, this message translates to:
  /// **'Shop not found.'**
  String get scanWarnNoMerchant;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted: {amount}'**
  String expenseDeleted(String amount);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search shop, note, category'**
  String get searchHint;

  /// No description provided for @noTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get noTransactionsTitle;

  /// No description provided for @noTransactionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Expenses you add will appear here, grouped by day.'**
  String get noTransactionsMessage;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try changing the search or filters.'**
  String get noResultsMessage;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated'**
  String get expenseUpdated;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @expenseSavedIn.
  ///
  /// In en, this message translates to:
  /// **'Expense saved in {month}'**
  String expenseSavedIn(DateTime month);

  /// No description provided for @deleteExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get deleteExpenseTitle;

  /// No description provided for @deleteExpenseMessage.
  ///
  /// In en, this message translates to:
  /// **'The expense and the receipt photo will be deleted.'**
  String get deleteExpenseMessage;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpense;

  /// No description provided for @checkReceipt.
  ///
  /// In en, this message translates to:
  /// **'Check the receipt'**
  String get checkReceipt;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get newExpense;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get enterAmount;

  /// No description provided for @merchant.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get merchant;

  /// No description provided for @merchantHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Tesco, Corner Café'**
  String get merchantHint;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @paidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get paidWith;

  /// No description provided for @dateNotFound.
  ///
  /// In en, this message translates to:
  /// **'Date not found on the receipt'**
  String get dateNotFound;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @suggestedLearned.
  ///
  /// In en, this message translates to:
  /// **'Suggested: you used it before for this shop'**
  String get suggestedLearned;

  /// No description provided for @suggestedKeyword.
  ///
  /// In en, this message translates to:
  /// **'Suggested by the word \"{word}\"'**
  String suggestedKeyword(String word);

  /// No description provided for @suggestedKeywordReceipt.
  ///
  /// In en, this message translates to:
  /// **'Suggested by the word \"{word}\" on the receipt'**
  String suggestedKeywordReceipt(String word);

  /// No description provided for @receiptText.
  ///
  /// In en, this message translates to:
  /// **'Text read from the receipt'**
  String get receiptText;

  /// No description provided for @budgetNear.
  ///
  /// In en, this message translates to:
  /// **'{category}: {percent}% of the limit used, {left} left'**
  String budgetNear(String category, int percent, String left);

  /// No description provided for @budgetExhausted.
  ///
  /// In en, this message translates to:
  /// **'{category}: monthly limit used up'**
  String budgetExhausted(String category);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'{category}: {over} over the limit'**
  String budgetOver(String category, String over);

  /// No description provided for @budgetReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'{category} limit reached'**
  String budgetReachedTitle(String category);

  /// No description provided for @budgetReachedExact.
  ///
  /// In en, this message translates to:
  /// **'This month you spent exactly your limit of {limit}.'**
  String budgetReachedExact(String limit);

  /// No description provided for @budgetReachedOver.
  ///
  /// In en, this message translates to:
  /// **'This month you spent {spent} against a limit of {limit}: {over} over.'**
  String budgetReachedOver(String spent, String limit, String over);

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly summary'**
  String get summaryTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @noSpendingTitle.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get noSpendingTitle;

  /// No description provided for @noSpendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add\" to photograph a receipt or enter an expense manually.'**
  String get noSpendingMessage;

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get spentThisMonth;

  /// No description provided for @sameAsMonth.
  ///
  /// In en, this message translates to:
  /// **'Same as {month}'**
  String sameAsMonth(String prep, DateTime month);

  /// No description provided for @percentVsMonth.
  ///
  /// In en, this message translates to:
  /// **'{change}% vs {month}'**
  String percentVsMonth(String change, String prep, DateTime month);

  /// No description provided for @amountVsMonth.
  ///
  /// In en, this message translates to:
  /// **'{change} vs {month}'**
  String amountVsMonth(String change, String prep, DateTime month);

  /// No description provided for @nothingInMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {month}'**
  String nothingInMonth(String prep, DateTime month);

  /// No description provided for @last6Months.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get last6Months;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get byCategory;

  /// No description provided for @legendLimit.
  ///
  /// In en, this message translates to:
  /// **'limit'**
  String get legendLimit;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String remaining(String amount);

  /// No description provided for @limitExhausted.
  ///
  /// In en, this message translates to:
  /// **'Limit used up'**
  String get limitExhausted;

  /// No description provided for @overBy.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String overBy(String amount);

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get recentTransactions;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoriesIntro.
  ///
  /// In en, this message translates to:
  /// **'Totals for {month}. Tap a category to change its name, icon, colour or the words used to recognise it on receipts.'**
  String categoriesIntro(DateTime month);

  /// No description provided for @expenseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No expenses} =1{1 expense} other{{count} expenses}}'**
  String expenseCount(int count);

  /// No description provided for @monthlyLimitPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Limit {amount} per month'**
  String monthlyLimitPerMonth(String amount);

  /// No description provided for @limitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, e.g. 100'**
  String get limitInvalid;

  /// No description provided for @onlyCategory.
  ///
  /// In en, this message translates to:
  /// **'It\'s the only category: create another one before deleting it'**
  String get onlyCategory;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCategoryTitle(String name);

  /// No description provided for @categoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no expenses in this category.'**
  String get categoryEmpty;

  /// No description provided for @moveExpensesTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name} has 1 expense. Move it to:} other{{name} has {count} expenses. Move them to:}}'**
  String moveExpensesTo(int count, String name);

  /// No description provided for @moveAndDelete.
  ///
  /// In en, this message translates to:
  /// **'Move and delete'**
  String get moveAndDelete;

  /// No description provided for @monthlyLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit (optional)'**
  String get monthlyLimitLabel;

  /// No description provided for @monthlyLimitHelper.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be warned at 80% and when you reach it. Leave empty for no limit.'**
  String get monthlyLimitHelper;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get color;

  /// No description provided for @keywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get keywords;

  /// No description provided for @keywordsHelper.
  ///
  /// In en, this message translates to:
  /// **'Words that appear on receipts, separated by commas (e.g. pharmacy, chemist). They help with shops you\'ve never used: for the others the app remembers your choice.'**
  String get keywordsHelper;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get accentPurple;

  /// No description provided for @accentPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get accentPink;

  /// No description provided for @accentOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentOrange;

  /// No description provided for @accentGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get accentGraphite;

  /// No description provided for @accentCustom.
  ///
  /// In en, this message translates to:
  /// **'Other colour'**
  String get accentCustom;

  /// No description provided for @customColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a colour'**
  String get customColorTitle;

  /// No description provided for @useColor.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get useColor;

  /// No description provided for @colorBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get colorBrightness;

  /// No description provided for @sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get sectionSecurity;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @repeatNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat the new password'**
  String get repeatNewPassword;

  /// No description provided for @newPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'The new password must be at least 4 characters'**
  String get newPasswordTooShort;

  /// No description provided for @newPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'The new passwords don\'t match'**
  String get newPasswordsMismatch;

  /// No description provided for @currentPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong'**
  String get currentPasswordWrong;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get biometricUnlock;

  /// No description provided for @biometricKeepsPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password always keeps working'**
  String get biometricKeepsPassword;

  /// No description provided for @biometricNone.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint registered on this phone'**
  String get biometricNone;

  /// No description provided for @sectionReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get sectionReceipts;

  /// No description provided for @receiptLanguage.
  ///
  /// In en, this message translates to:
  /// **'Receipt language'**
  String get receiptLanguage;

  /// No description provided for @receiptLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Changes the words the reader looks for to find the total and date'**
  String get receiptLanguageHint;

  /// No description provided for @receiptLangChineseTw.
  ///
  /// In en, this message translates to:
  /// **'Taiwan (zh-TW)'**
  String get receiptLangChineseTw;

  /// No description provided for @receiptLangItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get receiptLangItalian;

  /// No description provided for @receiptLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get receiptLangEnglish;

  /// No description provided for @tryReader.
  ///
  /// In en, this message translates to:
  /// **'Try the reader'**
  String get tryReader;

  /// No description provided for @tryReaderHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the text it reads and the boxes, without saving anything'**
  String get tryReaderHint;

  /// No description provided for @sectionAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get sectionAccounts;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Prepaid card'**
  String get accountNameHint;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @sectionData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get sectionData;

  /// No description provided for @dataStaysOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on your phone'**
  String get dataStaysOnPhone;

  /// No description provided for @dataStaysOnPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Expenses, photos and receipt reading never leave the device. Expenses and photos are encrypted with your password.'**
  String get dataStaysOnPhoneHint;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @exportDataHint.
  ///
  /// In en, this message translates to:
  /// **'Database and photos in a .zip file to save wherever you like, e.g. on Drive. The file is not encrypted: your password is needed to create it.'**
  String get exportDataHint;

  /// No description provided for @exportShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Export HaiBill data'**
  String get exportShareTitle;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import from backup'**
  String get importBackup;

  /// No description provided for @importBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Restores from a zip made with \"Export data\". Replaces the current data.'**
  String get importBackupHint;

  /// No description provided for @chooseBackup.
  ///
  /// In en, this message translates to:
  /// **'Choose the backup (.zip)'**
  String get chooseBackup;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore the backup?'**
  String get restoreTitle;

  /// No description provided for @restoreSummary.
  ///
  /// In en, this message translates to:
  /// **'Backup: {expenses, plural, =1{1 expense} other{{expenses} expenses}}, {photos, plural, =1{1 photo} other{{photos} photos}}.'**
  String restoreSummary(int expenses, int photos);

  /// No description provided for @restoreSummaryDated.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}: {expenses, plural, =1{1 expense} other{{expenses} expenses}}, {photos, plural, =1{1 photo} other{{photos} photos}}.'**
  String restoreSummaryDated(DateTime date, int expenses, int photos);

  /// No description provided for @restoreReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'All current data ({current, plural, =1{1 expense} other{{current} expenses}}, categories, accounts, limits) will be replaced. If you want to keep it, export it first.'**
  String restoreReplaceWarning(int current);

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Data restored: 1 expense} other{Data restored: {count} expenses}}'**
  String restoreDone(int count);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String restoreFailed(String error);

  /// No description provided for @backupNotZip.
  ///
  /// In en, this message translates to:
  /// **'The file is not a valid zip.'**
  String get backupNotZip;

  /// No description provided for @backupNotReceipt.
  ///
  /// In en, this message translates to:
  /// **'This zip is not a HaiBill backup.'**
  String get backupNotReceipt;

  /// No description provided for @backupDamaged.
  ///
  /// In en, this message translates to:
  /// **'The backup is damaged (unreadable manifest).'**
  String get backupDamaged;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'The backup comes from a newer version of the app: update HaiBill and try again.'**
  String get backupNewer;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypted automatic backup'**
  String get autoBackup;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @loadDemo.
  ///
  /// In en, this message translates to:
  /// **'Load demo data'**
  String get loadDemo;

  /// No description provided for @loadDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Made-up expenses in October and September 2026 with some limits, and two full islands'**
  String get loadDemoHint;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 4 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsMismatch;

  /// No description provided for @useBiometricTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint?'**
  String get useBiometricTitle;

  /// No description provided for @useBiometricMessage.
  ///
  /// In en, this message translates to:
  /// **'You can open HaiBill with your fingerprint instead of typing the password every time. The password stays valid and you can always use it.'**
  String get useBiometricMessage;

  /// No description provided for @useBiometric.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get useBiometric;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your expenses'**
  String get setupTitle;

  /// No description provided for @setupMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a password to open HaiBill: your expenses and photos are encrypted with it. There\'s no way to recover it: remember it or save it in your password manager.'**
  String get setupMessage;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get repeatPassword;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get wrongPassword;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'HaiBill is locked'**
  String get lockedTitle;

  /// No description provided for @lockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to continue.'**
  String get lockedMessage;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts: try again in {seconds} s'**
  String tooManyAttempts(int seconds);

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @biometricPromptUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock HaiBill'**
  String get biometricPromptUnlock;

  /// No description provided for @biometricPromptConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm your fingerprint to unlock HaiBill'**
  String get biometricPromptConfirm;

  /// No description provided for @biometricUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Use password'**
  String get biometricUsePassword;

  /// No description provided for @ocrTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt reader'**
  String get ocrTitle;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @textCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get textCopied;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get takePhoto;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @ocrIntro.
  ///
  /// In en, this message translates to:
  /// **'The text is read with RapidOCR right on your phone, offline.'**
  String get ocrIntro;

  /// No description provided for @ocrLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String ocrLines(int count);

  /// No description provided for @ocrBoxes.
  ///
  /// In en, this message translates to:
  /// **'Boxes'**
  String get ocrBoxes;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'HaiBill {version} is available ({size})'**
  String updateAvailable(String version, String size);

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get updateLater;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}'**
  String updateTitle(String version);

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the update…'**
  String get updateDownloading;

  /// No description provided for @updateProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String updateProgress(String done, String total);

  /// No description provided for @updatePermission.
  ///
  /// In en, this message translates to:
  /// **'To install the update, Android asks you to allow HaiBill to install apps. You only need to do this once.'**
  String get updatePermission;

  /// No description provided for @updateAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get updateAllow;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'The Android installer opens: tap “Update” to finish. Your expenses and photos stay where they are.'**
  String get updateInstalling;

  /// No description provided for @updateErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection and try again.'**
  String get updateErrorNetwork;

  /// No description provided for @updateErrorCorrupted.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file does not match the published one and was discarded. Try again.'**
  String get updateErrorCorrupted;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @sectionUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get sectionUpdates;

  /// No description provided for @updateCheckOnStart.
  ///
  /// In en, this message translates to:
  /// **'Check at startup'**
  String get updateCheckOnStart;

  /// No description provided for @updateCheckOnStartHint.
  ///
  /// In en, this message translates to:
  /// **'Reads the available version from the Receipt website. None of your data is sent.'**
  String get updateCheckOnStartHint;

  /// No description provided for @updateCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get updateCheckNow;

  /// No description provided for @updateInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed version: {version}'**
  String updateInstalledVersion(String version);

  /// No description provided for @licenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get licenseTitle;

  /// No description provided for @licenseNotice.
  ///
  /// In en, this message translates to:
  /// **'{copyright}. Receipt is free software: you can use, change and redistribute it under the GNU GPL v3, with no warranty. Tap to read the licence and those of third-party software.'**
  String licenseNotice(String copyright);

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You already have the latest version'**
  String get updateUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t check for updates: are you online?'**
  String get updateCheckFailed;

  /// No description provided for @scanRecovered.
  ///
  /// In en, this message translates to:
  /// **'Android closed Receipt while you were taking the photo: here it is, reading it now.'**
  String get scanRecovered;

  /// No description provided for @chooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Go to month'**
  String get chooseMonth;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @updateConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic updates'**
  String get updateConsentTitle;

  /// No description provided for @updateConsentMessage.
  ///
  /// In en, this message translates to:
  /// **'Receipt runs entirely on your phone and does not collect your data. Should it check online for a new version every time it opens? It only reads the version number from the Receipt website. You can change your mind in Settings.'**
  String get updateConsentMessage;

  /// No description provided for @updateConsentNo.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get updateConsentNo;

  /// No description provided for @updateConsentYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, check'**
  String get updateConsentYes;

  /// No description provided for @dailyArt.
  ///
  /// In en, this message translates to:
  /// **'Painting of the day'**
  String get dailyArt;

  /// No description provided for @dailyArtHint.
  ///
  /// In en, this message translates to:
  /// **'A painting from The Metropolitan Museum of Art as the background, a new one every day out of 600 in the public domain. Downloads one image a day from Wikimedia Commons (about 0.7 MB); none of your data is sent.'**
  String get dailyArtHint;

  /// No description provided for @dailyArtDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading today\'s painting…'**
  String get dailyArtDownloading;

  /// No description provided for @dailyArtFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download today\'s painting: I\'ll try again when you come back to the app.'**
  String get dailyArtFailed;

  /// No description provided for @dailyArtToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {title}, {artist}. Tap the “i” at the top to learn more.'**
  String dailyArtToday(String title, String artist);

  /// No description provided for @paintingOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Today\'s painting'**
  String get paintingOfTheDay;

  /// No description provided for @paintingDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get paintingDate;

  /// No description provided for @paintingMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get paintingMedium;

  /// No description provided for @paintingDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get paintingDimensions;

  /// No description provided for @paintingCredit.
  ///
  /// In en, this message translates to:
  /// **'The Metropolitan Museum of Art, New York. {credit}'**
  String paintingCredit(String credit);

  /// No description provided for @paintingOpenMet.
  ///
  /// In en, this message translates to:
  /// **'The Met\'s page'**
  String get paintingOpenMet;

  /// No description provided for @paintingFromWikipedia.
  ///
  /// In en, this message translates to:
  /// **'From Wikipedia, article “{title}” (CC BY-SA 4.0)'**
  String paintingFromWikipedia(String title);

  /// No description provided for @paintingFromWikidata.
  ///
  /// In en, this message translates to:
  /// **'From Wikidata (CC0)'**
  String get paintingFromWikidata;

  /// No description provided for @paintingSources.
  ///
  /// In en, this message translates to:
  /// **'Artwork data: The Met Open Access and Wikidata (CC0). Image: Wikimedia Commons ({license}).'**
  String paintingSources(String license);

  /// No description provided for @paintingOpenWikipedia.
  ///
  /// In en, this message translates to:
  /// **'Wikipedia'**
  String get paintingOpenWikipedia;

  /// No description provided for @paintingOpenCommons.
  ///
  /// In en, this message translates to:
  /// **'Image on Commons'**
  String get paintingOpenCommons;

  /// No description provided for @dailyArtConsentMessage.
  ///
  /// In en, this message translates to:
  /// **'Would you like a painting from The Metropolitan Museum of Art as the background, a different one every day? Receipt downloads one image a day from Wikimedia Commons (about 0.7 MB) and sends none of your data. You can change your mind in Settings.'**
  String get dailyArtConsentMessage;

  /// No description provided for @dailyArtConsentInternet.
  ///
  /// In en, this message translates to:
  /// **'You chose not to let Receipt use the internet for updates. The painting of the day needs the internet: if you turn it on, the app will connect only to download today\'s image.'**
  String get dailyArtConsentInternet;

  /// No description provided for @dailyArtConsentYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, turn it on'**
  String get dailyArtConsentYes;

  /// No description provided for @dailyArtVisibility.
  ///
  /// In en, this message translates to:
  /// **'Painting visibility: {percent}%'**
  String dailyArtVisibility(String percent);

  /// No description provided for @backupNotZipNamed.
  ///
  /// In en, this message translates to:
  /// **'“{file}” is not a valid zip file.'**
  String backupNotZipNamed(String file);

  /// No description provided for @backupNotReceiptDetail.
  ///
  /// In en, this message translates to:
  /// **'“{file}” is not a HaiBill backup: {missing} not found. The zip contains: {found}.'**
  String backupNotReceiptDetail(String file, String missing, String found);

  /// No description provided for @lockedUpgradeMessage.
  ///
  /// In en, this message translates to:
  /// **'This time Receipt needs your password, not your fingerprint: from this version it uses it to encrypt your expenses and photos on the phone.'**
  String get lockedUpgradeMessage;

  /// No description provided for @biometricChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'The fingerprints on this phone have changed: enter your password, then you can turn the fingerprint back on.'**
  String get biometricChangedMessage;

  /// No description provided for @biometricConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep using your fingerprint?'**
  String get biometricConfirmTitle;

  /// No description provided for @biometricConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your expenses and photos are encrypted with your password. To open them with your fingerprint too, confirm it once.'**
  String get biometricConfirmMessage;

  /// No description provided for @exportPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm with your password'**
  String get exportPasswordTitle;

  /// No description provided for @exportPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'The exported file is not encrypted: anyone who opens it sees your expenses and photos. Your password is needed to create it.'**
  String get exportPasswordMessage;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @updateWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get updateWhatsNew;

  /// No description provided for @updateDownloadSize.
  ///
  /// In en, this message translates to:
  /// **'{size} download'**
  String updateDownloadSize(String size);

  /// No description provided for @islandTooltip.
  ///
  /// In en, this message translates to:
  /// **'Your island'**
  String get islandTooltip;

  /// No description provided for @islandTitle.
  ///
  /// In en, this message translates to:
  /// **'Island {year}'**
  String islandTitle(String year);

  /// No description provided for @islandHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get islandHowTitle;

  /// No description provided for @islandHowBody.
  ///
  /// In en, this message translates to:
  /// **'Every month you stay within your limits you can plant something on the island: you choose what and where.\n\nWhat counts is the total of the categories that have a limit: if one goes over but the others make up for it, the month still counts. You need at least one limit.\n\nThe month must be recorded as regularly as usual: not recording is not saving. The date of the expense counts, not when you enter it.\n\nThe limits of the 5th are the ones that count: if you change them later, for the island they apply from the next month.\n\nEvery year is a new island. If by the end of the year you have planted more than half of its spots, a surprise appears in the middle.'**
  String get islandHowBody;

  /// No description provided for @islandPreviousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year\'s island'**
  String get islandPreviousYear;

  /// No description provided for @islandNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year\'s island'**
  String get islandNextYear;

  /// No description provided for @islandPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have a plant to place} other{You have {count} plants to place}}'**
  String islandPendingCount(int count);

  /// No description provided for @islandChoosePlant.
  ///
  /// In en, this message translates to:
  /// **'Choose the plant for {month}'**
  String islandChoosePlant(String month);

  /// No description provided for @islandGiftNote.
  ///
  /// In en, this message translates to:
  /// **'The plant for {month} is a gift, to show how it works.'**
  String islandGiftNote(String month);

  /// No description provided for @islandTapSpot.
  ///
  /// In en, this message translates to:
  /// **'Tap a free spot on the island'**
  String get islandTapSpot;

  /// No description provided for @islandPlaced.
  ///
  /// In en, this message translates to:
  /// **'{plant} is on the island'**
  String islandPlaced(String plant);

  /// No description provided for @islandPlantFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t plant it: something changed, try again.'**
  String get islandPlantFailed;

  /// No description provided for @islandPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to plant?'**
  String get islandPickerTitle;

  /// No description provided for @islandGroupTree.
  ///
  /// In en, this message translates to:
  /// **'Trees'**
  String get islandGroupTree;

  /// No description provided for @islandGroupFruitTree.
  ///
  /// In en, this message translates to:
  /// **'Fruit trees'**
  String get islandGroupFruitTree;

  /// No description provided for @islandGroupConifer.
  ///
  /// In en, this message translates to:
  /// **'Conifers'**
  String get islandGroupConifer;

  /// No description provided for @islandGroupPalm.
  ///
  /// In en, this message translates to:
  /// **'Palms'**
  String get islandGroupPalm;

  /// No description provided for @islandGroupShrub.
  ///
  /// In en, this message translates to:
  /// **'Shrubs'**
  String get islandGroupShrub;

  /// No description provided for @islandGroupFlower.
  ///
  /// In en, this message translates to:
  /// **'Flowers'**
  String get islandGroupFlower;

  /// No description provided for @islandGroupSucculent.
  ///
  /// In en, this message translates to:
  /// **'Succulents'**
  String get islandGroupSucculent;

  /// No description provided for @islandBlooms.
  ///
  /// In en, this message translates to:
  /// **'Flowers {range}'**
  String islandBlooms(String range);

  /// No description provided for @islandFruits.
  ///
  /// In en, this message translates to:
  /// **'Fruit {range}'**
  String islandFruits(String range);

  /// No description provided for @islandFruitsAllYear.
  ///
  /// In en, this message translates to:
  /// **'Fruit all year'**
  String get islandFruitsAllYear;

  /// No description provided for @islandEvergreen.
  ///
  /// In en, this message translates to:
  /// **'Evergreen'**
  String get islandEvergreen;

  /// No description provided for @islandDeciduous.
  ///
  /// In en, this message translates to:
  /// **'Bare in winter'**
  String get islandDeciduous;

  /// No description provided for @islandGiftLabel.
  ///
  /// In en, this message translates to:
  /// **'gift'**
  String get islandGiftLabel;

  /// No description provided for @islandRewardProgress.
  ///
  /// In en, this message translates to:
  /// **'Plants: {planted} of {needed}. With {needed} by the end of the year, a surprise appears in the middle.'**
  String islandRewardProgress(int planted, int needed);

  /// No description provided for @islandRewardReady.
  ///
  /// In en, this message translates to:
  /// **'You made it: at the end of the year a surprise appears in the middle.'**
  String get islandRewardReady;

  /// No description provided for @islandRewardEarned.
  ///
  /// In en, this message translates to:
  /// **'This year\'s reward: {name}'**
  String islandRewardEarned(String name);

  /// No description provided for @islandRewardMissed.
  ///
  /// In en, this message translates to:
  /// **'No reward this year: it took {needed} plants.'**
  String islandRewardMissed(int needed);

  /// No description provided for @islandComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete island!'**
  String get islandComplete;

  /// No description provided for @islandCurrentMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} so far: {spent} of {limit}'**
  String islandCurrentMonth(String month, String spent, String limit);

  /// No description provided for @islandCurrentOver.
  ///
  /// In en, this message translates to:
  /// **'You\'re over the limits: no plant this month.'**
  String get islandCurrentOver;

  /// No description provided for @islandCurrentGap.
  ///
  /// In en, this message translates to:
  /// **'{days} days in a row without expenses: the most for the month is {max}.'**
  String islandCurrentGap(int days, int max);

  /// No description provided for @islandCurrentOk.
  ///
  /// In en, this message translates to:
  /// **'Recording regularly'**
  String get islandCurrentOk;

  /// No description provided for @islandNoLimits.
  ///
  /// In en, this message translates to:
  /// **'To plant you need at least one monthly limit: set one in Categories.'**
  String get islandNoLimits;

  /// No description provided for @islandNoLimitsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No limits count for the island this month: those set after the 5th count from {month}.'**
  String islandNoLimitsThisMonth(String month);

  /// No description provided for @islandMonthPending.
  ///
  /// In en, this message translates to:
  /// **'To plant'**
  String get islandMonthPending;

  /// No description provided for @islandMonthOver.
  ///
  /// In en, this message translates to:
  /// **'Over the limits: {spent} of {limit}'**
  String islandMonthOver(String spent, String limit);

  /// No description provided for @islandMonthNoLimits.
  ///
  /// In en, this message translates to:
  /// **'No limits'**
  String get islandMonthNoLimits;

  /// No description provided for @islandMonthNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded'**
  String get islandMonthNoRecords;

  /// No description provided for @islandMonthGap.
  ///
  /// In en, this message translates to:
  /// **'{days} days in a row without expenses'**
  String islandMonthGap(int days);

  /// No description provided for @islandMonthFew.
  ///
  /// In en, this message translates to:
  /// **'Few expenses recorded: {records}, {minimum} needed'**
  String islandMonthFew(int records, int minimum);

  /// No description provided for @islandMonthInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get islandMonthInProgress;

  /// No description provided for @islandLimitChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'For the island it counts from {month}'**
  String islandLimitChangeTitle(String month);

  /// No description provided for @islandLimitChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Limits changed after the 5th count for the island from the next month: for {month} the ones from the start of the month stay. Warnings use the new limit right away.'**
  String islandLimitChangeBody(String month);

  /// No description provided for @plantOak.
  ///
  /// In en, this message translates to:
  /// **'Oak'**
  String get plantOak;

  /// No description provided for @plantOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive tree'**
  String get plantOlive;

  /// No description provided for @plantMaple.
  ///
  /// In en, this message translates to:
  /// **'Maple'**
  String get plantMaple;

  /// No description provided for @plantBirch.
  ///
  /// In en, this message translates to:
  /// **'Birch'**
  String get plantBirch;

  /// No description provided for @plantWillow.
  ///
  /// In en, this message translates to:
  /// **'Weeping willow'**
  String get plantWillow;

  /// No description provided for @plantStonePine.
  ///
  /// In en, this message translates to:
  /// **'Stone pine'**
  String get plantStonePine;

  /// No description provided for @plantLemon.
  ///
  /// In en, this message translates to:
  /// **'Lemon tree'**
  String get plantLemon;

  /// No description provided for @plantOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange tree'**
  String get plantOrange;

  /// No description provided for @plantApple.
  ///
  /// In en, this message translates to:
  /// **'Apple tree'**
  String get plantApple;

  /// No description provided for @plantCherry.
  ///
  /// In en, this message translates to:
  /// **'Cherry tree'**
  String get plantCherry;

  /// No description provided for @plantAlmond.
  ///
  /// In en, this message translates to:
  /// **'Almond tree'**
  String get plantAlmond;

  /// No description provided for @plantFig.
  ///
  /// In en, this message translates to:
  /// **'Fig tree'**
  String get plantFig;

  /// No description provided for @plantFir.
  ///
  /// In en, this message translates to:
  /// **'Fir'**
  String get plantFir;

  /// No description provided for @plantCypress.
  ///
  /// In en, this message translates to:
  /// **'Cypress'**
  String get plantCypress;

  /// No description provided for @plantDatePalm.
  ///
  /// In en, this message translates to:
  /// **'Date palm'**
  String get plantDatePalm;

  /// No description provided for @plantFanPalm.
  ///
  /// In en, this message translates to:
  /// **'Dwarf fan palm'**
  String get plantFanPalm;

  /// No description provided for @plantLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get plantLavender;

  /// No description provided for @plantRosemary.
  ///
  /// In en, this message translates to:
  /// **'Rosemary'**
  String get plantRosemary;

  /// No description provided for @plantOleander.
  ///
  /// In en, this message translates to:
  /// **'Oleander'**
  String get plantOleander;

  /// No description provided for @plantHydrangea.
  ///
  /// In en, this message translates to:
  /// **'Hydrangea'**
  String get plantHydrangea;

  /// No description provided for @plantBougainvillea.
  ///
  /// In en, this message translates to:
  /// **'Bougainvillea'**
  String get plantBougainvillea;

  /// No description provided for @plantSunflower.
  ///
  /// In en, this message translates to:
  /// **'Sunflower'**
  String get plantSunflower;

  /// No description provided for @plantPoppy.
  ///
  /// In en, this message translates to:
  /// **'Poppy'**
  String get plantPoppy;

  /// No description provided for @plantDaisy.
  ///
  /// In en, this message translates to:
  /// **'Daisy'**
  String get plantDaisy;

  /// No description provided for @plantTulip.
  ///
  /// In en, this message translates to:
  /// **'Tulip'**
  String get plantTulip;

  /// No description provided for @plantRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get plantRose;

  /// No description provided for @plantIris.
  ///
  /// In en, this message translates to:
  /// **'Iris'**
  String get plantIris;

  /// No description provided for @plantJasmine.
  ///
  /// In en, this message translates to:
  /// **'Jasmine'**
  String get plantJasmine;

  /// No description provided for @plantPricklyPear.
  ///
  /// In en, this message translates to:
  /// **'Prickly pear'**
  String get plantPricklyPear;

  /// No description provided for @plantAgave.
  ///
  /// In en, this message translates to:
  /// **'Agave'**
  String get plantAgave;

  /// No description provided for @plantAloe.
  ///
  /// In en, this message translates to:
  /// **'Aloe'**
  String get plantAloe;

  /// No description provided for @plantCactus.
  ///
  /// In en, this message translates to:
  /// **'Cactus'**
  String get plantCactus;

  /// No description provided for @centerpieceLighthouse.
  ///
  /// In en, this message translates to:
  /// **'a lighthouse'**
  String get centerpieceLighthouse;

  /// No description provided for @centerpieceFountain.
  ///
  /// In en, this message translates to:
  /// **'a fountain'**
  String get centerpieceFountain;

  /// No description provided for @centerpieceTemple.
  ///
  /// In en, this message translates to:
  /// **'a small temple'**
  String get centerpieceTemple;

  /// No description provided for @centerpieceStatue.
  ///
  /// In en, this message translates to:
  /// **'a statue'**
  String get centerpieceStatue;

  /// No description provided for @centerpieceObelisk.
  ///
  /// In en, this message translates to:
  /// **'an obelisk'**
  String get centerpieceObelisk;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
