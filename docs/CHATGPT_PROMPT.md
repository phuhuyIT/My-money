# Using This Workspace with the ChatGPT App / Codex

You can seamlessly switch between **Antigravity** and the **ChatGPT app / Codex** without losing context because all specs, milestones, progress, and coding rules live inside the repo (`AGENTS.md` + `docs/`).

---

## How to Connect Your Workspace to ChatGPT
- **ChatGPT Desktop App ("Work with Apps" / Local Folder / Codex):** Open or attach `/home/mjphuhuy/src/My money` (or connect your GitHub repo in ChatGPT/Codex after pushing `main`).
- **ChatGPT Project:** Create a Project named **MyMoney**, upload or sync `AGENTS.md`, `docs/SPEC.md`, `docs/PLAN.md`, and `docs/PROGRESS.md`, and paste the prompt below into **Project Instructions** (or your first chat message).

---

## Copy-Paste Prompt for ChatGPT / Codex

```text
You are continuing development of the MyMoney Flutter app in "/home/mjphuhuy/src/My money".

Before making any edits:
1. Read `AGENTS.md`, `docs/PROGRESS.md`, `docs/PLAN.md`, and `docs/SPEC.md`.
2. Load the local toolchain in any shell command with: `source "scripts/env.sh"` (always quote paths because the folder name has a space).
3. Pick up the next unchecked milestone/tasks in `docs/PLAN.md` while strictly respecting every architectural invariant in `AGENTS.md` (int64 VND amounts, double-entry ledger, transfers/adjustments excluded from stats/budgets, 2-level categories, configurable monthStartDay, EN/VI ARB localization, Platform.isAndroid guards).

Before ending your turn or session:
1. Run `source "scripts/env.sh" && flutter gen-l10n && flutter analyze && flutter test`.
2. Update the checkboxes in `docs/PLAN.md` and log your work + next action in `docs/PROGRESS.md`.
3. Create a clean git commit on `main`.
```
