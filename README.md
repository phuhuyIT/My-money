# MyMoney

Personal, ad-free, offline-first money manager for Android & iOS built with **Flutter** (`com.mymoney.app`, package `my_money`).

## Features (v1.0 — Milestones M0–M6 Complete)
- **Strict Double-Entry VND Ledger:** Cash, Bank, E-Wallet, and Savings accounts with `int64` VND math, Transfers, Balance Reconciliation (`adjustment` rows), and derived Net Worth.
- **Fast Entry & Receipts:** Built-in calculator keypad (`+ - × ÷`, `000` shortcut, `=`), 2-level Categories → Subcategories, and compressed JPEG Receipt Photo attachments with pinch-to-zoom viewer.
- **Daily List + Calendar View:** Configurable `monthStartDay` (`1–28`), cycle switcher, daily `+income` / `-expense` calendar grid (`table_calendar`), search & multi-filter chips.
- **Stats & Category Budgets:** Cycle/Year/Custom periods, `fl_chart` category Donut chart with parent rollup & subcategory drill-down, 6/12-month Cash Flow bar chart, and Overall + Per-Category budgets with green (`<80%`), amber (`80–100%`), red (`>100%`) progress bars.
- **Realbyte Import & Export:** Two-phase import (dry-run `ImportPreview` → atomic `commitImport`) for Realbyte `.xlsx`/`.csv` exports (including `Transfer-Out` account-pair mapping, `Transfer-In` skipping, VN number parsing, and SHA-256 deduplication) plus `.xlsx` and UTF-8 BOM `.csv` export via `share_plus`.
- **Android Native Integrations:**
  - `MoneyNotificationListenerService` with persisted 200-event queue, custom regex parser rules, bank starter presets, live regex tester, and Review Inbox approval workflow.
  - Home Screen Quick-Add Widget (`MoneyHomeWidgetProvider`) displaying cycle expense & Net Worth with `mymoney://quick-add?type=expense|income` deep links.
- **Encrypted Google Drive Auto-Backup:** Client-side `MYM1` envelope (`PBKDF2-HMAC-SHA256` 100k iterations + `AES-256-GCM`) to private `appDataFolder`, `VACUUM INTO` snapshot, incremental receipt backups, safe `.bak` rollback restore, and Android `workmanager` daily scheduling.
- **Bilingual EN / VI & Material 3 Light/Dark UI:** Instant language and theme toggle with `tabularFigures` alignment across all money figures.

## Environment Setup & Standard Commands
Always quote paths (this workspace path contains a space) and load the local toolchains first:

```bash
source "scripts/env.sh"
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

## Build APKs
```bash
source "scripts/env.sh"
flutter build apk --debug
flutter build apk --release
```

Outputs:
- Debug APK: `build/app/outputs/flutter-apk/app-debug.apk`
- Release APK: `build/app/outputs/flutter-apk/app-release.apk`

> **Note:** On JDK 17 with AGP 9.3.1, `lintVital*Release` triggers a known upstream `CommentDetector` `NoSuchMethodError` (`List.removeLast()` from JDK 21) inside third-party plugins. `android/build.gradle.kts` disables `lintVitalAnalyzeRelease` / `lintVitalReportRelease` / `lintVitalRelease` so release builds succeed on JDK 17.

## Install on Android Device
Connect your phone with USB debugging enabled and run:

```bash
source "scripts/env.sh"
adb devices
adb install -r "build/app/outputs/flutter-apk/app-release.apk"
# Or install the debug build:
adb install -r "build/app/outputs/flutter-apk/app-debug.apk"
```

## Signing Keystore & SHA-1 (Required for Google Drive OAuth)
Debug and release builds are currently configured to sign with the default debug keystore (`~/.android/debug.keystore`) for personal sideloading.

### 1. Get Debug SHA-1 Fingerprint
```bash
source "scripts/env.sh"
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1
```

### 2. Optional: Create a Personal Release Keystore & Get Release SHA-1
Never commit `.jks` / `.keystore` files or `android/key.properties` to git.
```bash
source "scripts/env.sh"
keytool -genkey -v -keystore ~/mymoney-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mymoney
keytool -list -v -keystore ~/mymoney-release.jks -alias mymoney | grep SHA1
```
Follow [`docs/google-drive-setup.md`](docs/google-drive-setup.md) to register your `com.mymoney.app` package name + SHA-1 fingerprint as an Android OAuth Client ID in Google Cloud Console.

## Post-Install Android Setup
1. **Notification Auto-Capture:** Open **MyMoney → Settings → Notification Auto-Capture**, add or enable a bank preset rule, then open **Review Inbox → Grant Access** to enable Android Notification Access.
2. **Home Screen Widget:** Long-press your Android home screen → **Widgets → MyMoney** to add the quick-add widget (`+ Expense` / `+ Income`).
3. **Google Drive Backup:** Open **MyMoney → Settings → Encrypted Google Drive Backup**, sign in with your Google test-user account, choose a strong passphrase (zero-knowledge — keep it safe!), and enable Daily Auto-Backup.

## Documentation & Multi-Agent Workflow
- Project rules & invariants: [`AGENTS.md`](AGENTS.md)
- Progress & handoff log: [`docs/PROGRESS.md`](docs/PROGRESS.md)
- Milestone checklist: [`docs/PLAN.md`](docs/PLAN.md)
- Full technical spec: [`docs/SPEC.md`](docs/SPEC.md)
- Google Drive OAuth setup: [`docs/google-drive-setup.md`](docs/google-drive-setup.md)
- ChatGPT / Codex handoff prompt: [`docs/CHATGPT_PROMPT.md`](docs/CHATGPT_PROMPT.md)
