# AGENTS.md — MyMoney Workspace Guide

This file is the shared contract for **Antigravity**, **ChatGPT / Codex**, and any other AI coding agent working in this repository.

## 1. Project Identity
- **App Name:** MyMoney (`com.mymoney.app`, Dart package `my_money`)
- **Goal:** Personal, ad-free, offline-first money manager replacing Realbyte Money Manager on Android/iOS.
- **Tech Stack:** Flutter 3.50.4 (Dart 3.14.4), Riverpod, GoRouter, Drift (SQLite), `flutter_localizations` (EN/VI), Material 3 Light & Dark UI.

## 2. Required Reading Order at Session Start
1. [`docs/PROGRESS.md`](docs/PROGRESS.md) — Current milestone status, existing files, and exact next action.
2. [`docs/PLAN.md`](docs/PLAN.md) — Checkbox-tracked milestones (`M0`–`M6`) and verification targets.
3. [`docs/SPEC.md`](docs/SPEC.md) — Full schema, double-entry rules, UI map, Realbyte import spec, notification parser, and Drive backup format.

## 3. Non-Negotiable Architectural Invariants
1. **Integer VND Amounts (`int64`):** Store and compute all VND amounts as 64-bit signed integers (`int` in Dart, `integer()` in Drift). Never use `double` for money balances or transaction amounts.
2. **Strict Double-Entry Bookkeeping:**
   - Every account balance is derived as:
     `initialBalance + SUM(income) - SUM(expense) - SUM(transfer_out) + SUM(transfer_in) + SUM(adjustment)`
   - `transfer` and `adjustment` transactions **must never** be included in Income/Expense statistics or Budgets.
3. **2-Level Categories:** `Categories.parentId` (nullable self-FK) models Main Category → Subcategory. Stats and Budgets must roll child subcategory totals up into their parent main category.
4. **Configurable Month Start Day:** Respect `monthStartDay` (`1..28`) consistently across Transactions, Calendar, Stats, and Budgets via `CycleDateUtils`.
5. **Cross-Platform Guarding:** Android-only native integrations (`NotificationListenerService`, `home_widget`, `workmanager` background hooks) **must** be guarded with `Platform.isAndroid` (or non-web check + `defaultTargetPlatform`) so iOS builds and `flutter test` remain clean.
6. **Bilingual UI (VI / EN):** All user-facing strings go into `lib/l10n/app_en.arb` and `lib/l10n/app_vi.arb` (`flutter gen-l10n`). Do not hardcode English-only UI labels.

## 4. Environment & Standard Commands
The workspace directory contains a space (`My money`) — **always quote paths**.
Always load the local toolchains first:

```bash
source "scripts/env.sh"
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --debug
```

## 5. Known Pitfalls
- **Directory path space:** Always quote `"$PWD"` / `"/home/mjphuhuy/src/My money"` in shell scripts and commands.
- **Flutter 3.50+ & `material_ui`:** On Flutter 3.50+, use `package:material_ui/material_ui.dart` instead of deprecated `package:flutter/material.dart` (and keep `lib/l10n/app_localizations*.dart` excluded in `analysis_options.yaml`).
- **Flutter 3.50+ & `workmanager`:** Keep `workmanager` at `^0.10.10` or newer (`0.5.x` fails Kotlin compile because Flutter removed v1 embedding `ShimPluginRegistry`).
- **Android API 36 plugin compatibility:** Keep `file_picker` at `^13.0.0`+ and `share_plus` at `^13.3.1`+ for Android `compileSdk 36` compatibility, and run `flutter clean` after upgrading Android plugin versions to avoid stale Kotlin incremental compilation caches.
- **Realbyte `Transfer-Out` export quirk:** Realbyte Money Manager `.xlsx`/`.csv` exports put the *source account* in `Account` and the *destination account* in `Category` (with empty `Subcategory`). Map `Transfer-Out` rows to a single double-entry `transfer` with `categoryId = null`.
- **Google Drive OAuth:** Requires user's Google Cloud Android OAuth Client ID (`com.mymoney.app` + SHA-1) — see [`docs/google-drive-setup.md`](docs/google-drive-setup.md).

## 6. Cross-Tool Handoff Protocol (Antigravity ↔ ChatGPT)
Before finishing any work session:
1. Run `source "scripts/env.sh" && flutter gen-l10n && flutter analyze && flutter test`.
2. Update checkboxes in `docs/PLAN.md`.
3. Update `docs/PROGRESS.md` (Current Status, Next Action, and append a row to the Session Handoff Log).
4. Create a clean git commit on `main` (never commit `.tool_cache/`, `build/`, `.dart_tool/`, or keystores).
