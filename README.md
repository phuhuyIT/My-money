# MyMoney

Personal, ad-free, offline-first money manager for Android & iOS built with **Flutter**.

## Planned Features
- **Strict Double-Entry VND Ledger:** Cash, Bank, E-Wallet, and Savings accounts with `int64` VND math, Transfers, and Balance Reconciliation.
- **Fast Entry & Receipts:** Built-in calculator keypad with `000` shortcut, 2-level Categories/Subcategories, and compressed Receipt Photo attachments.
- **Daily List + Calendar View:** Custom `monthStartDay` (`1–28`), daily `+income` / `-expense` calendar grid, search & filters.
- **Stats & Budgets:** Category Donut chart with Subcategory drill-down, 6/12-month Cash Flow trends, and color-coded monthly category/overall budgets.
- **Realbyte Import & Export:** Import `.xlsx`/`.csv` exports from Realbyte Money Manager (including `Transfer-Out` pairing and duplicate skipping) and export to `.xlsx`/`.csv`.
- **Android Native Superpowers:** Custom regex Notification Listener → Review Inbox + Home Screen Quick-Add Widget.
- **Encrypted Google Drive Auto-Backup:** Client-side AES-256-GCM encryption into private `appDataFolder` + 1-tap Restore.
- **Bilingual EN / VI & Material 3 Light/Dark UI.**

## Quick Start
```bash
source "scripts/env.sh"
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
```

## Multi-Agent Workflow (Antigravity + ChatGPT)
- Project rules & invariants: [`AGENTS.md`](AGENTS.md)
- Current progress & handoff log: [`docs/PROGRESS.md`](docs/PROGRESS.md)
- Milestone checklist: [`docs/PLAN.md`](docs/PLAN.md)
- Full technical spec: [`docs/SPEC.md`](docs/SPEC.md)
- ChatGPT / Codex prompt: [`docs/CHATGPT_PROMPT.md`](docs/CHATGPT_PROMPT.md)
- Google Drive OAuth setup: [`docs/google-drive-setup.md`](docs/google-drive-setup.md)
