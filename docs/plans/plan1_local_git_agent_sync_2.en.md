[Back to English Overview](../../README.en.md) | [中文版](./plan1_local_git_agent_sync_2.md) | [Beginner Guide](../../STEP_BY_STEP_GUIDE.en.md) | [🤖 AI Agent Guide](../../AGENT_GUIDE.md)

# Plan 1: Windows Local Git + One-Time AI Agent Setup & Zero-Quota Sync

This plan is built for **Windows 10/11** users who want to sync local study materials, notes, or code to a **GitHub repository** (Private or Public). **Core idea**: An AI agent (such as Antigravity) performs environment checks, Git initialization, safety rules, and script generation **once**; daily uploads run purely via local `git.exe` with **0 AI quota cost**.

---

## 1. Capabilities

- **Bind any local folder to a GitHub repo** (Private or Public, empty or non-empty, including single-subfolder `sparse-checkout`).
- **Two-layer secret & large-file blocking**: Initial scan during setup plus secondary filename and > 95 MB checks inside `sync.ps1` on every run.
- **One-click zero-quota incremental sync**: PowerShell 5.1 / 7+ compatible `sync.ps1` (UTF-8 with BOM + `-LiteralPath`) and double-clickable `sync.bat`.
- **Full Git version history** for rollback anytime.

---

## 2. How It Works & Boundaries

| Dimension | Strengths | Limits / Notes |
| :--- | :--- | :--- |
| **Privacy & Security** | Supports Private repos; direct PC → GitHub transfer | Never commit `.env`, API keys, tokens, or `*.pem`/`*.key` |
| **File Types & Size** | Handles Markdown, code, PDFs, Office, images, zip & 300+ file batches | GitHub single-file hard limit is 100 MB (script blocks > 95 MB) |
| **Cost & AI Quota** | **0 AI quota** for daily sync | Initial agent setup uses minimal quota (or can be done manually) |
| **Device Scope** | Double-click on Windows PC | PC must be on (use **Plan 3** when PC is off / on mobile) |

---

## 3. Prerequisites (Manual, ~3–5 Minutes)

1. Install **Git for Windows**: [https://git-scm.com/](https://git-scm.com/).
2. Install **GitHub CLI (`gh`)**: [https://cli.github.com/](https://cli.github.com/), then run in PowerShell:
   ```powershell
   gh auth login
   gh auth setup-git
   ```
   Choose **HTTPS** so `git` reuses `gh` credentials cleanly.
3. Create a GitHub repository (keep **Private** for personal files) and copy its HTTPS URL (`https://github.com/<owner>/<repo>.git`).

---

## 4. Interactive Agent Task Prompt (Copy & Send As-Is)

```markdown
# Task: Initialize Windows Local Git Repo & Generate Zero-Quota Sync Scripts

## 0. Interactive Launch Rule
If the user sends this document without filling in the required parameters (local folder path / GitHub repo URL):
1. Do not guess paths, fabricate URLs, or write any files.
2. Reply with the 5-line blank form below and wait for the user's reply before running Step 3.

> Please fill in and reply:
> 1. Local folder path (e.g. D:\StudyNotes):
> 2. GitHub repo URL (HTTPS recommended, e.g. https://github.com/user/repo.git):
> 3. Target branch (default main): main
> 4. Visibility (default Private): Private
> 5. Git author name / email (leave blank if already configured):

## 1. Pre-flight Gate (Read-Only)
1. Check `git --version`; if missing, stop and link `https://git-scm.com/`.
2. Confirm target folder exists (using `-LiteralPath`) and is NOT `C:\`, user home root, or whole `Desktop`.
3. Check `git config user.name` and `user.email`.
4. Check `gh auth status`, `git config --show-origin credential.helper`, HTTPS protocol alignment, and run `git ls-remote "<repo-url>"`. If `gh` is signed in but `credential.helper` isn't bound, run `gh auth setup-git` after user approval. Record whether remote is empty or non-empty.

## 2. Safety Scan & Windows Encoding
1. Scan filenames matching `.env`, `.env.*`, `auth.json`, `*token*`, `*secret*`, `*credential*`, `*.pem`, `*.key`, `id_rsa*`, `*.pfx`; scan text for key prefixes; flag files > 95 MB.
2. Create/update `.gitignore` to ignore system/temp files, targeted secrets (`.env`, `.env.*`, `auth.json`, `*.pem`, `*.key`, `id_rsa*`, `*.pfx`, `*secret*.json`, `*credential*.json`, `*.token` — avoid overly broad `*secret*`/`*token*`/`*credential*` so normal notes aren't silently dropped), and caches (`__pycache__/`, `node_modules/`, `.venv/`).
3. Configure local UTF-8 flags: `core.quotepath false`, `i18n.commitEncoding utf-8`, `i18n.logOutputEncoding utf-8`.

## 3. Init, Subfolder Option & Approval Gate
1. Run `git init -b <branch>` if needed and add `origin` (never overwrite a different `origin` without asking).
   - Optional single-subfolder mode: use `git sparse-checkout init --cone` + `git sparse-checkout set "<subdir>"`.
2. If remote already has commits, fetch first and confirm `git pull origin <branch> --rebase --allow-unrelated-histories` (never `--force`).
3. Show file count, total size, and list; wait for explicit approval before the first `git add -A`, `git commit -m "chore: initial sync"`, and `git push -u origin <branch>`.

## 4. Generate `sync.ps1` & `sync.bat`
1. `sync.ps1` (prefer reusing the verified root [`sync.ps1`](../../sync.ps1)):
   - Save as **UTF-8 with BOM** (`EF BB BF`) for Windows PowerShell 5.1.
   - Use `-LiteralPath` on PowerShell path cmdlets AND avoid relative `Test-Path -LiteralPath` when `$PWD` itself may contain `[ ]` (Windows PowerShell 5.1 quirk): build the full path and call `[System.IO.File]::Exists($fullPath)` + `[System.IO.FileInfo]::new($fullPath)`.
   - Use `git -c core.quotepath=false status --porcelain -uall` (with `.TrimEnd()`) and `git -c core.quotepath=false ls-files` so Chinese filenames and new untracked subfolders are never skipped.
   - Exit cleanly when there are no changes.
   - Enforce all guardrails before `git add -A`: Windows case-collision check, sensitive filename block, chunked 9-rule secret content scan (incl. `gh[pousr]_`/`github_pat_`, private keys, GCP SA JSON, JWT, Bearer, DB URL password, UTF-16 support, **no plaintext echo**), and > 95 MB block.
   - **Deletion confirmation gate**: When tracked files are deleted locally (`$xy -match 'D'`), list all deleted paths and require typing `Y` before proceeding (default abort) so accidental local deletes do not silently wipe remote files.
   - Prompt for optional commit message (default `sync: yyyy-MM-dd HH:mm:ss`).
   - Check `git ls-remote --heads origin <branch>` first: if remote branch exists, run `git pull --rebase --autostash origin <branch>` (print `git rebase --continue` / `--abort` on conflict); if empty remote, skip pull.
   - **Post-staging secondary check (fail-closed)**: After `git add -A` and before `git commit`, re-verify the **actual staged index** using NUL-delimited `git -c core.quotepath=false diff -z --cached --name-status` and `git cat-file --batch` (UTF-8 `stdin`) for case collisions, sensitive names, >95 MB, secret contents, and unapproved deletions; run `git reset --quiet` and abort on any violation or read error. (Closes the working-tree-to-staging gap; does not claim immunity to external processes concurrently mutating the Git index.) Test standalone via `sync.ps1 -VerifyStagedOnly`.
   - Commit and push with `git push -u origin <branch>` without `--force`, checking `$LASTEXITCODE` at every step.
2. `sync.bat`: `@echo off`, `chcp 65001 >nul`, `powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync.ps1"`, `pause`.

## 5. Safety Red Lines
- Never hardcode tokens/passwords.
- Never run `git push --force` or `git reset --hard`.
- Never run the first push without explicit confirmation.

## 6. Acceptance Report
Report: (1) environment/auth/remote state, (2) security scan findings, (3) commit SHA & branch link, (4) `sync.ps1` BOM/syntax & no-change test result.
```

---

## 5. Troubleshooting

- **Auth prompt on `sync.bat`**: Run `gh auth status`, then `gh auth setup-git`; verify `origin` uses `https://`.
- **Bracketed path `[ ]` or Chinese filename skipped**: In Windows PowerShell 5.1, relative `Test-Path -LiteralPath` still fails when `$PWD` contains `[ ]`; build full paths and use `[System.IO.File]::Exists($fullPath)`, plus `git -c core.quotepath=false status --porcelain -uall`.
- **Single-subfolder sync**: Use `git sparse-checkout init --cone` + `git sparse-checkout set "<subdir>"`.
- **PowerShell 5.1 garbled Chinese**: Save `sync.ps1` as **UTF-8 with BOM** and keep `chcp 65001 >nul` in `sync.bat`.
- **Leaked secret in a public repo**: Immediately **Revoke and regenerate** the key on the issuing service.
