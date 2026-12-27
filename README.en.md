# Gemini-Win-GitHub-Sync

[中文](./README.md) | [English](./README.en.md) | [Beginner Step-by-Step Guide](./STEP_BY_STEP_GUIDE.en.md) | [🤖 AI Agent Guide (AGENT_GUIDE.md)](./AGENT_GUIDE.md)

A free, open-source cross-device sync toolkit for **Windows 10/11 & mobile** (keeps the original repo name `Gemini-Win-GitHub-Sync`, yet **Plans 1 and 3 work even without Gemini**). Connect **local folders / Google Drive ↔ GitHub repos** (Private or Public) via three **independent, coexisting** plans plus a compact **multiple-choice AI Agent wizard**.

---

## What You Can Achieve With This Repository

Once configured, this repository lets you:

- **Run bulk backups with zero AI quota**: When syncing hundreds of documents, PDFs, images, or archives, double-click `sync.bat` to push via native local Git with **0 AI quota cost** (includes `-DryRun` preview, auto branch detection, and persistent `git cat-file --batch` scanning).
- **Push from mobile even with your PC off (reusable `workflow_call`)**: Stage files in Google Drive and trigger a single versioned reusable workflow (`v1.0.0`). Additional repos only need a ~30-line SHA-pinned caller file, with optional `push_mode: pr` for protected branches.
- **Optional chat-based editing (Experimental)**: In some Windows Gemini Desktop setups, Task mode + GitHub OAuth MCP can edit small plain-text files and manage PRs/Issues; Google's custom MCP Help page still lists Web/Mobile, so fall back to Plan 1 or Plan 3 when unavailable.
- **Onboard effortlessly even as a beginner**: Hand this repository link to your AI Agent; it will explain pros/cons and recommendation ratings first, ask how you want to use it, and then coach you one manual click at a time without asking for secrets.

---

## Design Goals

This toolkit separates **local file syncing, conversational editing, and cloud relay backups** so routine housekeeping never burns scarce dev-agent quotas:
- **Zero-quota daily backups**: Bulk files and binaries default to local Git scripts (Plan 1) or Google Drive cloud relay (Plan 3);
- **Optional chat-based repo upkeep**: Small plain text, README polishing, and PR/Issue management can optionally use Gemini Desktop + GitHub MCP (Plan 2, experimental);
- **Reproducible safety defaults**: Captures real-world Windows PowerShell 5.1 encoding, `[ ]` bracket path traps, deletion confirmation gates, secret scanning, and modular troubleshooting cards.

---

## 30-Second Quick Pick: By Device

- **【PC / Desktop】Simplest & most reliable daily backup** → **Plan 1**: drop files in your local folder → double-click `sync.bat` (Setup **Med** / Daily **Very Low**, **0 AI quota**).
- **【PC / Desktop】Chat-based editing, link fixes, PRs & Issues (Optional · Experimental)** → **Plan 2**: Windows Gemini Desktop Task mode + GitHub OAuth MCP (version & region dependent; Google's custom MCP help page currently lists Web/Mobile).
- **【Mobile / PC Off】Push bulk files or `.zip` archives anytime** → **Plan 3**: save to Google Drive `GitHub_Outbox/<repo>/` → **after AI finishes saving all files** → tap `Run workflow` in GitHub Mobile App (Setup **High**, one-time Service Account / Daily **Very Low**, then close the app right away).
- **Best overall setup**: **Coexist all three**—just start a chat with **`[PC]`** or **`[Mobile]`** so the AI always gives you the exact right channel!

> **1-Line Starter Prompt (copy & paste to any AI)**:
> ```text
> Read AGENT_GUIDE.md in https://github.com/r3v01nter/Gemini-Win-GitHub-Sync first. Do NOT write a long report or command dump—follow the Interactive Wizard Protocol with short multiple-choice questions, and include a "plain-language explanation" option on every choice.
> ```

> **Use the Right AI Window**:
> - **Plan 1 initial setup**: Give this repo to a **local terminal agent** (such as Antigravity) so it can generate scripts directly; a plain web chat can only coach you verbally step by step.
> - **Plan 2 daily usage**: Must run in **Windows Gemini Desktop (Task mode)** — web and mobile cannot mount local folders.

---

## Three Separate Plans & Their Clear Boundaries

To avoid confusion, **Plan 1**, **Plan 2**, and **Plan 3** are described separately below. They use **completely different pipelines** with distinct responsibilities.

### Plan 1: Local Git + One-Click Script (`sync.bat` / `sync.ps1`)

> **Role**: A pure **local incremental sync tool** — daily runs never go through an AI chat.  
> **Beginner Difficulty**: Setup **Medium** ｜ Daily **Very Low** (Most reliable, environment-friendly, 0 daily AI quota)

- **Document**: [`docs/plans/plan1_local_git_agent_sync_2.en.md`](./docs/plans/plan1_local_git_agent_sync_2.en.md) ([中文](./docs/plans/plan1_local_git_agent_sync_2.md))
- **What it handles**: **Common file types** in your local folder (code, Markdown, PDFs, Word docs, images, zip archives, and **300+ file** batches; bounded by GitHub's 100 MB hard limit and the script's 95 MB guard). Auto-detects the current Git branch (`-Branch` optional), adds `-DryRun` change summaries, runs a persistent single-process `git cat-file --batch` scanner (in-memory for ≤ 4 MB blobs), uses fast PS 5.1 `[string]::new` chunking, high-precision credential filename rules (won't block `token_budget.md` / `Secret_Realm.md`), and blocks single-`\x00` polyglot scan bypasses. Supports single-subfolder sync via `git sparse-checkout`.
- **Pipeline**: **Git for Windows + GitHub CLI (`gh`)** authenticating locally via Windows credential storage.
- **Daily AI quota**: **0 AI quota** (optional tiny setup cost if you ask an agent to generate the scripts once).
- **Daily usage**: Open your local folder → **double-click `sync.bat`** → type a note or press Enter.
- **Pros & Cons**:
  - ✅ Pros: Handles any file type and large batches, 0 AI quota, set once and forget.
  - ⚠️ Limits: Will **not** rewrite notes, tidy repo structure, fix broken links, open PRs, or manage Issues. **Local deletions also propagate to GitHub** (the latest `sync.ps1` prints a deletion list and requires typing `Y` before continuing).

---

### Plan 2: Windows Gemini Desktop Task + GitHub Official Remote MCP

> **Role**: A **conversational AI repository manager (Experimental)** — use plain language in Gemini Desktop to read/write local files and manage GitHub.  
> **Official support split (Dec 2026)**:
> - **Windows local folders**: Explicitly supported by Google (Windows 10/11 personal 18+ accounts; excludes EEA/UK/Switzerland/Nigeria & Workspace).
> - **Desktop custom MCP connector**: Reproducible third-party evidence (client version + sanitized screenshots) is **not yet archived in this repo**, and Google's official custom MCP Help page (`support.google.com/gemini/answer/17209137`) still lists Web/Mobile without explicitly documenting Windows Desktop. Fall back to **Plan 1 or Plan 3** if unavailable.

- **Document**: [`docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md`](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md) ([中文](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md); see [`SETUP_LESSONS_AND_FAQ.en.md`](./SETUP_LESSONS_AND_FAQ.en.md) for verified OAuth steps)
- **What it handles**: Reading your connected local folder, pushing polished plain-text/Markdown directly to GitHub, reading remote repos, **organizing docs and fixing links**, creating branches, opening PRs, and managing Issues.
- **Pipeline**: Windows Gemini Desktop (Task mode) + GitHub official remote MCP (`https://api.githubcopilot.com/mcp/`, free without Copilot) + **GitHub OAuth App authorization** (the desktop dialog does not accept a direct PAT).
- **Daily AI quota**: Uses **Gemini App quota** (**0 Antigravity quota**).
- **Daily usage**: Open a **new Task chat** in Windows Gemini Desktop, connect your local folder, and ask in plain language.
- **Pros & Cons**:
  - ✅ Pros: Zero terminal commands, format and upload in one chat, full repo/PR/Issue management using abundant Gemini App quota.
  - ⚠️ Limits: **Not** meant for PDFs, Word files, images, zip archives, large bulk batches, or files > 100 KB; **cannot** run in Gemini web or mobile.

---

### Plan 3: Google Drive Staging + GitHub Actions / Local Bridge Dual-Sync

> **Role**: A **PC-optional, mobile-friendly cloud relay** that bypasses both Gemini Desktop local disconnects and GitHub MCP's 100-file / small-file limits.  
> **Beginner Difficulty**: Setup **High** ｜ Daily **Very Low** (End-to-end verified; 0 daily AI quota)

- **Guide & Templates**: [`docs/plans/plan3_gdrive_dual_sync_guide.en.md`](./docs/plans/plan3_gdrive_dual_sync_guide.en.md) ([中文](./docs/plans/plan3_gdrive_dual_sync_guide.md)), [`.github/workflows/sync-from-gdrive-reusable.yml`](./.github/workflows/sync-from-gdrive-reusable.yml) (**`workflow_call` single source of truth**), [`.github/workflows/sync-from-gdrive.yml`](./.github/workflows/sync-from-gdrive.yml) (thin caller), [`scripts/sync_gdrive_bridge_example.ps1`](./scripts/sync_gdrive_bridge_example.ps1), [`scripts/gdrive_outbox_archive_helper.gs`](./scripts/gdrive_outbox_archive_helper.gs) (optional Drive auto-archiver)
- **Key Workflow Parameters** (full table & troubleshooting in Plan 3 guide):
  - **Inputs**: `target_subdir` (defaults to `inbox/gdrive`, trims whitespace before fallback; `.` or `ROOT` for repo root), `unzip_archives` (`true`), `export_google_docs` (`false`), `push_mode` (`direct` default / `pr` creates a branch & opens a PR for protected branches), `commit_message` (optional), `debug_listing` (`false`), `skip_nested_zips` (`false` blocks nested zips; `true` skips with warning), `mirror_delete` (`false`, non-root only, no `max_age`, non-empty stage), `confirm_mirror_delete` (**two-phase snapshot gate**: empty/`PREVIEW` runs dry-run; **public repos redact filenames unless `debug_listing=true`**, private repos show up to 500 sorted items; `DELETE:<count>:<sha256_16>` executes only on exact match), `max_age` (optional, e.g. `24h` / `7d`), plus caller-only `exempt_github_token_sha256` (exact SHA256 allowlist for synthetic test fixtures, hidden from manual dispatch UI).
  - **Caps, archive warnings & secret scope**: Enforces **`5,000` files / `1 GiB`** both **pre- and post-download** (closes Google Docs export size blind spot) with proactive warnings at **`3,000` / `600 MiB`**; secrets injected only into Validate & Pull steps, `GH_TOKEN` only into PR creation.
  - **Variable / Secrets**: `TARGET_SUBDIR`, `GDRIVE_SA_JSON`, `GDRIVE_FOLDER_ID`.
  - **Default semantics**: **Non-destructive** (no `--delete`); other repos call this repo's reusable workflow pinned to a full commit SHA instead of copy-pasting 600+ lines of YAML. Since the SA stays read-only, use [`scripts/gdrive_outbox_archive_helper.gs`](./scripts/gdrive_outbox_archive_helper.gs) inside Google Apps Script if you want scheduled Outbox archiving.
- **What it handles**: Save Gemini outputs (loose files, folders, or `.zip` archives) into `GitHub_Outbox/<repo>/` on Google Drive; then tap **Run workflow** in the GitHub Mobile App / browser to pull via GitHub Actions + `rclone` (safe `.zip` extraction, zip-bomb/secret/case-collision guards) and push natively—even when your PC is off. On Windows, you can also bridge `G:` Drive → a separate local Git repo via `robocopy`.
- **Daily AI quota**: **0 Antigravity quota** (GitHub Actions standard runners are free & unmetered for public repos; private repos draw from a monthly compute budget—as of late 2026, \$12/mo Free / \$18/mo Pro, equal to ~2,000 / 3,000 Linux 2-core mins at \$0.006/min; Windows/macOS burn faster).
- **Daily timing rule (crucial)**: **Wait for Gemini to finish saving all files first → Gemini reminds you → open GitHub Mobile App and tap Run workflow → close the app right away** (do not trigger mid-chat or tap Cancel).
- **Key gotchas**: **Never put `.git` inside `G:` Drive**; move Google Drive Desktop's cache off `C:` onto a larger drive; and make sure you share the folder with the **Service Account email** (not your own Gmail address).

---

### Isolation & Coexistence Summary (Purpose · Trade-offs · Use Cases)

| Dimension | Plan 1 (Local Script) | Plan 2 (Gemini MCP) | Plan 3 (Google Drive Dual-Sync) |
| :--- | :--- | :--- | :--- |
| **First-time setup** | **Medium** (install Git/`gh` + init once) | **Medium** (2-min GitHub OAuth App) | **High** (GCP Service Account + folder share + Secrets) |
| **Daily effort** | **Very low** (double-click `sync.bat`) | **Low** (one chat message) | **Very low** (tap `Run workflow` on mobile) |
| **Core purpose** | Local one-click incremental backup for common files | Conversational AI repo manager (edit docs, PRs, Issues) | PC-optional, mobile-triggered cloud relay for bulk uploads |
| **Key strengths** | Most reliable, 0 AI quota, common docs & 300+ files | No terminal commands, uses abundant Gemini App quota | Bypasses MCP 100-file/size limits, auto-unzips `.zip` |
| **Trade-offs / limits** | PC must be on; GitHub 100 MB hard limit (95 MB guard); no AI editing | Plain text ≤ 100 KB only; local connector can drop | One-way sync (no auto-delete); ≤ 95 MB per file |
| **Best use case** | High-volume local notes, code, PDFs & images | Chat-based drafting, fixing links, branching & Issues | Mobile/remote workflows & large Gemini batches saved to Google Drive |
| **Where it runs** | Local PowerShell / `sync.bat` | Windows Gemini Desktop Task chat | GitHub Actions cloud (or local `robocopy` bridge) |
| **Auth method** | `gh auth login` + `gh auth setup-git` | GitHub OAuth App (Client ID + Secret) | Google Service Account JSON + single shared folder |
| **AI quota** | **0 AI quota** | **Gemini App quota** (0 Antigravity quota) | **0 Antigravity quota** |
| **Coexistence** | Yes — pull-before-push and matching casing greatly reduce conflicts (concurrent edits to the same file may still need manual merging). | Same | Same |

---

## Repository Structure

```text
Gemini-Win-GitHub-Sync/
├── .gitattributes                      # Unified LF/CRLF line endings
├── .github/
│   ├── dependabot.yml                  # Monthly Actions dependency checks
│   └── workflows/
│       ├── repo-check.yml              # CI self-check (links/BOM/secrets/YAML/pwsh/bash/guards)
│       ├── sync-from-gdrive-reusable.yml # Plan 3 workflow_call reusable core (single source of truth)
│       └── sync-from-gdrive.yml        # Plan 3 thin manual caller (supports push_mode: direct/pr)
├── LICENSE                             # MIT License
├── SECURITY.md                         # Security policy, revocation steps & advisory notes
├── README.md / README.en.md            # Bilingual overview, trade-offs & navigation
├── STEP_BY_STEP_GUIDE.md / .en.md      # Bilingual beginner guide (command-relay edition)
├── AGENT_GUIDE.md                      # AI Agent routing, wizard protocol & safety rules
├── SETUP_LESSONS_AND_FAQ.md / .en.md   # Bilingual gotchas (BOM/brackets/OAuth/case conflicts)
├── sync.bat / sync.ps1                 # Plan 1 one-click local sync scripts
├── docs/
│   ├── assets/                         # Redacted SVG diagrams (no real emails/secrets)
│   │   ├── plan1_git_gh_sync_flow.svg
│   │   └── plan3_gdrive_share_diagram.svg
│   ├── troubleshooting/                # Token-saving error library (bilingual index + 4 ZH-only case cards, 47 cases)
│   │   ├── ERROR_INDEX.md / .en.md
│   │   └── cases/                      # Chinese-only standalone case cards (PS/Git, MCP, GDrive/Actions, Security/CI)
│   ├── plans/                          # Primary guides for Plans 1, 2 & 3 (.md + .en.md)
│   │   ├── plan1_local_git_agent_sync_2.md / .en.md
│   │   ├── plan2_gemini_desktop_task_github_mcp_1.md / .en.md
│   │   └── plan3_gdrive_dual_sync_guide.md / .en.md
│   └── archive/                        # Legacy drafts (skip by default)
│       └── plan1_local_git_agent_sync_1.md
└── scripts/
    ├── gdrive_outbox_archive_helper.gs # Optional Google Apps Script Outbox archiver (keeps SA read-only)
    └── sync_gdrive_bridge_example.ps1  # Plan 3 local G: Drive → repo robocopy bridge example
```

---

## Repository File Map (Human Navigation & Token-Saving Agent Index)

To help AI Agents locate the exact file immediately without wasting tokens scanning the entire repository:

| File Path | Purpose | Who Should Read / When |
| :--- | :--- | :--- |
| [./README.md](./README.md) | Chinese overview: capabilities, author's purpose, ratings, separated plan boundaries, and file map | Chinese human readers; primary Agent entry |
| [./README.en.md](./README.en.md) | English overview (1-to-1 mirror of the Chinese README) | English human readers; Agent entry |
| [./STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md) | **Chinese Beginner Step-by-Step Guide**: exact app/button clicks & human vs. Agent division of work | **Chinese beginners**; Agent coaching |
| [./STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md) | **English Beginner Step-by-Step Guide** (1-to-1 mirror of the Chinese guide) | **English beginners**; Agent coaching |
| [./AGENT_GUIDE.md](./AGENT_GUIDE.md) | **AI Agent Guide**: token-saving read routing, recommendation rubric, manual coaching protocol, and safety guardrails | **Required for AI Agents** (optional for humans) |
| [./SECURITY.md](./SECURITY.md) | **Security Policy**: leak revocation checklist, reporting guidance, and `mcp-server-git` advisory verification | Security review / suspected leaks |
| [./SETUP_LESSONS_AND_FAQ.en.md](./SETUP_LESSONS_AND_FAQ.en.md) / [ZH](./SETUP_LESSONS_AND_FAQ.md) | **Hands-On Lessons & FAQ (EN/ZH)**: PowerShell BOM & bracket paths, sparse-checkout, OAuth MCP setup, Plan 3 Service Account troubleshooting & case-collision fixes | Read when you need full background context |
| [./docs/troubleshooting/ERROR_INDEX.en.md](./docs/troubleshooting/ERROR_INDEX.en.md) / [ZH](./docs/troubleshooting/ERROR_INDEX.md) | **Error Lookup Index (EN/ZH, Token-Saving AI Library)**: compact `keyword → root cause → 1-step fix` table across all 3 plans | **Check first on any error** (fast AI `grep`) |
| [./docs/plans/plan1_local_git_agent_sync_2.en.md](./docs/plans/plan1_local_git_agent_sync_2.en.md) / [ZH](./docs/plans/plan1_local_git_agent_sync_2.md) | **Plan 1 Primary Guide & Task Spec (EN/ZH)**: local Git init, credential checks, and zero-quota `sync.bat` | Read **only** when the user picks Plan 1 |
| [./docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md) / [ZH](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md) | **Plan 2 Primary Guide & Task Spec (EN/ZH)**: Windows Gemini Task + GitHub official MCP (OAuth) setup & upload | Read **only** when the user picks Plan 2 |
| [./docs/plans/plan3_gdrive_dual_sync_guide.en.md](./docs/plans/plan3_gdrive_dual_sync_guide.en.md) / [ZH](./docs/plans/plan3_gdrive_dual_sync_guide.md) | **Plan 3 Primary Guide (EN/ZH)**: Google Drive staging + GitHub Actions / local `robocopy` dual-sync guide & FAQ | Read **only** when the user picks Plan 3 |
| [./.github/workflows/sync-from-gdrive-reusable.yml](./.github/workflows/sync-from-gdrive-reusable.yml) | **Plan 3 Reusable Core (`workflow_call`)**: single source of truth (pre/post caps, precise rules, single-NUL fix, `push_mode: pr`, public preview redaction) | Pin full SHA from caller repos |
| [./.github/workflows/sync-from-gdrive.yml](./.github/workflows/sync-from-gdrive.yml) | **Plan 3 Thin Caller**: exposes `workflow_dispatch` inputs and invokes the reusable core | Copy into target repos |
| [./scripts/gdrive_outbox_archive_helper.gs](./scripts/gdrive_outbox_archive_helper.gs) | **Optional Google Apps Script Archiver**: moves aged Outbox files into `GitHub_Outbox_Archive/` (keeps SA read-only) | Optional for growing Outboxes |
| [./scripts/sync_gdrive_bridge_example.ps1](./scripts/sync_gdrive_bridge_example.ps1) | **Plan 3 Local Bridge Example**: PowerShell 5.1 `robocopy` one-way sync from `G:` Drive (UTF-8 BOM) | Reference when wiring local `G:` bridge |
| [./.github/workflows/repo-check.yml](./.github/workflows/repo-check.yml) | **CI Self-Check**: Ubuntu + real Windows PS 5.1 jobs checking links, BOM, secrets, YAML, `bash -n`, SVGs, deletion gate & guards | Auto-run / CI debugging |
| [./.github/dependabot.yml](./.github/dependabot.yml) | **Dependabot**: monthly GitHub Actions dependency updates | Maintenance |
| [./.gitattributes](./.gitattributes) / [./.gitignore](./.gitignore) / [./LICENSE](./LICENSE) | **Base repo config & license**: LF/CRLF rules, targeted ignore rules, MIT License | Reference when initializing repos |
| [./sync.bat](./sync.bat) / [./sync.ps1](./sync.ps1) | **Plan 1 scripts**: double-click launcher & UTF-8 BOM sync script (secret scan, case check & `Y` deletion gate) | Reuse for Plan 1 |
| [./docs/assets/plan1_git_gh_sync_flow.svg](./docs/assets/plan1_git_gh_sync_flow.svg) / [plan3](./docs/assets/plan3_gdrive_share_diagram.svg) | **Redacted SVG diagrams**: Plan 1 architecture & Plan 3 top 2 setup traps | Onboarding / tutorials |
| [./docs/troubleshooting/cases/powershell_and_git_windows.md](./docs/troubleshooting/cases/powershell_and_git_windows.md) | **Case Card 01**: PowerShell 5.1 & local Git (16 cases, ZH) | Jump from `E-PS-*`/`E-GIT-*` |
| [./docs/troubleshooting/cases/gemini_mcp_oauth.md](./docs/troubleshooting/cases/gemini_mcp_oauth.md) | **Case Card 02**: Gemini Desktop Task + GitHub OAuth MCP (6 cases, ZH) | Jump from `E-MCP-*` |
| [./docs/troubleshooting/cases/gdrive_and_github_actions.md](./docs/troubleshooting/cases/gdrive_and_github_actions.md) | **Case Card 03**: Google Drive & GitHub Actions (15 cases, ZH) | Jump from `E-GD-*`/`E-GA-*` |
| [./docs/troubleshooting/cases/security_guardrails_and_ci.md](./docs/troubleshooting/cases/security_guardrails_and_ci.md) | **Case Card 04**: Security guardrails, CI & tooling (10 cases, ZH) | Jump from `E-SEC-*`/`E-CI-*` |
| [./docs/archive/plan1_local_git_agent_sync_1.md](./docs/archive/plan1_local_git_agent_sync_1.md) | *(Legacy Archive)* Earlier Plan 1 draft superseded by `_2.md` | **Skip by default**; do not use as entry point |

---

## 3-Step Quick Start (No Command-Line Memorization Needed)

1. **Pick a plan**: Use the 30-Second Quick Pick above to choose Plan 1, Plan 2, Plan 3, or coexist all three.
2. **Send to the right AI Agent**: Share this repository URL or [`STEP_BY_STEP_GUIDE.en.md`](./STEP_BY_STEP_GUIDE.en.md) with your AI Agent (local terminal agent like Antigravity for Plan 1 setup; Windows Gemini Desktop Task mode for Plan 2).
3. **Follow one manual step at a time & confirm**: The agent explains pros/cons and ratings, tells you clearly which actions require manual clicks in GitHub Web or Windows Gemini Desktop (one step at a time), and always shows a file checklist before pushing.

---

## Visual Diagrams (Quick Look at Common Pitfalls)

- **Plan 1 overview (`Git`, `gh`, and `sync.bat`)**:
  ![Plan 1 Git, gh, and sync.bat flow diagram](./docs/assets/plan1_git_gh_sync_flow.svg)
- **Plan 3 top 2 setup traps (subfolder ID & Service Account sharing)**:
  ![Plan 3 Google Drive subfolder ID and Service Account sharing diagram](./docs/assets/plan3_gdrive_share_diagram.svg)

---

## 4 Essential Ground Rules Before You Start

- **Gemini's built-in GitHub integration is currently read-only**: Web and mobile cannot mount local folders or push files directly—use Windows Desktop with Plan 1 (local Git) or Plan 2 (custom GitHub MCP).
- **Public does not mean writable**: Keep personal study notes and materials in a **Private** repository; making a repo Public never grants write access.
- **Never place secrets or sensitive personal files in a synced folder or chat**: Automated secret scans cannot detect IDs, invoices, or private photos. **Never screenshot or paste `Client Secret`, PATs, JSON keys, or passwords to AI** (only screenshot non-secret UI pages). If leaked, immediately **Revoke** on GitHub.
- **Private ≠ zero access**: Collaborators and OAuth/GitHub apps you personally authorized can still read a Private repo—review authorizations periodically.

---

## Instructions for AI Agents (Interactive Wizard Protocol)

> When a user sends you this repo link or `README.en.md`, **do NOT dump a long essay or dozens of commands**. Follow [AGENT_GUIDE.md](./AGENT_GUIDE.md)'s compact **multiple-choice wizard**:
> 1. **Self-check capability + 1-line safety verdict (≤ 4 lines)**: State whether you are a plain chat AI (no local terminal), local terminal agent, or GitHub-authorized agent, and confirm all 3 plans use official interfaces and support Private repos.
> 2. **Ask 3 short choices** (clickable buttons if supported, otherwise `1 / 2 / 3`; **every question MUST include a "Plain-language explanation" option** — answer in 2–4 simple sentences, then re-show the choice):
>    - ① Want a quick overview of how it works first? (`Yes` / `No` / `Explain in plain words`)
>    - ② Want AI to guide/automate step by step? (`Yes` / `No` / `Explain in plain words`)
>    - ③ Pick a plan: `1` Local Script (Setup **Med** / Daily **Very Low**) / `2` Gemini OAuth MCP (Setup **Med** / Daily **Low**) / `3` Google Drive Cloud Relay (Setup **High** / Daily **Very Low**) / `4` Coexist / `5` Explain each option in plain words.
> 3. **Batch AI work first, human clicks last**: If you have terminal/GitHub access, finish all checks, scripts, and workflow generation upfront before asking the user for the final manual clicks (prefer 1-line `gh` commands; pipe JSON keys locally).
> 4. **Load on demand, confirm before writing, Plan 3 timing**: Skip `docs/archive/`; show `Add / Update / Skip` before writing; on Plan 3, wait until **all** files are saved before reminding the user to tap `Run workflow` (and close the app right away—never tap Cancel).

---

## Resolving Sync Conflicts (Coexisting Plans & Windows Case Collisions)

When using both local `sync.bat` and GitHub Web or Plan 2 (MCP), you may occasionally see:
`error: The following untracked working tree files would be overwritten by merge`

This is **not** repository or script corruption—it is Git's built-in protection against overwriting untracked local files (commonly triggered on case-insensitive Windows when remote has `AGENT_GUIDE.md` and local has an untracked `agent_guide.md`). Resolve it safely in 3 steps (see [SETUP_LESSONS_AND_FAQ.en.md](./SETUP_LESSONS_AND_FAQ.en.md) for full hands-on lessons):

1. **Back up first**: Copy the conflicting local file(s) outside the repository.
2. **Sync with remote**: Remove or move the untracked colliding file(s), then run `git pull --rebase --autostash origin main`.
3. **Apply & push**: If you want to keep your local edits, copy your backed-up content into the tracked file(s) (matching remote casing) and double-click `sync.bat` to push. **Never use `git push --force`.**
