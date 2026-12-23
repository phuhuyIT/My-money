import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MyMoney'**
  String get appTitle;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @actionArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get actionArchive;

  /// No description provided for @actionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// No description provided for @commonNotes.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get commonNotes;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get commonTime;

  /// No description provided for @commonAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commonAmount;

  /// No description provided for @commonErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String commonErrorGeneric(String error);

  /// No description provided for @txTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txTypeExpense;

  /// No description provided for @txTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txTypeIncome;

  /// No description provided for @txTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get txTypeTransfer;

  /// No description provided for @txTypeAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Balance Adjustment'**
  String get txTypeAdjustment;

  /// No description provided for @txSummaryIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txSummaryIncome;

  /// No description provided for @txSummaryExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txSummaryExpense;

  /// No description provided for @txSummaryNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get txSummaryNet;

  /// No description provided for @txViewDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get txViewDaily;

  /// No description provided for @txViewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get txViewCalendar;

  /// No description provided for @txSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, categories, accounts...'**
  String get txSearchHint;

  /// No description provided for @txFilterAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get txFilterAccount;

  /// No description provided for @txFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txFilterCategory;

  /// No description provided for @txFilterAllAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get txFilterAllAccounts;

  /// No description provided for @txFilterAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get txFilterAllCategories;

  /// No description provided for @txEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this cycle'**
  String get txEmptyTitle;

  /// No description provided for @txEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to record an expense, income, or transfer.'**
  String get txEmptySubtitle;

  /// No description provided for @txDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions on this day'**
  String get txDayEmpty;

  /// No description provided for @txCyclePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous cycle'**
  String get txCyclePrevious;

  /// No description provided for @txCycleNext.
  ///
  /// In en, this message translates to:
  /// **'Next cycle'**
  String get txCycleNext;

  /// No description provided for @txCycleJumpCurrent.
  ///
  /// In en, this message translates to:
  /// **'Jump to current cycle'**
  String get txCycleJumpCurrent;

  /// No description provided for @txDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get txDeleteConfirmTitle;

  /// No description provided for @txDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove the transaction and recalculate account balances.'**
  String get txDeleteConfirmBody;

  /// No description provided for @fastEntryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Transaction'**
  String get fastEntryNewTitle;

  /// No description provided for @fastEntryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get fastEntryEditTitle;

  /// No description provided for @fastEntryAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get fastEntryAccount;

  /// No description provided for @fastEntryFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get fastEntryFromAccount;

  /// No description provided for @fastEntryToAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get fastEntryToAccount;

  /// No description provided for @fastEntryCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fastEntryCategory;

  /// No description provided for @fastEntrySelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get fastEntrySelectCategory;

  /// No description provided for @fastEntryNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get fastEntryNoteHint;

  /// No description provided for @fastEntryReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get fastEntryReceipt;

  /// No description provided for @fastEntryAttachReceipt.
  ///
  /// In en, this message translates to:
  /// **'Attach photo'**
  String get fastEntryAttachReceipt;

  /// No description provided for @fastEntryCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get fastEntryCamera;

  /// No description provided for @fastEntryGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get fastEntryGallery;

  /// No description provided for @fastEntryRemoveReceipt.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get fastEntryRemoveReceipt;

  /// No description provided for @fastEntryViewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get fastEntryViewReceipt;

  /// No description provided for @fastEntryReceiptLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to display receipt image.'**
  String get fastEntryReceiptLoadError;

  /// No description provided for @fastEntryValidationAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount greater than 0.'**
  String get fastEntryValidationAmount;

  /// No description provided for @fastEntryValidationAccounts.
  ///
  /// In en, this message translates to:
  /// **'Please select an account.'**
  String get fastEntryValidationAccounts;

  /// No description provided for @fastEntryValidationTransferSame.
  ///
  /// In en, this message translates to:
  /// **'Source and destination accounts must be different.'**
  String get fastEntryValidationTransferSame;

  /// No description provided for @fastEntryValidationCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category.'**
  String get fastEntryValidationCategory;

  /// No description provided for @fastEntryAdjustmentReadonlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustments cannot be converted to other types. You can delete this adjustment or create a new reconciliation.'**
  String get fastEntryAdjustmentReadonlyNotice;

  /// No description provided for @fastEntrySaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get fastEntrySaved;

  /// No description provided for @fastEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get fastEntryDeleted;

  /// No description provided for @categoryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Category'**
  String get categoryPickerTitle;

  /// No description provided for @categoryUseParent.
  ///
  /// In en, this message translates to:
  /// **'Use \"{name}\" directly'**
  String categoryUseParent(String name);

  /// No description provided for @accountsNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get accountsNetWorth;

  /// No description provided for @accountsAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get accountsAssets;

  /// No description provided for @accountsLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get accountsLiabilities;

  /// No description provided for @accountsQuickTransfer.
  ///
  /// In en, this message translates to:
  /// **'Quick Transfer'**
  String get accountsQuickTransfer;

  /// No description provided for @accountsAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get accountsAddAccount;

  /// No description provided for @accountsEditAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get accountsEditAccount;

  /// No description provided for @accountsGroupCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountsGroupCash;

  /// No description provided for @accountsGroupBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountsGroupBank;

  /// No description provided for @accountsGroupEwallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get accountsGroupEwallet;

  /// No description provided for @accountsGroupSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountsGroupSavings;

  /// No description provided for @accountsArchivedSection.
  ///
  /// In en, this message translates to:
  /// **'Archived Accounts ({count})'**
  String accountsArchivedSection(int count);

  /// No description provided for @accountsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active accounts yet. Add one to get started.'**
  String get accountsEmpty;

  /// No description provided for @accountFormName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accountFormName;

  /// No description provided for @accountFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Vietcombank, MoMo, Cash Wallet'**
  String get accountFormNameHint;

  /// No description provided for @accountFormNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Account name is required.'**
  String get accountFormNameRequired;

  /// No description provided for @accountFormGroup.
  ///
  /// In en, this message translates to:
  /// **'Account Group'**
  String get accountFormGroup;

  /// No description provided for @accountFormInitialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance (VND)'**
  String get accountFormInitialBalance;

  /// No description provided for @accountFormInitialBalanceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid whole VND amount.'**
  String get accountFormInitialBalanceInvalid;

  /// No description provided for @accountFormIncludeNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Include in Net Worth'**
  String get accountFormIncludeNetWorth;

  /// No description provided for @accountFormIncludeNetWorthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Count this account toward total Net Worth'**
  String get accountFormIncludeNetWorthSubtitle;

  /// No description provided for @accountFormColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get accountFormColor;

  /// No description provided for @accountFormIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get accountFormIcon;

  /// No description provided for @accountDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get accountDetailNotFound;

  /// No description provided for @accountDetailInitialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get accountDetailInitialBalance;

  /// No description provided for @accountDetailCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get accountDetailCurrentBalance;

  /// No description provided for @accountDetailExcludedNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Excluded from Net Worth'**
  String get accountDetailExcludedNetWorth;

  /// No description provided for @accountDetailReconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile Balance'**
  String get accountDetailReconcile;

  /// No description provided for @accountDetailTransactions.
  ///
  /// In en, this message translates to:
  /// **'Account Ledger'**
  String get accountDetailTransactions;

  /// No description provided for @accountDetailNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions for this account yet.'**
  String get accountDetailNoTransactions;

  /// No description provided for @reconcileTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconcile Balance'**
  String get reconcileTitle;

  /// No description provided for @reconcileCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current recorded balance'**
  String get reconcileCurrentBalance;

  /// No description provided for @reconcileTargetBalance.
  ///
  /// In en, this message translates to:
  /// **'Actual balance (VND)'**
  String get reconcileTargetBalance;

  /// No description provided for @reconcileDeltaPreview.
  ///
  /// In en, this message translates to:
  /// **'Adjustment entry: {delta}'**
  String reconcileDeltaPreview(String delta);

  /// No description provided for @reconcileNoChange.
  ///
  /// In en, this message translates to:
  /// **'Balance already matches actual amount.'**
  String get reconcileNoChange;

  /// No description provided for @reconcileNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (e.g. Cash count, bank interest)'**
  String get reconcileNoteHint;

  /// No description provided for @reconcileDefaultNote.
  ///
  /// In en, this message translates to:
  /// **'Balance reconciliation'**
  String get reconcileDefaultNote;

  /// No description provided for @reconcileSuccess.
  ///
  /// In en, this message translates to:
  /// **'Balance reconciled'**
  String get reconcileSuccess;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGeneralSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneralSection;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsLanguageVi.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get settingsLanguageVi;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsMonthStartDay.
  ///
  /// In en, this message translates to:
  /// **'Month Start Day'**
  String get settingsMonthStartDay;

  /// No description provided for @settingsMonthStartDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle starts on day {day} of each month'**
  String settingsMonthStartDaySubtitle(int day);

  /// No description provided for @settingsLedgerSection.
  ///
  /// In en, this message translates to:
  /// **'Ledger & Categories'**
  String get settingsLedgerSection;

  /// No description provided for @settingsManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage Categories'**
  String get settingsManageCategories;

  /// No description provided for @settingsManageCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Main categories & subcategories'**
  String get settingsManageCategoriesSubtitle;

  /// No description provided for @settingsUpcomingSection.
  ///
  /// In en, this message translates to:
  /// **'Tools & Integrations'**
  String get settingsUpcomingSection;

  /// No description provided for @settingsImportExport.
  ///
  /// In en, this message translates to:
  /// **'Realbyte Import & Export'**
  String get settingsImportExport;

  /// No description provided for @settingsImportExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import .xlsx/.csv backups & export ledger'**
  String get settingsImportExportSubtitle;

  /// No description provided for @settingsNotificationParser.
  ///
  /// In en, this message translates to:
  /// **'Notification Auto-Capture'**
  String get settingsNotificationParser;

  /// No description provided for @settingsNotificationParserSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bank notification regex rules & live tester (Android)'**
  String get settingsNotificationParserSubtitle;

  /// No description provided for @settingsCloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Google Drive Backup'**
  String get settingsCloudBackup;

  /// No description provided for @settingsCloudBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AES-256-GCM auto-backup & 1-tap restore'**
  String get settingsCloudBackupSubtitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesAddMain.
  ///
  /// In en, this message translates to:
  /// **'Add Main Category'**
  String get categoriesAddMain;

  /// No description provided for @categoriesAddSub.
  ///
  /// In en, this message translates to:
  /// **'Add Subcategory'**
  String get categoriesAddSub;

  /// No description provided for @categoriesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categoriesEdit;

  /// No description provided for @categoriesNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get categoriesNameEn;

  /// No description provided for @categoriesNameVi.
  ///
  /// In en, this message translates to:
  /// **'Name (Vietnamese)'**
  String get categoriesNameVi;

  /// No description provided for @categoriesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Both English and Vietnamese names are required.'**
  String get categoriesNameRequired;

  /// No description provided for @categoriesParentLabel.
  ///
  /// In en, this message translates to:
  /// **'Parent: {name}'**
  String categoriesParentLabel(String name);

  /// No description provided for @categoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories found.'**
  String get categoriesEmpty;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Inbox'**
  String get inboxTitle;

  /// No description provided for @inboxPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending drafts'**
  String inboxPendingCount(int count);

  /// No description provided for @inboxPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Android Notification Auto-Capture & Review Inbox will be enabled in Milestone 4.'**
  String get inboxPlaceholderBody;

  /// No description provided for @statsPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Interactive spending donut chart & 6/12-month cash flow bars will be built in Milestone 2.'**
  String get statsPlaceholderBody;

  /// No description provided for @budgetsPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Overall & category monthly budgets with subcategory rollups will be built in Milestone 2.'**
  String get budgetsPlaceholderBody;

  /// No description provided for @quickAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get quickAddTooltip;

  /// No description provided for @statsPeriodCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get statsPeriodCycle;

  /// No description provided for @statsPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get statsPeriodYear;

  /// No description provided for @statsPeriodCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get statsPeriodCustom;

  /// No description provided for @statsPickDateRange.
  ///
  /// In en, this message translates to:
  /// **'Choose date range'**
  String get statsPickDateRange;

  /// No description provided for @statsPreviousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get statsPreviousYear;

  /// No description provided for @statsNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get statsNextYear;

  /// No description provided for @statsCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get statsCategoryBreakdown;

  /// No description provided for @statsCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get statsCashFlow;

  /// No description provided for @statsCashFlow6M.
  ///
  /// In en, this message translates to:
  /// **'6M'**
  String get statsCashFlow6M;

  /// No description provided for @statsCashFlow12M.
  ///
  /// In en, this message translates to:
  /// **'12M'**
  String get statsCashFlow12M;

  /// No description provided for @statsUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get statsUncategorized;

  /// No description provided for @statsDirectCategory.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get statsDirectCategory;

  /// No description provided for @statsTxCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String statsTxCount(int count);

  /// No description provided for @statsEmptyExpense.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded in this period.'**
  String get statsEmptyExpense;

  /// No description provided for @statsEmptyIncome.
  ///
  /// In en, this message translates to:
  /// **'No income recorded in this period.'**
  String get statsEmptyIncome;

  /// No description provided for @statsDrilldownHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a category to inspect subcategories and transactions'**
  String get statsDrilldownHint;

  /// No description provided for @statsSubcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get statsSubcategories;

  /// No description provided for @statsAllInCategory.
  ///
  /// In en, this message translates to:
  /// **'All in category'**
  String get statsAllInCategory;

  /// No description provided for @budgetsOverallTitle.
  ///
  /// In en, this message translates to:
  /// **'Overall Monthly Budget'**
  String get budgetsOverallTitle;

  /// No description provided for @budgetsCategorySection.
  ///
  /// In en, this message translates to:
  /// **'Category Budgets'**
  String get budgetsCategorySection;

  /// No description provided for @budgetsAddBudget.
  ///
  /// In en, this message translates to:
  /// **'Add Budget'**
  String get budgetsAddBudget;

  /// No description provided for @budgetsEditBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get budgetsEditBudget;

  /// No description provided for @budgetsSetOverall.
  ///
  /// In en, this message translates to:
  /// **'Set Overall Budget'**
  String get budgetsSetOverall;

  /// No description provided for @budgetsTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget Target'**
  String get budgetsTargetLabel;

  /// No description provided for @budgetsOverallOption.
  ///
  /// In en, this message translates to:
  /// **'Overall (All Expenses)'**
  String get budgetsOverallOption;

  /// No description provided for @budgetsMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly Limit (VND)'**
  String get budgetsMonthlyLimit;

  /// No description provided for @budgetsSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budgetsSpent;

  /// No description provided for @budgetsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get budgetsRemaining;

  /// No description provided for @budgetsLeftAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetsLeftAmount(String amount);

  /// No description provided for @budgetsOverByAmount.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String budgetsOverByAmount(String amount);

  /// No description provided for @budgetsIncludesSubcategories.
  ///
  /// In en, this message translates to:
  /// **'Includes subcategories'**
  String get budgetsIncludesSubcategories;

  /// No description provided for @budgetsStatusSafe.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get budgetsStatusSafe;

  /// No description provided for @budgetsStatusWarning.
  ///
  /// In en, this message translates to:
  /// **'Near limit'**
  String get budgetsStatusWarning;

  /// No description provided for @budgetsStatusExceeded.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get budgetsStatusExceeded;

  /// No description provided for @budgetsNoOverall.
  ///
  /// In en, this message translates to:
  /// **'No overall monthly budget set yet.'**
  String get budgetsNoOverall;

  /// No description provided for @budgetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No category budgets yet'**
  String get budgetsEmptyTitle;

  /// No description provided for @budgetsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a monthly budget to track spending limits per main category.'**
  String get budgetsEmptySubtitle;

  /// No description provided for @budgetsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete budget?'**
  String get budgetsDeleteConfirmTitle;

  /// No description provided for @budgetsDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the budget limit. Your transactions are not affected.'**
  String get budgetsDeleteConfirmBody;

  /// No description provided for @budgetsValidationLimit.
  ///
  /// In en, this message translates to:
  /// **'Please enter a budget limit greater than 0.'**
  String get budgetsValidationLimit;

  /// No description provided for @budgetsSaved.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetsSaved;

  /// No description provided for @budgetsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted'**
  String get budgetsDeleted;

  /// No description provided for @importExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import & Export'**
  String get importExportTitle;

  /// No description provided for @importSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Realbyte Money Manager'**
  String get importSectionTitle;

  /// No description provided for @importSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Supports .xlsx and .csv exports. Transfer-Out rows map source and destination accounts automatically; duplicate rows are skipped via SHA-256 hash.'**
  String get importSectionSubtitle;

  /// No description provided for @importPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose .xlsx / .csv File'**
  String get importPickFile;

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview: {fileName}'**
  String importPreviewTitle(String fileName);

  /// No description provided for @importStatReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get importStatReady;

  /// No description provided for @importStatDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get importStatDuplicates;

  /// No description provided for @importStatErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get importStatErrors;

  /// No description provided for @importStatSkippedTransferIn.
  ///
  /// In en, this message translates to:
  /// **'Transfer-In skipped'**
  String get importStatSkippedTransferIn;

  /// No description provided for @importNewAccounts.
  ///
  /// In en, this message translates to:
  /// **'New accounts to create'**
  String get importNewAccounts;

  /// No description provided for @importNewCategories.
  ///
  /// In en, this message translates to:
  /// **'New categories to create'**
  String get importNewCategories;

  /// No description provided for @importRowErrors.
  ///
  /// In en, this message translates to:
  /// **'Rows with errors ({count})'**
  String importRowErrors(int count);

  /// No description provided for @importSampleRows.
  ///
  /// In en, this message translates to:
  /// **'Sample rows to import'**
  String get importSampleRows;

  /// No description provided for @importCommitButton.
  ///
  /// In en, this message translates to:
  /// **'Commit Import ({count})'**
  String importCommitButton(int count);

  /// No description provided for @importNothingToImport.
  ///
  /// In en, this message translates to:
  /// **'No new rows to import.'**
  String get importNothingToImport;

  /// No description provided for @importSuccessSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported} transactions ({duplicates} duplicates skipped, {accounts} new accounts, {categories} new categories).'**
  String importSuccessSummary(
    int imported,
    int duplicates,
    int accounts,
    int categories,
  );

  /// No description provided for @exportSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Ledger'**
  String get exportSectionTitle;

  /// No description provided for @exportSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export your transactions as Excel (.xlsx) or UTF-8 BOM CSV for Microsoft Excel compatibility.'**
  String get exportSectionSubtitle;

  /// No description provided for @exportScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get exportScopeAll;

  /// No description provided for @exportScopeCycle.
  ///
  /// In en, this message translates to:
  /// **'Current Cycle'**
  String get exportScopeCycle;

  /// No description provided for @exportXlsxButton.
  ///
  /// In en, this message translates to:
  /// **'Export Excel (.xlsx)'**
  String get exportXlsxButton;

  /// No description provided for @exportCsvButton.
  ///
  /// In en, this message translates to:
  /// **'Export CSV (UTF-8 BOM)'**
  String get exportCsvButton;

  /// No description provided for @exportShareSubject.
  ///
  /// In en, this message translates to:
  /// **'MyMoney Ledger Export'**
  String get exportShareSubject;

  /// No description provided for @importErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Row {row}: {message}'**
  String importErrorPrefix(int row, String message);

  /// No description provided for @inboxRulesButton.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get inboxRulesButton;

  /// No description provided for @inboxDismissAll.
  ///
  /// In en, this message translates to:
  /// **'Dismiss all'**
  String get inboxDismissAll;

  /// No description provided for @inboxDismissAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Dismiss all pending drafts?'**
  String get inboxDismissAllConfirmTitle;

  /// No description provided for @inboxDismissAllConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Pending notification drafts will be hidden from the inbox without modifying your ledger.'**
  String get inboxDismissAllConfirmBody;

  /// No description provided for @inboxPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Notification listener access is enabled.'**
  String get inboxPermissionGranted;

  /// No description provided for @inboxPermissionMissing.
  ///
  /// In en, this message translates to:
  /// **'Enable notification access so MyMoney can capture bank & e-wallet alerts.'**
  String get inboxPermissionMissing;

  /// No description provided for @inboxGrantAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant Access'**
  String get inboxGrantAccess;

  /// No description provided for @inboxSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get inboxSyncNow;

  /// No description provided for @inboxSyncedCount.
  ///
  /// In en, this message translates to:
  /// **'Captured {count} new notification drafts.'**
  String inboxSyncedCount(int count);

  /// No description provided for @inboxNonAndroidNotice.
  ///
  /// In en, this message translates to:
  /// **'Automatic notification capture is Android-only. You can still manage and test regex parser rules here.'**
  String get inboxNonAndroidNotice;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pending drafts'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Matched bank notifications will appear here for review before posting to your ledger.'**
  String get inboxEmptySubtitle;

  /// No description provided for @inboxApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get inboxApprove;

  /// No description provided for @inboxDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get inboxDismiss;

  /// No description provided for @inboxApproveSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve Draft'**
  String get inboxApproveSheetTitle;

  /// No description provided for @inboxApprovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Draft approved and added to ledger.'**
  String get inboxApprovedSuccess;

  /// No description provided for @rulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Parser Rules'**
  String get rulesTitle;

  /// No description provided for @rulesAddRule.
  ///
  /// In en, this message translates to:
  /// **'Add Rule'**
  String get rulesAddRule;

  /// No description provided for @rulesEditRule.
  ///
  /// In en, this message translates to:
  /// **'Edit Rule'**
  String get rulesEditRule;

  /// No description provided for @rulesPresetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter Bank Presets'**
  String get rulesPresetsTitle;

  /// No description provided for @rulesLiveTesterTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Regex Tester'**
  String get rulesLiveTesterTitle;

  /// No description provided for @rulesSamplePackage.
  ///
  /// In en, this message translates to:
  /// **'Sample Package Name'**
  String get rulesSamplePackage;

  /// No description provided for @rulesSampleText.
  ///
  /// In en, this message translates to:
  /// **'Sample Notification Text'**
  String get rulesSampleText;

  /// No description provided for @rulesTestNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No enabled rule matched this notification.'**
  String get rulesTestNoMatch;

  /// No description provided for @rulesTestMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched: {ruleName}'**
  String rulesTestMatched(String ruleName);

  /// No description provided for @rulesTestDedupHash.
  ///
  /// In en, this message translates to:
  /// **'60s dedup hash: {hash}'**
  String rulesTestDedupHash(String hash);

  /// No description provided for @rulesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No parser rules yet'**
  String get rulesEmptyTitle;

  /// No description provided for @rulesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a preset above or + to add a regex rule for your bank app.'**
  String get rulesEmptySubtitle;

  /// No description provided for @rulesFormName.
  ///
  /// In en, this message translates to:
  /// **'Rule Name'**
  String get rulesFormName;

  /// No description provided for @rulesFormPackage.
  ///
  /// In en, this message translates to:
  /// **'Android Package Name (or *)'**
  String get rulesFormPackage;

  /// No description provided for @rulesFormRegex.
  ///
  /// In en, this message translates to:
  /// **'Regex Pattern'**
  String get rulesFormRegex;

  /// No description provided for @rulesFormAmountGroup.
  ///
  /// In en, this message translates to:
  /// **'Amount Capture Group'**
  String get rulesFormAmountGroup;

  /// No description provided for @rulesFormNoteGroup.
  ///
  /// In en, this message translates to:
  /// **'Note Capture Group (optional)'**
  String get rulesFormNoteGroup;

  /// No description provided for @rulesFormDirectionMode.
  ///
  /// In en, this message translates to:
  /// **'Direction Mode'**
  String get rulesFormDirectionMode;

  /// No description provided for @rulesDirKeyword.
  ///
  /// In en, this message translates to:
  /// **'Keyword'**
  String get rulesDirKeyword;

  /// No description provided for @rulesDirSign.
  ///
  /// In en, this message translates to:
  /// **'Sign (+/-)'**
  String get rulesDirSign;

  /// No description provided for @rulesDirFixedExpense.
  ///
  /// In en, this message translates to:
  /// **'Always Expense'**
  String get rulesDirFixedExpense;

  /// No description provided for @rulesDirFixedIncome.
  ///
  /// In en, this message translates to:
  /// **'Always Income'**
  String get rulesDirFixedIncome;

  /// No description provided for @rulesFormIncomeKeywords.
  ///
  /// In en, this message translates to:
  /// **'Income Keywords (comma-separated)'**
  String get rulesFormIncomeKeywords;

  /// No description provided for @rulesFormExpenseKeywords.
  ///
  /// In en, this message translates to:
  /// **'Expense Keywords (comma-separated)'**
  String get rulesFormExpenseKeywords;

  /// No description provided for @rulesFormDefaultAccount.
  ///
  /// In en, this message translates to:
  /// **'Default Account (optional)'**
  String get rulesFormDefaultAccount;

  /// No description provided for @rulesFormDefaultCategory.
  ///
  /// In en, this message translates to:
  /// **'Default Category (optional)'**
  String get rulesFormDefaultCategory;

  /// No description provided for @rulesFormValidationRequired.
  ///
  /// In en, this message translates to:
  /// **'Rule name, package, and valid regex are required.'**
  String get rulesFormValidationRequired;

  /// No description provided for @rulesFormValidationRegex.
  ///
  /// In en, this message translates to:
  /// **'Invalid regex pattern: {error}'**
  String rulesFormValidationRegex(String error);

  /// No description provided for @rulesDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete parser rule?'**
  String get rulesDeleteConfirmTitle;

  /// No description provided for @rulesDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Existing drafts and transactions are not affected.'**
  String get rulesDeleteConfirmBody;

  /// No description provided for @rulesSaved.
  ///
  /// In en, this message translates to:
  /// **'Parser rule saved'**
  String get rulesSaved;

  /// No description provided for @widgetExpenseBtn.
  ///
  /// In en, this message translates to:
  /// **'+ Expense'**
  String get widgetExpenseBtn;

  /// No description provided for @widgetIncomeBtn.
  ///
  /// In en, this message translates to:
  /// **'+ Income'**
  String get widgetIncomeBtn;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup'**
  String get backupTitle;

  /// No description provided for @backupAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Google Drive Account'**
  String get backupAccountSection;

  /// No description provided for @backupSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Not signed in to Google Drive'**
  String get backupSignedOut;

  /// No description provided for @backupSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String backupSignedInAs(String email);

  /// No description provided for @backupSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get backupSignInButton;

  /// No description provided for @backupSignOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get backupSignOutButton;

  /// No description provided for @backupOAuthHint.
  ///
  /// In en, this message translates to:
  /// **'Uses Google Drive appDataFolder. Requires an Android OAuth Client ID for com.mymoney.app + SHA-1 (see docs/google-drive-setup.md).'**
  String get backupOAuthHint;

  /// No description provided for @backupEncryptionSection.
  ///
  /// In en, this message translates to:
  /// **'Encryption & Schedule'**
  String get backupEncryptionSection;

  /// No description provided for @backupPassphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup Passphrase'**
  String get backupPassphraseLabel;

  /// No description provided for @backupPassphraseHint.
  ///
  /// In en, this message translates to:
  /// **'Used for AES-256-GCM + PBKDF2 (100k iterations)'**
  String get backupPassphraseHint;

  /// No description provided for @backupPassphraseWarning.
  ///
  /// In en, this message translates to:
  /// **'Zero-knowledge encryption: if you forget this passphrase, backups cannot be decrypted.'**
  String get backupPassphraseWarning;

  /// No description provided for @backupPassphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a backup passphrase.'**
  String get backupPassphraseRequired;

  /// No description provided for @backupAutoToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Auto-Backup'**
  String get backupAutoToggleTitle;

  /// No description provided for @backupAutoToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs in the background on Android when connected'**
  String get backupAutoToggleSubtitle;

  /// No description provided for @backupAutoNonAndroid.
  ///
  /// In en, this message translates to:
  /// **'Background auto-backup scheduling is Android-only. Manual backup & restore work directly here.'**
  String get backupAutoNonAndroid;

  /// No description provided for @backupActionsSection.
  ///
  /// In en, this message translates to:
  /// **'Backup & 1-Tap Restore'**
  String get backupActionsSection;

  /// No description provided for @backupLastLocal.
  ///
  /// In en, this message translates to:
  /// **'Last local backup: {time}'**
  String backupLastLocal(String time);

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get backupNever;

  /// No description provided for @backupRemoteNone.
  ///
  /// In en, this message translates to:
  /// **'No backup found on Google Drive yet.'**
  String get backupRemoteNone;

  /// No description provided for @backupRemoteAvailable.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup available ({time})'**
  String backupRemoteAvailable(String time);

  /// No description provided for @backupRefreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get backupRefreshStatus;

  /// No description provided for @backupNowButton.
  ///
  /// In en, this message translates to:
  /// **'Back Up Now'**
  String get backupNowButton;

  /// No description provided for @backupRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'1-Tap Restore'**
  String get backupRestoreButton;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive?'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This replaces your local ledger with the encrypted Drive backup. A .bak safety copy is kept until the restored database passes integrity verification.'**
  String get backupRestoreConfirmBody;

  /// No description provided for @backupSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Backup complete ({receipts} new receipts uploaded).'**
  String backupSuccessMessage(int receipts);

  /// No description provided for @backupRestoreSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Restore complete ({transactions} transactions, {receipts} receipts restored).'**
  String backupRestoreSuccessMessage(int transactions, int receipts);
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
