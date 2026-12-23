# MyMoney — Product & Technical Specification

## 1. Product Decisions
| Area | Choice |
|---|---|
| **App Name & ID** | `MyMoney` (`com.mymoney.app`, package `my_money`) |
| **Platforms** | Android & iOS via **Flutter**; Android-only Kotlin modules for `NotificationListenerService` & Home Screen Widget |
| **Audience** | Personal use only — zero ads, zero telemetry, zero paywalls |
| **Currency & Accounting** | **VND** (`int64` integers, custom calculator keypad with `000` key) + **strict double-entry bookkeeping** + **2-level Categories → Subcategories** + configurable **Month Start Day** (`1–28`) |
| **Local Storage** | **SQLite via Drift** + local JPEG compressed receipt images (`<appDocs>/receipts/<uuid>.jpg`) |
| **Cloud Backup** | **Single active phone auto-backup** to Google Drive `appDataFolder`, encrypted client-side with **AES-256-GCM** + **1-tap Restore** |
| **UI & Localization** | **Bilingual VI / EN** instant toggle (`app_en.arb`, `app_vi.arb`), **Material 3** Light & Dark themes, `tabularFigures` alignment |

---

## 2. Drift SQLite Schema (`lib/data/db/app_database.dart`)

1. **`Accounts`**
   - `id` (text UUID PK), `name`, `accountGroup` (`cash | bank | ewallet | savings`), `initialBalance` (int64 VND), `iconKey`, `colorValue`, `includeInNetWorth` (bool), `sortOrder`, `isArchived` (bool), `createdAt`.
2. **`Categories`**
   - `id` (text UUID PK), `parentId` (nullable self-FK to `Categories.id`), `type` (`expense | income`), `nameEn`, `nameVi`, `iconKey`, `colorValue`, `sortOrder`, `isArchived`.
3. **`Transactions`**
   - `id` (text UUID PK), `type` (`expense | income | transfer | adjustment`), `amount` (int64 VND; positive for expense/income/transfer, signed for adjustment), `accountId` (FK → `Accounts`), `toAccountId` (nullable FK → `Accounts`, required iff `type == 'transfer'`), `categoryId` (nullable FK → `Categories`, null for `transfer`/`adjustment`), `occurredAt` (indexed DateTime), `note`, `receiptLocalPath` (nullable), `receiptHash` (nullable), `source` (`manual | notification | import`), `dedupHash` (nullable indexed), `createdAt`, `updatedAt`.
4. **`Budgets`**
   - `id` (text UUID PK), `categoryId` (nullable FK → `Categories`; `null` = Overall Monthly Budget), `amountLimit` (int64 > 0), `isActive` (bool), `createdAt`, `updatedAt`.
5. **`ParserRules`**
   - `id` (text UUID PK), `name`, `packageName`, `regexPattern`, `amountGroup` (int, default `1`), `directionMode` (`keyword | sign | fixed_expense | fixed_income`), `incomeKeywords`, `expenseKeywords`, `noteGroup` (nullable int), `defaultAccountId` (nullable FK), `defaultCategoryId` (nullable FK), `isEnabled` (bool).
6. **`NotificationDrafts`** *(Review Inbox)*
   - `id` (text UUID PK), `packageName`, `rawTitle`, `rawText`, `receivedAt`, `parsedAmount` (int64), `parsedType` (`expense | income`), `parsedNote`, `suggestedAccountId` (nullable), `suggestedCategoryId` (nullable), `matchedRuleId` (nullable), `status` (`pending | approved | dismissed`), `dedupHash` (indexed).

### Double-Entry Balance Invariant
For any account $A$:
$$\text{balance}(A) = A.\text{initialBalance} + \sum \text{income}_A - \sum \text{expense}_A - \sum \text{transfer\_out}_A + \sum \text{transfer\_in}_A + \sum \text{adjustment}_A$$
Transfers cancel out across total Net Worth (`SUM(balance)`), and neither `transfer` nor `adjustment` rows count toward Income/Expense stats or Budget usage.

---

## 3. Navigation & Screen Map
- **4 Bottom Tabs + Center `+` Quick-Add FAB:**
  1. **Transactions:** Cycle switcher (`< Nov 25 – Dec 24 >`), Income/Expense/Net summary strip, toggle between **Daily List** and **Calendar View** (`table_calendar` with daily `+income` / `-expense` cells), search & filters.
  2. **Stats:** Cycle/Year/Custom period selector, `Expense | Income` toggle, **Category Donut Chart** (`fl_chart`) aggregated by Main Category with tap-to-drill-down into Subcategories & transactions, plus **6/12-month Cash Flow Bar Chart**.
  3. **Accounts:** Net Worth hero card, grouped accounts (`Cash`, `Bank`, `E-Wallet`, `Savings`), Quick Transfer, Account Detail ledger, and **Reconcile Balance** (creates an auditable `adjustment` transaction).
  4. **Budgets:** Overall + per-category monthly progress bars (green `<80%`, amber `80–100%`, red `>100%`) summing category + all child subcategories.
- **Top Bar Actions:** Review Inbox icon with pending badge + Settings gear.
- **Fast Entry Bottom Sheet (`+` FAB or deep link `mymoney://quick-add?type=expense|income`):**
  - `Expense | Income | Transfer` switch
  - Built-in VND Calculator Keypad (`+ - × ÷`, `000` shortcut, `⌫`, `C`, `=`, `Save`)
  - Account selector (`From` + `To` for transfers), 2-level Category picker, Date/Time picker, Note, Receipt Photo (Camera/Gallery → compressed JPEG + `InteractiveViewer` zoom).
- **Settings & Tools:**
  - Language (`EN` / `VI`), Theme (`System` / `Light` / `Dark`), Month Start Day (`1–28`).
  - Notification Parser Rules + Live Regex Tester (Android).
  - Realbyte Import (dry-run preview + atomic commit) & Excel/CSV Export.
  - Google Drive Encrypted Backup & 1-Tap Restore.

---

## 4. Realbyte Import & Ledger Export
- **Import (`.xlsx` / `.csv`):**
  - Case-insensitive flexible header matching (`Date`, `Account`, `Category`, `Subcategory`, `Note`/`Description`, `VND`/`Amount`, `Income/Expense`).
  - `Transfer-Out` / `Chuyển khoản`: `Account` = source account, `Category` = destination account, `categoryId = null`.
  - Deterministic SHA-256 `dedupHash` skips duplicate rows on re-import.
  - Two-phase flow: `parseAndPreview()` → `ImportPreview` → `commitImport()` in one SQLite transaction.
- **Export:** `.xlsx` and UTF-8-BOM `.csv` shared via `share_plus`.

---

## 5. Android Notification Listener & Home Widget
- **Kotlin `MoneyNotificationListenerService`:**
  - Filters by allowed package names stored in `SharedPreferences` (`mymoney_notification_prefs`).
  - Persists up to 200 JSON events in `SharedPreferences` so notifications arriving while the app is closed are drained on next open (`MethodChannel("com.mymoney.app/notifications")`), and forwards live events via `EventChannel("com.mymoney.app/notification_events")`.
- **Dart `NotificationRegexEngine`:**
  - Normalizes Vietnamese/international numbers (`150.000`, `1,250,000`, `1.200.000 VND`) → `int64`.
  - Determines direction (`fixed_expense`, `fixed_income`, `sign`, or `keyword`).
  - Deduplicates with 60-second time bucket + package + amount + raw text hash.
- **Home Screen Widget (`home_widget`):**
  - Shows cycle expense & net worth + `+ Expense` / `+ Income` buttons deep-linking to `mymoney://quick-add?type=expense|income`.

---

## 6. Encrypted Google Drive Backup Format
- **Key Derivation:** `PBKDF2-HMAC-SHA256` (100,000 iterations, random 16-byte salt → 32-byte key).
- **Cipher:** `AES-256-GCM` (random 12-byte nonce, 16-byte MAC).
- **File Header:** `[4B magic "MYM1"][16B salt][12B nonce][16B MAC][ciphertext]`.
- **Snapshot:** `VACUUM INTO` clean SQLite file → `ledger.db.enc` + incremental `receipt_<hash>.enc` + `manifest.json.enc` in Google Drive `appDataFolder`.
- **Restore Safety:** Decrypts and validates integrity first, keeps a `.bak` local copy until the restored DB opens cleanly.
