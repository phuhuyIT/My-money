# MyMoney — Progress & Handoff Board

- **Active Milestone:** Milestone 5 complete — **Next Up: Milestone 6 (Final Polish & Release APK)**
- **Workspace Path:** `/home/mjphuhuy/src/My money`
- **Package / App ID:** `my_money` / `com.mymoney.app`

---

## Current Inventory (What Exists Right Now)
- **Toolchains installed:** JDK 17 (`/home/mjphuhuy/.local/opt/jdk-17`), Android SDK API 35 & 36 (`/home/mjphuhuy/.local/opt/android-sdk`), Flutter 3.50.4 / Dart 3.14.4 (`/home/mjphuhuy/.local/opt/flutter`).
- **Environment helper:** `scripts/env.sh` (includes `NO_PROXY="127.0.0.1,localhost"` for local test WebSockets)
- **Verified Baseline:** `flutter gen-l10n` (clean), `flutter analyze` (`No issues found!`), `flutter test` (`+36: All tests passed!`), `flutter build apk --debug` (`app-debug.apk` built cleanly at Milestone 4)
- **Docs & Agent Guides:** `AGENTS.md`, `README.md`, `docs/SPEC.md`, `docs/PLAN.md`, `docs/PROGRESS.md`, `docs/CHATGPT_PROMPT.md`, `docs/google-drive-setup.md`
- **Config:** `pubspec.yaml` (`sqlite3` in `dev_dependencies` for Linux test override), `l10n.yaml`, `analysis_options.yaml`, `.gitignore` (ignores `.tool_cache/`)
- **Android config & Kotlin:**
  - `android/app/build.gradle.kts` (`com.mymoney.app`, `minSdk = 24`)
  - `android/app/src/main/AndroidManifest.xml` (deep links `mymoney://quick-add`, `MoneyNotificationListenerService`, `MoneyHomeWidgetProvider`)
  - `android/app/src/main/kotlin/com/mymoney/app/MainActivity.kt` (`MethodChannel` + `EventChannel`)
  - `android/app/src/main/kotlin/com/mymoney/app/MoneyNotificationListenerService.kt` (persisted 200-event queue)
  - `android/app/src/main/kotlin/com/mymoney/app/MoneyHomeWidgetProvider.kt` + `res/layout/money_home_widget.xml`, `res/xml/money_home_widget_info.xml`, `res/drawable/widget_*.xml`
- **Core Dart code:**
  - `lib/main.dart`, `lib/app.dart` (`MyMoneyApp`)
  - `lib/l10n/app_en.arb`, `lib/l10n/app_vi.arb`, `lib/core/l10n/l10n_extensions.dart`
  - `lib/core/theme/app_theme.dart`
  - `lib/core/utils/currency_formatter.dart`, `lib/core/utils/cycle_date_utils.dart`, `lib/core/utils/calculator_engine.dart`
  - `lib/core/constants/default_seed_data.dart`
  - `lib/core/router/app_router.dart`, `lib/core/widgets/app_shell_scaffold.dart`, `lib/core/widgets/app_shell_actions.dart`
- **Data & Providers:**
  - `lib/data/db/app_database.dart` + `lib/data/db/app_database.g.dart`
  - `lib/data/models/ledger_models.dart`, `lib/data/models/stats_budget_models.dart`
  - `lib/data/repositories/accounts_repository.dart`, `lib/data/repositories/categories_repository.dart`, `lib/data/repositories/transactions_repository.dart`, `lib/data/repositories/stats_repository.dart`, `lib/data/repositories/budgets_repository.dart`
  - `lib/data/services/receipt_storage_service.dart`
  - `lib/providers/app_settings_provider.dart`, `lib/providers/database_providers.dart`, `lib/providers/ledger_providers.dart`, `lib/providers/stats_budget_providers.dart`, `lib/providers/inbox_providers.dart`
- **Features UI & Services:**
  - Transactions & Fast Entry: `lib/features/transactions/presentation/transactions_screen.dart`, `fast_entry_sheet.dart`, `category_picker_sheet.dart`, `receipt_viewer_screen.dart`, `widgets/transaction_tile.dart`
  - Stats: `lib/features/stats/presentation/stats_screen.dart`, `category_drilldown_sheet.dart`
  - Accounts: `lib/features/accounts/presentation/accounts_screen.dart`, `account_detail_screen.dart`, `account_form_sheet.dart`, `reconcile_balance_dialog.dart`
  - Budgets: `lib/features/budgets/presentation/budgets_screen.dart`, `budget_form_sheet.dart`
  - Import & Export: `lib/features/import_export/data/realbyte_import_service.dart`, `ledger_export_service.dart`, `lib/features/import_export/presentation/import_export_screen.dart`
  - Inbox & Parser Rules: `lib/features/inbox/data/notification_regex_engine.dart`, `inbox_repository.dart`, `android_notification_bridge.dart`, `home_widget_sync_service.dart`, `lib/features/inbox/presentation/inbox_screen.dart`, `parser_rules_screen.dart`
  - Cloud Backup: `lib/features/backup/data/backup_crypto_service.dart`, `google_drive_backup_service.dart`, `lib/features/backup/presentation/backup_screen.dart`
  - Settings & Categories: `lib/features/settings/presentation/settings_screen.dart`, `categories_screen.dart`
- **Tests:**
  - `test/helpers/test_sqlite.dart`
  - `test/core/calculator_engine_test.dart`, `test/core/cycle_date_utils_test.dart`
  - `test/data/double_entry_ledger_test.dart`, `test/data/stats_and_budgets_test.dart`
  - `test/features/realbyte_import_export_test.dart`, `test/features/notification_regex_engine_test.dart`, `test/features/backup_crypto_service_test.dart`
  - `test/widget_test.dart`

---

## Exact Next Action (For Antigravity or ChatGPT)
Start **Milestone 6 — Localization Polish, Full Verification & Release APK** from `docs/PLAN.md`:
1. Audit & complete all VI / EN strings in `lib/l10n/app_en.arb` and `lib/l10n/app_vi.arb` (verify zero hardcoded English UI labels remain).
2. Expand `test/widget_test.dart` to test the main navigation shell and Fast Entry calculator flow (`+` FAB -> calculator keypad `000`/`+` -> save).
3. Pass `flutter gen-l10n`, `flutter analyze` (0 issues), `flutter test`, `flutter build apk --debug`, and `flutter build apk --release`.
4. Finalize `README.md` with exact build/install/SHA-1 instructions and commit `main`.

---

## Session Handoff Log
| Date | Agent / Tool | Summary | Next Step |
|---|---|---|---|
| 2026-12-23 | Antigravity | Completed Milestone 0: installed toolchains, bootstrapped `com.mymoney.app`, verified `flutter analyze` (0 issues), `flutter test` (+1 passed), `app-debug.apk` (170 MB), added `AGENTS.md` + `docs/` handoff suite, and committed `main`. | Begin Milestone 1 (Drift SQLite schema & core ledger UI). |
| 2026-12-23 | Antigravity | Completed Milestone 1: implemented Drift SQLite schema + codegen (`app_database.dart`), idempotent seeding, repositories + Riverpod providers, GoRouter 4-tab shell + `/quick-add`, `FastEntrySheet` with VND calculator + 2-level categories + compressed receipts, `TransactionsScreen` (Daily + `table_calendar`), `AccountsScreen` + `AccountDetailScreen` + `ReconcileBalanceDialog`, Settings/Categories screens, bilingual EN/VI ARB strings, and 18 passing tests (`flutter analyze` 0 issues, `flutter test` +18 passed). | Begin Milestone 2 (Stats & Category Budgets). |
| 2026-12-23 | Antigravity | Completed Milestone 2: added `StatsRepository`, `BudgetsRepository`, `stats_budget_models.dart`, and `stats_budget_providers.dart`; built `StatsScreen` (`fl_chart` category Donut chart with parent rollup + `CategoryDrilldownSheet` + 6M/12M Cash Flow bar chart, Cycle/Year/Custom modes) and `BudgetsScreen` (Overall + Per-Category budgets with subcategory rollup, green/amber/red thresholds, and `BudgetFormSheet`); added EN/VI ARB strings and `test/data/stats_and_budgets_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (+22 passed). | Begin Milestone 3 (Realbyte Import & Excel/CSV Export). |
| 2026-12-23 | Antigravity | Completed Milestone 3: built `RealbyteImportService` (`.xlsx` & `.csv`, flexible headers, `Transfer-Out` account-pair mapping, `Transfer-In` skip, VN number parsing, SHA-256 `dedupHash`, dry-run `ImportPreview`, atomic `commitImport`), `LedgerExportService` (`.xlsx` & UTF-8 BOM `.csv` + `share_plus`), and `ImportExportScreen` wired at `/import-export` from Settings; added EN/VI ARB strings and `test/features/realbyte_import_export_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (+26 passed). | Begin Milestone 4 (Android Notification Parser Inbox & Home Screen Widget). |
| 2026-12-23 | Antigravity | Completed Milestone 4: added Android `MoneyNotificationListenerService.kt`, `MainActivity.kt` channels, `MoneyHomeWidgetProvider.kt` + XML resources, `AndroidManifest.xml` declarations; built `NotificationRegexEngine`, `InboxRepository`, Android-guarded bridges (`AndroidNotificationBridge`, `HomeWidgetSyncService`), `InboxScreen`, `ParserRulesScreen` (with bank presets + live tester), and `AppShellScaffold` lifecycle sync; added EN/VI ARB strings and `test/features/notification_regex_engine_test.dart`; verified `flutter analyze` (0 issues), `flutter test` (+30 passed), and `flutter build apk --debug` (built cleanly). | Begin Milestone 5 (Encrypted Google Drive Auto-Backup & 1-Tap Restore). |
| 2026-12-23 | Antigravity | Completed Milestone 5: built `BackupCryptoService` (`MYM1`, PBKDF2-HMAC-SHA256 100k, AES-256-GCM), `GoogleDriveBackupService` (`VACUUM INTO`, incremental receipts in `appDataFolder`, safe `.bak` rollback restore, Android-guarded `workmanager` scheduling), and `BackupScreen` wired at `/backup` from Settings; initialized `BackupScheduler` in `main.dart`; added EN/VI ARB strings and `test/features/backup_crypto_service_test.dart`; verified `flutter analyze` (0 issues) and `flutter test` (+36 passed). | Begin Milestone 6 (Localization Polish, Full Verification & Release APK). |
