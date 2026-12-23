# MyMoney — Milestone Implementation Plan

Check off `[x]` as each task and its verification pass.

---

## Milestone 0 — Toolchain, Bootstrap & Multi-Agent Workspace
- [x] Install Temurin JDK 17, Android SDK CLI tools (API 35 & 36), and Flutter 3.50.4 into `/home/mjphuhuy/.local/opt/`
- [x] Configure `com.mymoney.app`, `pubspec.yaml` dependencies (`workmanager ^0.10.10`), `l10n.yaml`, and starter ARB files (`app_en.arb`, `app_vi.arb`)
- [x] Implement core utilities: `lib/core/theme/app_theme.dart`, `lib/core/utils/currency_formatter.dart`, `lib/core/utils/cycle_date_utils.dart`, `lib/core/utils/calculator_engine.dart`, `lib/core/constants/default_seed_data.dart`
- [x] Create `scripts/env.sh`, `AGENTS.md`, `docs/SPEC.md`, `docs/PLAN.md`, `docs/PROGRESS.md`, `docs/CHATGPT_PROMPT.md`, `docs/google-drive-setup.md`, and `README.md`
- [x] Update `test/widget_test.dart`, verify `flutter analyze`, `flutter test`, and `flutter build apk --debug`
- [x] Initialize git repository on `main` and commit Milestone 0

---

## Milestone 1 — Double-Entry Ledger, Accounts, Fast Entry & Transactions
- [x] Implement Drift schema & codegen (`lib/data/db/app_database.dart` + `app_database.g.dart`) for `Accounts`, `Categories`, `Transactions`, `Budgets`, `ParserRules`, `NotificationDrafts`
- [x] Implement idempotent starter seeding (`DefaultSeedData`) and `AppDatabase.forTesting(...)`
- [x] Implement repositories & Riverpod providers (account balances, net worth, cycle transactions, category tree, settings: `locale`, `themeMode`, `monthStartDay`)
- [x] Implement `GoRouter` shell (`lib/core/router/app_router.dart`, `lib/app.dart`) with 4 tabs + center `+` FAB + Review Inbox badge + Settings + deep-link `/quick-add`
- [x] Build Fast Entry Bottom Sheet (`lib/features/transactions/presentation/fast_entry_sheet.dart`) with `Expense | Income | Transfer`, calculator keypad with `000`, 2-level category picker, receipt compression + zoom viewer
- [x] Build Transactions Tab (`lib/features/transactions/presentation/transactions_screen.dart`) with Daily List, Calendar View (`table_calendar`), cycle switcher, and search/filter
- [x] Build Accounts Tab (`lib/features/accounts/presentation/accounts_screen.dart`) with Net Worth card, grouped accounts, Quick Transfer, Account Detail ledger, and Reconcile Balance adjustment
- [x] Write & pass unit tests: `test/core/calculator_engine_test.dart`, `test/core/cycle_date_utils_test.dart`, `test/data/double_entry_ledger_test.dart`

---

## Milestone 2 — Stats & Category Budgets
- [ ] Build Stats Tab (`lib/features/stats/presentation/stats_screen.dart`) with `fl_chart` category Donut chart (parent rollup + subcategory drill-down) and 6/12-month Cash Flow bar chart
- [ ] Build Budgets Tab (`lib/features/budgets/presentation/budgets_screen.dart`) with Overall & Per-Category budgets, subcategory rollup, green/amber/red progress bars, and CRUD modal
- [ ] Write & pass `test/data/stats_and_budgets_test.dart`

---

## Milestone 3 — Realbyte Import & Excel/CSV Export
- [ ] Build `lib/features/import_export/data/realbyte_import_service.dart` (`.xlsx` & `.csv`, `Transfer-Out` account-pair mapping, SHA-256 `dedupHash`, dry-run `ImportPreview`, atomic `commitImport`)
- [ ] Build `lib/features/import_export/data/ledger_export_service.dart` (`.xlsx` & UTF-8 BOM `.csv` + `share_plus`)
- [ ] Build `lib/features/import_export/presentation/import_export_screen.dart`
- [ ] Write & pass `test/features/realbyte_import_export_test.dart`

---

## Milestone 4 — Android Notification Parser Inbox & Home Screen Widget
- [ ] Implement Android Kotlin `MoneyNotificationListenerService.kt` + `MainActivity.kt` (`MethodChannel` + `EventChannel` + persisted queue) + `AndroidManifest.xml` service declaration
- [ ] Implement Dart `lib/features/inbox/data/notification_regex_engine.dart` (VND number parsing, direction modes, 60s dedup) guarded by `Platform.isAndroid` for native bridge
- [ ] Build Review Inbox (`lib/features/inbox/presentation/inbox_screen.dart`) and Rule Manager + Live Tester (`lib/features/inbox/presentation/parser_rules_screen.dart`)
- [ ] Implement Android Home Screen Quick-Add Widget (`MoneyHomeWidgetProvider.kt`, XML layout/info, `home_widget` updates + `mymoney://quick-add` deep links)
- [ ] Write & pass `test/features/notification_regex_engine_test.dart` and verify `flutter build apk --debug`

---

## Milestone 5 — Encrypted Google Drive Auto-Backup & 1-Tap Restore
- [ ] Build `lib/features/backup/data/backup_crypto_service.dart` (`MYM1`, PBKDF2-HMAC-SHA256 100k, AES-256-GCM)
- [ ] Build `lib/features/backup/data/google_drive_backup_service.dart` (`VACUUM INTO`, incremental receipts in `appDataFolder`, safe `.bak` rollback restore, `workmanager` background scheduling)
- [ ] Build `lib/features/backup/presentation/backup_screen.dart`
- [ ] Write & pass `test/features/backup_crypto_service_test.dart`

---

## Milestone 6 — Localization Polish, Full Verification & Release APK
- [ ] Audit & complete all VI / EN strings in `lib/l10n/app_en.arb` and `lib/l10n/app_vi.arb`
- [ ] Add widget test for main navigation shell & Fast Entry calculator flow in `test/widget_test.dart`
- [ ] Pass `flutter gen-l10n`, `flutter analyze` (0 errors), `flutter test`, `flutter build apk --debug`, and `flutter build apk --release`
- [ ] Finalize `README.md` with exact build/install/SHA-1 instructions
