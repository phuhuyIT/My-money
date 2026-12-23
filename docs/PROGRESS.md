# MyMoney — Progress & Handoff Board

- **Active Milestone:** Milestone 1 complete — **Next Up: Milestone 2**
- **Workspace Path:** `/home/mjphuhuy/src/My money`
- **Package / App ID:** `my_money` / `com.mymoney.app`

---

## Current Inventory (What Exists Right Now)
- **Toolchains installed:** JDK 17 (`/home/mjphuhuy/.local/opt/jdk-17`), Android SDK API 35 & 36 (`/home/mjphuhuy/.local/opt/android-sdk`), Flutter 3.50.4 / Dart 3.14.4 (`/home/mjphuhuy/.local/opt/flutter`).
- **Environment helper:** `scripts/env.sh` (includes `NO_PROXY="127.0.0.1,localhost"` for local test WebSockets)
- **Verified Baseline:** `flutter gen-l10n` (clean), `flutter analyze` (`No issues found!`), `flutter test` (`+18: All tests passed!`)
- **Docs & Agent Guides:** `AGENTS.md`, `README.md`, `docs/SPEC.md`, `docs/PLAN.md`, `docs/PROGRESS.md`, `docs/CHATGPT_PROMPT.md`, `docs/google-drive-setup.md`
- **Config:** `pubspec.yaml` (`sqlite3` in `dev_dependencies` for Linux test override), `l10n.yaml`, `analysis_options.yaml`, `.gitignore` (ignores `.tool_cache/`)
- **Android config:** `android/app/build.gradle.kts` (`com.mymoney.app`, `minSdk = 24`), `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/com/mymoney/app/MainActivity.kt`
- **Core Dart code:**
  - `lib/main.dart`, `lib/app.dart` (`MyMoneyApp`)
  - `lib/l10n/app_en.arb`, `lib/l10n/app_vi.arb`, `lib/core/l10n/l10n_extensions.dart`
  - `lib/core/theme/app_theme.dart`
  - `lib/core/utils/currency_formatter.dart`, `lib/core/utils/cycle_date_utils.dart`, `lib/core/utils/calculator_engine.dart`
  - `lib/core/constants/default_seed_data.dart`
  - `lib/core/router/app_router.dart`, `lib/core/widgets/app_shell_scaffold.dart`, `lib/core/widgets/app_shell_actions.dart`
- **Data & Providers:**
  - `lib/data/db/app_database.dart` + `lib/data/db/app_database.g.dart`
  - `lib/data/models/ledger_models.dart`
  - `lib/data/repositories/accounts_repository.dart`, `lib/data/repositories/categories_repository.dart`, `lib/data/repositories/transactions_repository.dart`
  - `lib/data/services/receipt_storage_service.dart`
  - `lib/providers/app_settings_provider.dart`, `lib/providers/database_providers.dart`, `lib/providers/ledger_providers.dart`
- **Features UI:**
  - Transactions & Fast Entry: `lib/features/transactions/presentation/transactions_screen.dart`, `fast_entry_sheet.dart`, `category_picker_sheet.dart`, `receipt_viewer_screen.dart`, `widgets/transaction_tile.dart`
  - Accounts: `lib/features/accounts/presentation/accounts_screen.dart`, `account_detail_screen.dart`, `account_form_sheet.dart`, `reconcile_balance_dialog.dart`
  - Settings & Categories: `lib/features/settings/presentation/settings_screen.dart`, `categories_screen.dart`
  - Placeholders for M2/M4: `lib/features/stats/presentation/stats_screen.dart`, `lib/features/budgets/presentation/budgets_screen.dart`, `lib/features/inbox/presentation/inbox_screen.dart`
- **Tests:**
  - `test/helpers/test_sqlite.dart`
  - `test/core/calculator_engine_test.dart`, `test/core/cycle_date_utils_test.dart`
  - `test/data/double_entry_ledger_test.dart`
  - `test/widget_test.dart`

---

## Exact Next Action (For Antigravity or ChatGPT)
Start **Milestone 2 — Stats & Category Budgets** from `docs/PLAN.md`:
1. Add Stats & Budgets queries/repositories (ensuring `transfer` and `adjustment` rows are **never** included, and child subcategories roll up into their parent main category across `CyclePeriod`s).
2. Replace `StatsPlaceholderScreen` in `lib/features/stats/presentation/stats_screen.dart` with `StatsScreen` featuring cycle/year/custom period selector, `Expense | Income` toggle, `fl_chart` category Donut chart with tap-to-drill-down into subcategories & transactions, and 6/12-month Cash Flow bar chart.
3. Replace `BudgetsPlaceholderScreen` in `lib/features/budgets/presentation/budgets_screen.dart` with `BudgetsScreen` featuring Overall + Per-Category monthly budgets, subcategory rollup, green (`<80%`), amber (`80–100%`), red (`>100%`) progress bars, and CRUD modal.
4. Add EN/VI localization strings in `lib/l10n/app_en.arb` and `lib/l10n/app_vi.arb`, then write & pass `test/data/stats_and_budgets_test.dart`.

---

## Session Handoff Log
| Date | Agent / Tool | Summary | Next Step |
|---|---|---|---|
| 2026-12-23 | Antigravity | Completed Milestone 0: installed toolchains, bootstrapped `com.mymoney.app`, verified `flutter analyze` (0 issues), `flutter test` (+1 passed), `app-debug.apk` (170 MB), added `AGENTS.md` + `docs/` handoff suite, and committed `main`. | Begin Milestone 1 (Drift SQLite schema & core ledger UI). |
| 2026-12-23 | Antigravity | Completed Milestone 1: implemented Drift SQLite schema + codegen (`app_database.dart`), idempotent seeding, repositories + Riverpod providers, GoRouter 4-tab shell + `/quick-add`, `FastEntrySheet` with VND calculator + 2-level categories + compressed receipts, `TransactionsScreen` (Daily + `table_calendar`), `AccountsScreen` + `AccountDetailScreen` + `ReconcileBalanceDialog`, Settings/Categories screens, bilingual EN/VI ARB strings, and 18 passing tests (`flutter analyze` 0 issues, `flutter test` +18 passed). | Begin Milestone 2 (Stats & Category Budgets). |
