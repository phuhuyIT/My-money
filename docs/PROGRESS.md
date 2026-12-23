# MyMoney — Progress & Handoff Board

- **Active Milestone:** Milestone 0 complete — **Next Up: Milestone 1**
- **Workspace Path:** `/home/mjphuhuy/src/My money`
- **Package / App ID:** `my_money` / `com.mymoney.app`

---

## Current Inventory (What Exists Right Now)
- **Toolchains installed:** JDK 17 (`/home/mjphuhuy/.local/opt/jdk-17`), Android SDK API 35 & 36 (`/home/mjphuhuy/.local/opt/android-sdk`), Flutter 3.50.4 / Dart 3.14.4 (`/home/mjphuhuy/.local/opt/flutter`).
- **Environment helper:** `scripts/env.sh`
- **Verified Baseline:** `flutter analyze` (`No issues found!`), `flutter test` (`+1: All tests passed!`), `flutter build apk --debug` (`build/app/outputs/flutter-apk/app-debug.apk`, 170 MB)
- **Docs & Agent Guides:** `AGENTS.md`, `README.md`, `docs/SPEC.md`, `docs/PLAN.md`, `docs/PROGRESS.md`, `docs/CHATGPT_PROMPT.md`, `docs/google-drive-setup.md`
- **Config:** `pubspec.yaml`, `l10n.yaml`, `analysis_options.yaml`, `.gitignore` (ignores `.tool_cache/`)
- **Android config:** `android/app/build.gradle.kts` (`com.mymoney.app`, `minSdk = 24`), `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/com/mymoney/app/MainActivity.kt`
- **Core Dart code:**
  - `lib/main.dart` (bootstrap `MyMoneyBootstrapApp`)
  - `lib/l10n/app_en.arb`, `lib/l10n/app_vi.arb`
  - `lib/core/theme/app_theme.dart`
  - `lib/core/utils/currency_formatter.dart`
  - `lib/core/utils/cycle_date_utils.dart`
  - `lib/core/utils/calculator_engine.dart`
  - `lib/core/constants/default_seed_data.dart`

---

## Exact Next Action (For Antigravity or ChatGPT)
Start **Milestone 1** from `docs/PLAN.md`:
1. Create `lib/data/db/app_database.dart` with Drift tables (`Accounts`, `Categories`, `Transactions`, `Budgets`, `ParserRules`, `NotificationDrafts`), double-entry balance queries, idempotent seeding from `DefaultSeedData`, and `AppDatabase.forTesting(QueryExecutor)`.
2. Run `source "scripts/env.sh" && dart run build_runner build --delete-conflicting-outputs`.
3. Build repositories, Riverpod providers, `GoRouter` shell, `FastEntrySheet`, `TransactionsScreen` (Daily + Calendar), `AccountsScreen` (with Reconcile Balance), and Milestone 1 unit tests (`calculator_engine_test.dart`, `cycle_date_utils_test.dart`, `double_entry_ledger_test.dart`).

---

## Session Handoff Log
| Date | Agent / Tool | Summary | Next Step |
|---|---|---|---|
| 2026-12-23 | Antigravity | Completed Milestone 0: installed toolchains, bootstrapped `com.mymoney.app`, verified `flutter analyze` (0 issues), `flutter test` (+1 passed), `app-debug.apk` (170 MB), added `AGENTS.md` + `docs/` handoff suite, and committed `main`. | Begin Milestone 1 (Drift SQLite schema & core ledger UI). |
