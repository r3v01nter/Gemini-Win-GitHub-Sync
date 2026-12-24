# Gemini-Win-GitHub-Sync

[中文](./README.md) | [English](./README.en.md) | [Beginner Step-by-Step Guide](./STEP_BY_STEP_GUIDE.en.md) | [🤖 AI Agent Guide (AGENT_GUIDE.md)](./AGENT_GUIDE.md)

A free, open-source toolkit and interactive AI Agent playbook for **Windows 10/11** users to safely connect **local folders / Google Drive ↔ GitHub repositories** (private or public), featuring three **clearly separated, coexisting** plans and **bilingual step-by-step guides written for both humans and AI Agents**.

---

## What You Can Achieve With This Repository

Once configured, this repository lets you:

- **Control your GitHub repo directly through chat using your Gemini App quota**: Open a Task chat in Windows Gemini Desktop to read/edit local files and upload them straight to GitHub.
- **Let AI tidy up and maintain the repository for you**: Not just uploading — ask Gemini to check folder structure, fix broken relative links, draft or update bilingual READMEs and guides, create branches, open PRs, and manage Issues.
- **Run bulk backups with zero AI quota**: When syncing hundreds of documents, PDFs, images, or archives, double-click `sync.bat` to push via native local Git with **0 AI quota cost**.
- **Onboard effortlessly even as a beginner**: Hand this repository link to your AI Agent; it will explain pros/cons and recommendation ratings first, ask how you want to use it, and then coach you one manual click at a time without asking for secrets.

---

## Author's Purpose (Why I Built This)

In daily AI subscription usage, I kept running into a practical imbalance: **Gemini App (desktop/web) quotas are generous and often go unused**, while **developer agent quotas like Antigravity run out quickly**.

I built this repository to **offload routine local file reading/writing, GitHub uploads, and repository housekeeping off scarce dev-agent quotas**:
- Use your abundant **Gemini Desktop quota** when you want conversational formatting, README updates, and repository organization;
- Use the **local one-click Git script** for **0 AI quota** when doing bulk or binary backups.

All real-world gotchas encountered during setup (PowerShell 5.1 encoding, bracketed paths, subfolder sparse-checkout, and the fact that Windows Gemini Desktop requires an OAuth App for GitHub MCP) are documented here so you don't have to rediscover them.

---

## 30-Second Quick Pick: By Device

- **【PC / Desktop】Simplest & most reliable daily backup** → **Plan 1 (Rating: ★★★★★)**: drop files in your local folder → double-click `sync.bat`, **0 AI quota**.
- **【PC / Desktop】Chat-based editing, link fixes, PRs & Issues** → **Plan 2 (Rating: ★★★★☆)**: Windows Gemini Desktop Task mode + GitHub OAuth MCP (2-min one-time OAuth setup).
- **【Mobile / PC Off】Push bulk files or `.zip` archives anytime** → **Plan 3 (Rating: ★★★★★)**: save to Google Drive `GitHub_Outbox/<repo>/` → **after AI finishes saving all files** → tap `Run workflow` in GitHub Mobile App (then close the app right away).
- **Best overall setup**: **Coexist all three (★★★★★)**—just start a chat with **`[PC]`** or **`[Mobile]`** so the AI always gives you the exact right channel!

> **Use the Right AI Window**:
> - **Plan 1 initial setup**: Give this repo to a **local terminal agent** (such as Antigravity) so it can generate scripts directly; a plain web chat can only coach you verbally step by step.
> - **Plan 2 daily usage**: Must run in **Windows Gemini Desktop (Task mode)** — web and mobile cannot mount local folders.

---

## Two Separate Plans & Their Clear Boundaries

To avoid confusion, **Plan 1** and **Plan 2** are described separately below. They use **completely different pipelines** with distinct responsibilities.

### Plan 1: Local Git + One-Click Script (`sync.bat` / `sync.ps1`)

> **Role**: A pure **local incremental sync tool** — daily runs never go through an AI chat.  
> **Beginner Rating**: ★★★★★ (Most reliable, environment-friendly, 0 daily AI quota)

- **Document**: [`docs/plans/plan1_local_git_agent_sync_2.en.md`](./docs/plans/plan1_local_git_agent_sync_2.en.md) ([中文](./docs/plans/plan1_local_git_agent_sync_2.md))
- **What it handles**: **All file types** in your local folder (code, Markdown, PDFs, Word docs, images, zip archives, and **300+ file** batches; single file ≤ 100 MB). Also supports syncing only a single repo subfolder via `git sparse-checkout`.
- **Pipeline**: **Git for Windows + GitHub CLI (`gh`)** authenticating locally via Windows credential storage.
- **Daily AI quota**: **0 AI quota** (optional tiny setup cost if you ask an agent to generate the scripts once).
- **Daily usage**: Open your local folder → **double-click `sync.bat`** → type a note or press Enter.
- **Pros & Cons**:
  - ✅ Pros: Handles any file type and large batches, 0 AI quota, set once and forget.
  - ⚠️ Limits: Will **not** rewrite notes, tidy repo structure, fix broken links, open PRs, or manage Issues.

---

### Plan 2: Windows Gemini Desktop Task + GitHub Official Remote MCP

> **Role**: A **conversational AI repository manager** — use plain language in Gemini Desktop to read/write local files and manage GitHub.  
> **Beginner Rating**: ★★★★☆ (Smartest workflow; requires a one-time 2-minute GitHub OAuth App setup)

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
> **Beginner Rating**: ★★★★★ (End-to-end verified; 0 daily AI quota)

- **Guide & Templates**: [`docs/plans/plan3_gdrive_dual_sync_guide.en.md`](./docs/plans/plan3_gdrive_dual_sync_guide.en.md) ([中文](./docs/plans/plan3_gdrive_dual_sync_guide.md)), [`.github/workflows/sync-from-gdrive.yml`](./.github/workflows/sync-from-gdrive.yml), [`scripts/sync_gdrive_bridge_example.ps1`](./scripts/sync_gdrive_bridge_example.ps1)
- **Key Workflow Parameters** (full table & troubleshooting in Plan 3 guide):
  - **Inputs**: `target_subdir` (defaults to `inbox/gdrive`; pass `.` or `ROOT` for repo root), `unzip_archives` (`true`), `export_google_docs` (`false`), `commit_message` (optional), `debug_listing` (`false`, hides filenames), `mirror_delete` (`false`, non-root only).
  - **Variable / Secrets**: `TARGET_SUBDIR`, `GDRIVE_SA_JSON`, `GDRIVE_FOLDER_ID`.
  - **Default semantics**: **Non-destructive** (no `--delete`); logs & Actions Summary never print filenames or credentials.
- **What it handles**: Save Gemini outputs (loose files, folders, or `.zip` archives) into `GitHub_Outbox/<repo>/` on Google Drive; then tap **Run workflow** in the GitHub Mobile App / browser to pull via GitHub Actions + `rclone` (safe `.zip` extraction, zip-bomb/secret/case-collision guards) and push natively—even when your PC is off. On Windows, you can also bridge `G:` Drive → a separate local Git repo via `robocopy`.
- **Daily AI quota**: **0 Antigravity quota** (GitHub Actions is unlimited/free for public repos, 2,000 mins/month free for private repos).
- **Daily timing rule (crucial)**: **Wait for Gemini to finish saving all files first → Gemini reminds you → open GitHub Mobile App and tap Run workflow → close the app right away** (do not trigger mid-chat or tap Cancel).
- **Key gotchas**: **Never put `.git` inside `G:` Drive**; move Google Drive Desktop's cache off `C:` onto a larger drive; and make sure you share the folder with the **Service Account email** (not your own Gmail address).

---

### Isolation & Coexistence Summary (Purpose · Trade-offs · Use Cases)

| Dimension | Plan 1 (Local Script) | Plan 2 (Gemini MCP) | Plan 3 (Google Drive Dual-Sync) |
| :--- | :--- | :--- | :--- |
| **Core purpose** | Local one-click incremental backup for all file types | Conversational AI repo manager (edit docs, PRs, Issues) | PC-optional, mobile-triggered cloud relay for bulk uploads |
| **Key strengths** | Most reliable, 0 AI quota, PDFs/images/300+ files | No terminal commands, uses abundant Gemini App quota | Bypasses MCP 100-file/size limits, auto-unzips `.zip`, zero disconnects |
| **Trade-offs** | PC must be on; won't rewrite docs or open PRs | Plain text ≤ 100 KB only; local connector can drop; 2-min OAuth setup | One-way sync (no auto-delete); one-time Service Account + folder share |
| **Best use case** | High-volume local archives, code, media & PDFs | Chat-based drafting, fixing links, branching & Issues | Mobile/remote workflows & large Gemini batches saved to Google Drive |
| **Where it runs** | Local PowerShell / `sync.bat` | Windows Gemini Desktop Task chat | GitHub Actions cloud (or local `robocopy` bridge) |
| **Auth method** | `gh auth login` + `gh auth setup-git` | GitHub OAuth App (Client ID + Secret) | Google Service Account JSON + single shared folder |
| **AI quota** | **0 AI quota** | **Gemini App quota** (0 Antigravity quota) | **0 Antigravity quota** |
| **Coexistence** | Yes — all three target the same repo via `git pull --rebase` without conflict. | Same | Same |

---

## Repository Structure

```text
Gemini-Win-GitHub-Sync/
├── .github/workflows/
│   └── sync-from-gdrive.yml            # Plan 3 cloud workflow (mobile trigger + safe .zip unzip)
├── README.md / README.en.md            # Bilingual overview, trade-offs & navigation
├── STEP_BY_STEP_GUIDE.md / .en.md      # Bilingual beginner guide (command-relay edition)
├── AGENT_GUIDE.md                      # AI Agent routing, coaching protocol & safety rules
├── SETUP_LESSONS_AND_FAQ.md            # Hands-on gotchas (BOM/brackets/OAuth/case conflicts)
├── sync.bat / sync.ps1                 # Plan 1 one-click local sync scripts
├── docs/
│   ├── plans/                          # Primary guides for Plans 1, 2 & 3
│   │   ├── plan1_local_git_agent_sync_2.md
│   │   ├── plan2_gemini_desktop_task_github_mcp_1.md
│   │   └── plan3_gdrive_dual_sync_guide.md
│   └── archive/                        # Legacy drafts (skip by default)
│       └── plan1_local_git_agent_sync_1.md
└── scripts/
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
| [./SETUP_LESSONS_AND_FAQ.en.md](./SETUP_LESSONS_AND_FAQ.en.md) / [ZH](./SETUP_LESSONS_AND_FAQ.md) | **Hands-On Lessons & FAQ (EN/ZH)**: PowerShell BOM & bracket paths, sparse-checkout, OAuth MCP setup, Plan 3 Service Account troubleshooting & case-collision fixes | Read when configuring or troubleshooting |
| [./docs/plans/plan1_local_git_agent_sync_2.en.md](./docs/plans/plan1_local_git_agent_sync_2.en.md) / [ZH](./docs/plans/plan1_local_git_agent_sync_2.md) | **Plan 1 Primary Guide & Task Spec (EN/ZH)**: local Git init, credential checks, and zero-quota `sync.bat` | Read **only** when the user picks Plan 1 |
| [./docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md) / [ZH](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md) | **Plan 2 Primary Guide & Task Spec (EN/ZH)**: Windows Gemini Task + GitHub official MCP (OAuth) setup & upload | Read **only** when the user picks Plan 2 |
| [./docs/plans/plan3_gdrive_dual_sync_guide.en.md](./docs/plans/plan3_gdrive_dual_sync_guide.en.md) / [ZH](./docs/plans/plan3_gdrive_dual_sync_guide.md) | **Plan 3 Primary Guide (EN/ZH)**: Google Drive staging + GitHub Actions / local `robocopy` dual-sync guide & FAQ | Read **only** when the user picks Plan 3 |
| [./.github/workflows/sync-from-gdrive.yml](./.github/workflows/sync-from-gdrive.yml) | **Plan 3 Cloud Workflow Template**: `rclone` pull, safe `.zip` extract, security/case guards, native `git push` | Add to target repo for cloud sync |
| [./scripts/sync_gdrive_bridge_example.ps1](./scripts/sync_gdrive_bridge_example.ps1) | **Plan 3 Local Bridge Example**: PowerShell 5.1 `robocopy` one-way sync from `G:` Drive (UTF-8 BOM) | Reference when wiring local `G:` bridge |
| [./docs/archive/plan1_local_git_agent_sync_1.md](./docs/archive/plan1_local_git_agent_sync_1.md) | *(Legacy Archive)* Earlier Plan 1 draft superseded by `_2.md` | **Skip by default**; do not use as entry point |

---

## 3-Step Quick Start (No Command-Line Memorization Needed)

1. **Pick a plan**: Use the 30-Second Decision Guide above to choose Plan 1, Plan 2, or both.
2. **Send to the right AI Agent**: Share this repository URL or [`STEP_BY_STEP_GUIDE.en.md`](./STEP_BY_STEP_GUIDE.en.md) with your AI Agent (local terminal agent like Antigravity for Plan 1 setup; Windows Gemini Desktop Task mode for Plan 2).
3. **Follow one manual step at a time & confirm**: The agent explains pros/cons and ratings, tells you clearly which actions require manual clicks in GitHub Web or Windows Gemini Desktop (one step at a time), and always shows a file checklist before pushing.

---

## 3 Essential Ground Rules Before You Start

- **Gemini's built-in GitHub integration is currently read-only**: Web and mobile cannot mount local folders or push files directly—use Windows Desktop with Plan 1 (local Git) or Plan 2 (custom GitHub MCP).
- **Public does not mean writable**: Keep personal study notes and materials in a **Private** repository; making a repo Public never grants write access.
- **Never place secrets in a synced folder or chat**: Keep `.env`, `auth.json`, `*.pem`, `*.key`, API keys, OAuth secrets, and GitHub tokens out of connected directories and chat prompts. If leaked, immediately **Revoke** on GitHub.

---

## Instructions for AI Agents (Interactive Launch Rule)

> When a user sends you this repository link or `README.en.md`, follow these rules and consult [AGENT_GUIDE.md](./AGENT_GUIDE.md) and [STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md):
> 1. **Share pros/cons & ratings first, then ask**: Clearly compare **Plan 1 (★★★★★ most reliable, 0 AI quota, all file types, no AI doc editing)**, **Plan 2 (★★★★☆ conversational upload & repo management, uses Gemini App quota, ≤ 100 KB plain text only, 2-min OAuth setup)**, and **Coexist (★★★★★)**, remind the user which AI app each plan needs, and **ask which one they want**.
> 2. **Respect human-only steps & coach one step at a time**: Signing in to GitHub, creating a repo, running `gh auth login`, creating an OAuth App, and clicking Connect in Gemini Desktop require **manual human clicks**. Tell the user **which app/webpage to open → which button to click → what to enter → wait for them to reply "done"**, never pretending to automate these or asking for secrets.
> 3. **Load on demand to save tokens**: Do **not** read all three full plan documents up front, and **always skip legacy `docs/archive/plan1_local_git_agent_sync_1.md`**. Once the user chooses a plan, read only the matching primary file.
> 4. **Use copy-paste CLI relays whenever possible**: Prefer giving the user a 1-line `gh` command (e.g. `Get-Content -Raw -LiteralPath "<key.json>" | gh secret set ...`) rather than fragile web forms. **Never ask the user to paste secrets into chat.**
> 5. **Always confirm before writing**: Before any `git push` or MCP write call, show the `Add / Update / Skip` checklist and commit message and wait for explicit approval.
> 6. **Plan 3 post-delivery handoff**: After saving **all** files into `GitHub_Outbox/<repo>/`, explicitly tell the user to open GitHub Mobile App and tap `Run workflow` **now**, note they can immediately close the app (do not tap Cancel), and link `https://github.com/<user>/<repo>/actions`.
> 7. **Device tag & split-window workflow**: If the user doesn't specify `[PC]` or `[Mobile]` when asking about paths or mobile actions, confirm their device in one line first (never show `D:` / `G:` paths on mobile). For large projects, suggest splitting a **Creation Chat** (saves files + outputs a short handoff note) from a **Sync Chat** (handles pushing & logs only). See [AGENT_GUIDE.md](./AGENT_GUIDE.md) section 2.5.

---

## Resolving Sync Conflicts (Coexisting Plans & Windows Case Collisions)

When using both local `sync.bat` and GitHub Web or Plan 2 (MCP), you may occasionally see:
`error: The following untracked working tree files would be overwritten by merge`

This is **not** repository or script corruption—it is Git's built-in protection against overwriting untracked local files (commonly triggered on case-insensitive Windows when remote has `AGENT_GUIDE.md` and local has an untracked `agent_guide.md`). Resolve it safely in 3 steps (see [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md) for full hands-on lessons):

1. **Back up first**: Copy the conflicting local file(s) outside the repository.
2. **Sync with remote**: Remove or move the untracked colliding file(s), then run `git pull --rebase --autostash origin main`.
3. **Apply & push**: If you want to keep your local edits, copy your backed-up content into the tracked file(s) (matching remote casing) and double-click `sync.bat` to push. **Never use `git push --force`.**
