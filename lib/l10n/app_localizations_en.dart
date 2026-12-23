// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MyMoney';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navStats => 'Stats';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionClose => 'Close';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionReset => 'Reset';

  @override
  String get actionArchive => 'Archive';

  @override
  String get actionRestore => 'Restore';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get commonAll => 'All';

  @override
  String get commonToday => 'Today';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonNotes => 'Note';

  @override
  String get commonDate => 'Date';

  @override
  String get commonTime => 'Time';

  @override
  String get commonAmount => 'Amount';

  @override
  String commonErrorGeneric(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get txTypeExpense => 'Expense';

  @override
  String get txTypeIncome => 'Income';

  @override
  String get txTypeTransfer => 'Transfer';

  @override
  String get txTypeAdjustment => 'Balance Adjustment';

  @override
  String get txSummaryIncome => 'Income';

  @override
  String get txSummaryExpense => 'Expense';

  @override
  String get txSummaryNet => 'Net';

  @override
  String get txViewDaily => 'Daily';

  @override
  String get txViewCalendar => 'Calendar';

  @override
  String get txSearchHint => 'Search notes, categories, accounts...';

  @override
  String get txFilterAccount => 'Account';

  @override
  String get txFilterCategory => 'Category';

  @override
  String get txFilterAllAccounts => 'All accounts';

  @override
  String get txFilterAllCategories => 'All categories';

  @override
  String get txEmptyTitle => 'No transactions in this cycle';

  @override
  String get txEmptySubtitle =>
      'Tap + to record an expense, income, or transfer.';

  @override
  String get txDayEmpty => 'No transactions on this day';

  @override
  String get txCyclePrevious => 'Previous cycle';

  @override
  String get txCycleNext => 'Next cycle';

  @override
  String get txCycleJumpCurrent => 'Jump to current cycle';

  @override
  String get txDeleteConfirmTitle => 'Delete transaction?';

  @override
  String get txDeleteConfirmBody =>
      'This will permanently remove the transaction and recalculate account balances.';

  @override
  String get fastEntryNewTitle => 'New Transaction';

  @override
  String get fastEntryEditTitle => 'Edit Transaction';

  @override
  String get fastEntryAccount => 'Account';

  @override
  String get fastEntryFromAccount => 'From Account';

  @override
  String get fastEntryToAccount => 'To Account';

  @override
  String get fastEntryCategory => 'Category';

  @override
  String get fastEntrySelectCategory => 'Select category';

  @override
  String get fastEntryNoteHint => 'Add a note (optional)';

  @override
  String get fastEntryReceipt => 'Receipt';

  @override
  String get fastEntryAttachReceipt => 'Attach photo';

  @override
  String get fastEntryCamera => 'Take photo';

  @override
  String get fastEntryGallery => 'Choose from gallery';

  @override
  String get fastEntryRemoveReceipt => 'Remove';

  @override
  String get fastEntryViewReceipt => 'View receipt';

  @override
  String get fastEntryReceiptLoadError => 'Unable to display receipt image.';

  @override
  String get fastEntryValidationAmount =>
      'Please enter an amount greater than 0.';

  @override
  String get fastEntryValidationAccounts => 'Please select an account.';

  @override
  String get fastEntryValidationTransferSame =>
      'Source and destination accounts must be different.';

  @override
  String get fastEntryValidationCategory => 'Please select a category.';

  @override
  String get fastEntryAdjustmentReadonlyNotice =>
      'Balance adjustments cannot be converted to other types. You can delete this adjustment or create a new reconciliation.';

  @override
  String get fastEntrySaved => 'Transaction saved';

  @override
  String get fastEntryDeleted => 'Transaction deleted';

  @override
  String get categoryPickerTitle => 'Choose Category';

  @override
  String categoryUseParent(String name) {
    return 'Use \"$name\" directly';
  }

  @override
  String get accountsNetWorth => 'Net Worth';

  @override
  String get accountsAssets => 'Assets';

  @override
  String get accountsLiabilities => 'Liabilities';

  @override
  String get accountsQuickTransfer => 'Quick Transfer';

  @override
  String get accountsAddAccount => 'Add Account';

  @override
  String get accountsEditAccount => 'Edit Account';

  @override
  String get accountsGroupCash => 'Cash';

  @override
  String get accountsGroupBank => 'Bank';

  @override
  String get accountsGroupEwallet => 'E-Wallet';

  @override
  String get accountsGroupSavings => 'Savings';

  @override
  String accountsArchivedSection(int count) {
    return 'Archived Accounts ($count)';
  }

  @override
  String get accountsEmpty => 'No active accounts yet. Add one to get started.';

  @override
  String get accountFormName => 'Account Name';

  @override
  String get accountFormNameHint => 'e.g. Vietcombank, MoMo, Cash Wallet';

  @override
  String get accountFormNameRequired => 'Account name is required.';

  @override
  String get accountFormGroup => 'Account Group';

  @override
  String get accountFormInitialBalance => 'Initial Balance (VND)';

  @override
  String get accountFormInitialBalanceInvalid =>
      'Enter a valid whole VND amount.';

  @override
  String get accountFormIncludeNetWorth => 'Include in Net Worth';

  @override
  String get accountFormIncludeNetWorthSubtitle =>
      'Count this account toward total Net Worth';

  @override
  String get accountFormColor => 'Color';

  @override
  String get accountFormIcon => 'Icon';

  @override
  String get accountDetailNotFound => 'Account not found';

  @override
  String get accountDetailInitialBalance => 'Initial Balance';

  @override
  String get accountDetailCurrentBalance => 'Current Balance';

  @override
  String get accountDetailExcludedNetWorth => 'Excluded from Net Worth';

  @override
  String get accountDetailReconcile => 'Reconcile Balance';

  @override
  String get accountDetailTransactions => 'Account Ledger';

  @override
  String get accountDetailNoTransactions =>
      'No transactions for this account yet.';

  @override
  String get reconcileTitle => 'Reconcile Balance';

  @override
  String get reconcileCurrentBalance => 'Current recorded balance';

  @override
  String get reconcileTargetBalance => 'Actual balance (VND)';

  @override
  String reconcileDeltaPreview(String delta) {
    return 'Adjustment entry: $delta';
  }

  @override
  String get reconcileNoChange => 'Balance already matches actual amount.';

  @override
  String get reconcileNoteHint => 'Reason (e.g. Cash count, bank interest)';

  @override
  String get reconcileDefaultNote => 'Balance reconciliation';

  @override
  String get reconcileSuccess => 'Balance reconciled';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneralSection => 'General';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsMonthStartDay => 'Month Start Day';

  @override
  String settingsMonthStartDaySubtitle(int day) {
    return 'Cycle starts on day $day of each month';
  }

  @override
  String get settingsLedgerSection => 'Ledger & Categories';

  @override
  String get settingsManageCategories => 'Manage Categories';

  @override
  String get settingsManageCategoriesSubtitle =>
      'Main categories & subcategories';

  @override
  String get settingsUpcomingSection => 'Tools & Integrations';

  @override
  String get settingsImportExport => 'Realbyte Import & Export';

  @override
  String get settingsImportExportSubtitle =>
      'Import .xlsx/.csv backups & export ledger';

  @override
  String get settingsNotificationParser => 'Notification Auto-Capture';

  @override
  String get settingsNotificationParserSubtitle =>
      'Bank notification regex rules & live tester (Android)';

  @override
  String get settingsCloudBackup => 'Encrypted Google Drive Backup';

  @override
  String get settingsCloudBackupSubtitle =>
      'AES-256-GCM auto-backup & 1-tap restore';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesAddMain => 'Add Main Category';

  @override
  String get categoriesAddSub => 'Add Subcategory';

  @override
  String get categoriesEdit => 'Edit Category';

  @override
  String get categoriesNameEn => 'Name (English)';

  @override
  String get categoriesNameVi => 'Name (Vietnamese)';

  @override
  String get categoriesNameRequired =>
      'Both English and Vietnamese names are required.';

  @override
  String categoriesParentLabel(String name) {
    return 'Parent: $name';
  }

  @override
  String get categoriesEmpty => 'No categories found.';

  @override
  String get inboxTitle => 'Review Inbox';

  @override
  String inboxPendingCount(int count) {
    return '$count pending drafts';
  }

  @override
  String get inboxPlaceholderBody =>
      'Android Notification Auto-Capture & Review Inbox will be enabled in Milestone 4.';

  @override
  String get statsPlaceholderBody =>
      'Interactive spending donut chart & 6/12-month cash flow bars will be built in Milestone 2.';

  @override
  String get budgetsPlaceholderBody =>
      'Overall & category monthly budgets with subcategory rollups will be built in Milestone 2.';

  @override
  String get quickAddTooltip => 'Add transaction';

  @override
  String get statsPeriodCycle => 'Cycle';

  @override
  String get statsPeriodYear => 'Year';

  @override
  String get statsPeriodCustom => 'Custom';

  @override
  String get statsPickDateRange => 'Choose date range';

  @override
  String get statsPreviousYear => 'Previous year';

  @override
  String get statsNextYear => 'Next year';

  @override
  String get statsCategoryBreakdown => 'Category Breakdown';

  @override
  String get statsCashFlow => 'Cash Flow';

  @override
  String get statsCashFlow6M => '6M';

  @override
  String get statsCashFlow12M => '12M';

  @override
  String get statsUncategorized => 'Uncategorized';

  @override
  String get statsDirectCategory => 'Direct';

  @override
  String statsTxCount(int count) {
    return '$count transactions';
  }

  @override
  String get statsEmptyExpense => 'No spending recorded in this period.';

  @override
  String get statsEmptyIncome => 'No income recorded in this period.';

  @override
  String get statsDrilldownHint =>
      'Tap a category to inspect subcategories and transactions';

  @override
  String get statsSubcategories => 'Subcategories';

  @override
  String get statsAllInCategory => 'All in category';

  @override
  String get budgetsOverallTitle => 'Overall Monthly Budget';

  @override
  String get budgetsCategorySection => 'Category Budgets';

  @override
  String get budgetsAddBudget => 'Add Budget';

  @override
  String get budgetsEditBudget => 'Edit Budget';

  @override
  String get budgetsSetOverall => 'Set Overall Budget';

  @override
  String get budgetsTargetLabel => 'Budget Target';

  @override
  String get budgetsOverallOption => 'Overall (All Expenses)';

  @override
  String get budgetsMonthlyLimit => 'Monthly Limit (VND)';

  @override
  String get budgetsSpent => 'Spent';

  @override
  String get budgetsRemaining => 'Remaining';

  @override
  String budgetsLeftAmount(String amount) {
    return '$amount left';
  }

  @override
  String budgetsOverByAmount(String amount) {
    return 'Over by $amount';
  }

  @override
  String get budgetsIncludesSubcategories => 'Includes subcategories';

  @override
  String get budgetsStatusSafe => 'On track';

  @override
  String get budgetsStatusWarning => 'Near limit';

  @override
  String get budgetsStatusExceeded => 'Over budget';

  @override
  String get budgetsNoOverall => 'No overall monthly budget set yet.';

  @override
  String get budgetsEmptyTitle => 'No category budgets yet';

  @override
  String get budgetsEmptySubtitle =>
      'Add a monthly budget to track spending limits per main category.';

  @override
  String get budgetsDeleteConfirmTitle => 'Delete budget?';

  @override
  String get budgetsDeleteConfirmBody =>
      'This removes the budget limit. Your transactions are not affected.';

  @override
  String get budgetsValidationLimit =>
      'Please enter a budget limit greater than 0.';

  @override
  String get budgetsSaved => 'Budget saved';

  @override
  String get budgetsDeleted => 'Budget deleted';

  @override
  String get importExportTitle => 'Import & Export';

  @override
  String get importSectionTitle => 'Import from Realbyte Money Manager';

  @override
  String get importSectionSubtitle =>
      'Supports .xlsx and .csv exports. Transfer-Out rows map source and destination accounts automatically; duplicate rows are skipped via SHA-256 hash.';

  @override
  String get importPickFile => 'Choose .xlsx / .csv File';

  @override
  String importPreviewTitle(String fileName) {
    return 'Preview: $fileName';
  }

  @override
  String get importStatReady => 'Ready';

  @override
  String get importStatDuplicates => 'Duplicates';

  @override
  String get importStatErrors => 'Errors';

  @override
  String get importStatSkippedTransferIn => 'Transfer-In skipped';

  @override
  String get importNewAccounts => 'New accounts to create';

  @override
  String get importNewCategories => 'New categories to create';

  @override
  String importRowErrors(int count) {
    return 'Rows with errors ($count)';
  }

  @override
  String get importSampleRows => 'Sample rows to import';

  @override
  String importCommitButton(int count) {
    return 'Commit Import ($count)';
  }

  @override
  String get importNothingToImport => 'No new rows to import.';

  @override
  String importSuccessSummary(
    int imported,
    int duplicates,
    int accounts,
    int categories,
  ) {
    return 'Imported $imported transactions ($duplicates duplicates skipped, $accounts new accounts, $categories new categories).';
  }

  @override
  String get exportSectionTitle => 'Export Ledger';

  @override
  String get exportSectionSubtitle =>
      'Export your transactions as Excel (.xlsx) or UTF-8 BOM CSV for Microsoft Excel compatibility.';

  @override
  String get exportScopeAll => 'All Time';

  @override
  String get exportScopeCycle => 'Current Cycle';

  @override
  String get exportXlsxButton => 'Export Excel (.xlsx)';

  @override
  String get exportCsvButton => 'Export CSV (UTF-8 BOM)';

  @override
  String get exportShareSubject => 'MyMoney Ledger Export';

  @override
  String importErrorPrefix(int row, String message) {
    return 'Row $row: $message';
  }

  @override
  String get inboxRulesButton => 'Rules';

  @override
  String get inboxDismissAll => 'Dismiss all';

  @override
  String get inboxDismissAllConfirmTitle => 'Dismiss all pending drafts?';

  @override
  String get inboxDismissAllConfirmBody =>
      'Pending notification drafts will be hidden from the inbox without modifying your ledger.';

  @override
  String get inboxPermissionGranted =>
      'Notification listener access is enabled.';

  @override
  String get inboxPermissionMissing =>
      'Enable notification access so MyMoney can capture bank & e-wallet alerts.';

  @override
  String get inboxGrantAccess => 'Grant Access';

  @override
  String get inboxSyncNow => 'Sync Now';

  @override
  String inboxSyncedCount(int count) {
    return 'Captured $count new notification drafts.';
  }

  @override
  String get inboxNonAndroidNotice =>
      'Automatic notification capture is Android-only. You can still manage and test regex parser rules here.';

  @override
  String get inboxEmptyTitle => 'No pending drafts';

  @override
  String get inboxEmptySubtitle =>
      'Matched bank notifications will appear here for review before posting to your ledger.';

  @override
  String get inboxApprove => 'Approve';

  @override
  String get inboxDismiss => 'Dismiss';

  @override
  String get inboxApproveSheetTitle => 'Approve Draft';

  @override
  String get inboxApprovedSuccess => 'Draft approved and added to ledger.';

  @override
  String get rulesTitle => 'Parser Rules';

  @override
  String get rulesAddRule => 'Add Rule';

  @override
  String get rulesEditRule => 'Edit Rule';

  @override
  String get rulesPresetsTitle => 'Starter Bank Presets';

  @override
  String get rulesLiveTesterTitle => 'Live Regex Tester';

  @override
  String get rulesSamplePackage => 'Sample Package Name';

  @override
  String get rulesSampleText => 'Sample Notification Text';

  @override
  String get rulesTestNoMatch => 'No enabled rule matched this notification.';

  @override
  String rulesTestMatched(String ruleName) {
    return 'Matched: $ruleName';
  }

  @override
  String rulesTestDedupHash(String hash) {
    return '60s dedup hash: $hash';
  }

  @override
  String get rulesEmptyTitle => 'No parser rules yet';

  @override
  String get rulesEmptySubtitle =>
      'Tap a preset above or + to add a regex rule for your bank app.';

  @override
  String get rulesFormName => 'Rule Name';

  @override
  String get rulesFormPackage => 'Android Package Name (or *)';

  @override
  String get rulesFormRegex => 'Regex Pattern';

  @override
  String get rulesFormAmountGroup => 'Amount Capture Group';

  @override
  String get rulesFormNoteGroup => 'Note Capture Group (optional)';

  @override
  String get rulesFormDirectionMode => 'Direction Mode';

  @override
  String get rulesDirKeyword => 'Keyword';

  @override
  String get rulesDirSign => 'Sign (+/-)';

  @override
  String get rulesDirFixedExpense => 'Always Expense';

  @override
  String get rulesDirFixedIncome => 'Always Income';

  @override
  String get rulesFormIncomeKeywords => 'Income Keywords (comma-separated)';

  @override
  String get rulesFormExpenseKeywords => 'Expense Keywords (comma-separated)';

  @override
  String get rulesFormDefaultAccount => 'Default Account (optional)';

  @override
  String get rulesFormDefaultCategory => 'Default Category (optional)';

  @override
  String get rulesFormValidationRequired =>
      'Rule name, package, and valid regex are required.';

  @override
  String rulesFormValidationRegex(String error) {
    return 'Invalid regex pattern: $error';
  }

  @override
  String get rulesDeleteConfirmTitle => 'Delete parser rule?';

  @override
  String get rulesDeleteConfirmBody =>
      'Existing drafts and transactions are not affected.';

  @override
  String get rulesSaved => 'Parser rule saved';

  @override
  String get widgetExpenseBtn => '+ Expense';

  @override
  String get widgetIncomeBtn => '+ Income';

  @override
  String get backupTitle => 'Cloud Backup';

  @override
  String get backupAccountSection => 'Google Drive Account';

  @override
  String get backupSignedOut => 'Not signed in to Google Drive';

  @override
  String backupSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get backupSignInButton => 'Sign in with Google';

  @override
  String get backupSignOutButton => 'Sign out';

  @override
  String get backupOAuthHint =>
      'Uses Google Drive appDataFolder. Requires an Android OAuth Client ID for com.mymoney.app + SHA-1 (see docs/google-drive-setup.md).';

  @override
  String get backupEncryptionSection => 'Encryption & Schedule';

  @override
  String get backupPassphraseLabel => 'Backup Passphrase';

  @override
  String get backupPassphraseHint =>
      'Used for AES-256-GCM + PBKDF2 (100k iterations)';

  @override
  String get backupPassphraseWarning =>
      'Zero-knowledge encryption: if you forget this passphrase, backups cannot be decrypted.';

  @override
  String get backupPassphraseRequired => 'Please enter a backup passphrase.';

  @override
  String get backupAutoToggleTitle => 'Daily Auto-Backup';

  @override
  String get backupAutoToggleSubtitle =>
      'Runs in the background on Android when connected';

  @override
  String get backupAutoNonAndroid =>
      'Background auto-backup scheduling is Android-only. Manual backup & restore work directly here.';

  @override
  String get backupActionsSection => 'Backup & 1-Tap Restore';

  @override
  String backupLastLocal(String time) {
    return 'Last local backup: $time';
  }

  @override
  String get backupNever => 'Never';

  @override
  String get backupRemoteNone => 'No backup found on Google Drive yet.';

  @override
  String backupRemoteAvailable(String time) {
    return 'Cloud backup available ($time)';
  }

  @override
  String get backupRefreshStatus => 'Refresh status';

  @override
  String get backupNowButton => 'Back Up Now';

  @override
  String get backupRestoreButton => '1-Tap Restore';

  @override
  String get backupRestoreConfirmTitle => 'Restore from Google Drive?';

  @override
  String get backupRestoreConfirmBody =>
      'This replaces your local ledger with the encrypted Drive backup. A .bak safety copy is kept until the restored database passes integrity verification.';

  @override
  String backupSuccessMessage(int receipts) {
    return 'Backup complete ($receipts new receipts uploaded).';
  }

  @override
  String backupRestoreSuccessMessage(int transactions, int receipts) {
    return 'Restore complete ($transactions transactions, $receipts receipts restored).';
  }
}
