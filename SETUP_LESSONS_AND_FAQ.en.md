# Hands-On Lessons & FAQ: Windows + Git + Gemini Desktop MCP + Google Drive (Three-Plan Edition)

[Back to English Overview](./README.en.md) | [中文版](./SETUP_LESSONS_AND_FAQ.md) | [🤖 AI Agent Guide](./AGENT_GUIDE.md)

This document captures real-world lessons from setting up all three plans from scratch on Windows 10/11: **Plan 1 (local Git + `sync.bat`)**, **Plan 2 (Windows Gemini Desktop Task + GitHub official remote MCP)**, and **Plan 3 (Google Drive staging + GitHub Actions / local `robocopy`)**. It highlights the exact pitfalls that trip up beginners—including **OAuth vs. PAT** in Gemini Desktop and **Service Account email vs. personal Gmail** in Google Drive sharing.

---

## 1. Division of Roles & Coexistence

All three plans are **free within official free tiers**, **support Private repositories**, and **can safely coexist on the same GitHub repo**:

| Dimension | Plan 1: Local Git + One-Click Script | Plan 2: Gemini Desktop Task + GitHub MCP | Plan 3: Google Drive + GitHub Actions / `robocopy` |
| :--- | :--- | :--- | :--- |
| **Core capability** | Full/incremental local ↔ GitHub sync | Chat-based upload, repo reading, branching, PRs & Issues | **Mobile-triggered push even when PC is off**, auto-unzip `.zip` & bulk sync |
| **Best file types** | All types (PDFs, images, 300+ files) | **Plain text / Markdown / code ≤ 100 KB** | Loose files, folders & `.zip` archives (≤ 95 MB per file) |
| **Daily workflow** | Double-click `sync.bat` → Enter | Open a new Task window in Gemini Desktop | Save to `GitHub_Outbox/<repo>` → tap **Run workflow** on mobile (close app immediately) |
| **Daily AI quota** | **0 AI quota** | **Gemini App quota** (0 Antigravity quota) | **0 Antigravity quota** |

---

## 2. Plan 1 Real-World Pitfalls & Fixes

### 2.1 PowerShell 5.1 Chinese Encoding Errors
- **Symptom**: Windows 10/11 ships PowerShell 5.1, which reads BOM-less UTF-8 scripts using the system code page—garbling Chinese prompts or breaking string parsing.
- **Fix**:
  1. Always save `sync.ps1` as **UTF-8 with BOM** (`EF BB BF`).
  2. Start `sync.bat` with `chcp 65001 >nul`, and set `[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)` inside `sync.ps1`.

### 2.2 Square Brackets `[ ]` in Local Paths
- **Symptom**: If a folder path contains brackets (e.g. `D:\Projects\[01]Notes`), PowerShell's `Set-Location`, `Test-Path`, `Get-Item`, and `Copy-Item` interpret `[01]` as wildcard ranges and fail to locate the folder.
- **Fix**: Always pass **`-LiteralPath`** on path cmdlets. **Subtle PowerShell 5.1 trap**: when `$PWD` itself contains `[12]`, calling `Test-Path -LiteralPath` with a **relative** path can still return `False`! Always build the full path and use `[System.IO.File]::Exists($fullPath)` + `[System.IO.FileInfo]::new($fullPath)` (and pass `-c core.quotepath=false -uall` to `git status`/`ls-files` so Chinese names and new untracked subfolders are never skipped):
  ```powershell
  Set-Location -LiteralPath $PSScriptRoot
  $fullPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($PSScriptRoot, $relPath))
  [System.IO.File]::Exists($fullPath)
  ```

### 2.3 `gh` Is Logged In, Yet `git push` Fails Auth
- **Symptom**: `gh auth status` shows logged in, but `git push` or `sync.bat` still prompts for credentials or fails.
- **Fix**: Check `git config credential.helper`, run **`gh auth setup-git`** once, and keep the `origin` URL on **`https://`** (matching `gh`'s default HTTPS protocol).

### 2.4 Syncing Only One Subfolder (`sparse-checkout`)
- **Pitfall**: Git cannot accept a subfolder web URL (`.../tree/main/inbox/gemini/pending`) as a remote URL.
- **Fix**: Use `git sparse-checkout` to bind only the target subfolder while keeping `sync.bat` working:
  ```powershell
  git clone --no-checkout https://github.com/<owner>/<repo>.git
  cd <repo>
  git sparse-checkout init --cone
  git sparse-checkout set "inbox/gemini/pending"
  git checkout main
  ```

---

## 3. Plan 2 (Gemini Desktop + GitHub MCP) Verified Setup Path

### 3.1 Why Web / Mobile Gemini Cannot Mount Local Folders
- Web and mobile Gemini cannot access your Windows hard drive directly, and the built-in GitHub integration is **read-only**.
- Local folder access + writing to GitHub requires **Windows Gemini Desktop (Task mode)** paired with a custom MCP connector.

### 3.2 Real Menu Entry & Critical OAuth Finding
- Menu path: **Settings (bottom-left) → Connected Apps → `+ Custom` (top-right)** → enter `https://api.githubcopilot.com/mcp/` (free, no Copilot subscription required).
- **Critical finding**: The Windows Gemini Desktop dialog **does not provide a PAT or custom HTTP Header field**. It prompts for **OAuth Client ID and Client Secret**.

### 3.3 Verified 4-Step OAuth App Setup
1. Click **Copy redirect URI** inside the Gemini Desktop dialog.
2. Open [`https://github.com/settings/applications/new`](https://github.com/settings/applications/new) and register an OAuth App with the copied Redirect URI as the **Authorization callback URL**.
3. Copy the **Client ID** and generate a **Client Secret**, paste both back into Gemini Desktop, click **Next**, and authorize in the browser.
4. Once Gemini displays **`GitHub MCP Server`** with its **46 tools** (`create_or_update_file`, `push_files`, etc.), click **Connect / Link**, then **open a new Task chat** and attach your local folder.

### 3.4 Secret Safety
- Never paste a `Client Secret`, PAT, password, or private key into chat or synced files. If leaked, immediately **Revoke / Delete** it on GitHub and regenerate.

---

## 4. Plan 3 (Google Drive + GitHub Actions / `robocopy`) Pitfalls

1. **Copying the parent `GitHub_Outbox` ID instead of the subfolder ID**: Always **double-click into `<repo-name>`** first before copying the 33-character ID after `/folders/`.
2. **Green run with `Staged 0 file(s)`**: Most commonly caused by forgetting to share the folder with the **Service Account email** (`xxx@project-id.iam.gserviceaccount.com`)—not your personal `@gmail.com`. Google Drive API silently returns an empty list with HTTP 200 instead of 403.
3. **`Error 403: Google Drive API has not been used in project ...`**: Click the `activationUrl` printed in the Actions log, press **Enable**, wait 10–30 seconds, and re-run.
4. **Secret name rejected in browser UI**: Browser auto-translation or stray spaces/colons break the Name field. Disable translation or use `gh secret set` in PowerShell (piping the `.json` file locally so it never enters chat).
5. **Windows shows `G:` as ~249 GB instead of 5 TB**: Google Drive Desktop defaults its cache to `C:`, and Windows displays `min(cloud quota, cache drive size)`. Move the cache to a larger drive (e.g. `X:\GoogleDriveLocalCache`) to restore accurate `5.00 TB` reporting and protect `C:`.
6. **Timing & cancel button**: Always wait until AI finishes saving **all** files into `GitHub_Outbox/<repo>/` before tapping **Run workflow** on mobile. Once confirmed, close the app right away—**do not tap Cancel**.
7. **Reusing across repos & `.git` isolation**: Share the parent `GitHub_Outbox` folder once with the Service Account email so new subfolders inherit Viewer access. **Never place `.git` inside `G:` Drive**—use `robocopy` one-way sync into a separate local repo.
8. **Mobile native `.md` editing (Dec 2026)**: Android/iOS Google Drive & Docs support native preview and editing of `.md` / `.markdown` files without converting them to Google Docs. Edit directly inside `GitHub_Outbox/<repo>/`, leave `export_google_docs` off, and tap **Run workflow** in the GitHub Mobile App.
9. **Security advisory note (`mcp-server-git` v2.9.0)**: On Dec 18, 2026, MCP reference servers `v2.9.0` fixed a credential-redaction bug in local `mcp-server-git` where `git_remote` could leak `ext::` remote command lines containing tokens (affected versions: Nov 4 – Dec 11, 2026). None of the three plans in this repository use local `mcp-server-git` (they use local `git.exe` + `gh`, GitHub's hosted remote MCP, and GitHub Actions + `rclone`), so they are **not affected**. If you separately installed local `mcp-server-git` elsewhere, upgrade to `2026.12.18` (`v2.9.0`) or newer.
10. **Release note (`GitHub MCP Server 2.4.2`)**: Released Dec 22, 2026—`get_file_blame` is now available without Insiders mode, and the approval prompt before assigning an Issue to Copilot can be toggled separately.
11. **Architectural boundaries & ongoing hygiene**:
    - **One-way relay, not two-way mirror**: Renames/deletions in Google Drive do not remove old files on GitHub unless `mirror_delete` is explicitly enabled; GitHub Web edits are not copied back to Drive.
    - **Archive old `.zip` files**: The workflow warns when ≥ 5 archives or > 50 MB of ZIPs sit in the outbox so Actions runs stay fast.
    - **Rotate static Service Account keys**: Rotate the JSON key manually every ~6 months and delete the old key in Google Cloud.
    - **Keep GitHub Actions notifications enabled**: If you close the mobile app right after tapping **Run workflow**, notifications alert you if guardrails block a run.
    - **OAuth App scope awareness**: Plan 2's OAuth `repo` scope covers all writable repos on your account (including private ones), so always require checklist confirmation before writes.
12. **【Common Trap】Clicking "Re-run" on an old failed run still fails after fixing the workflow**:
    - **Why**: GitHub Actions' **Re-run / Re-run failed jobs** always re-executes the **old workflow YAML snapshot** from when that run was created—it does **not** pick up later commits to `sync-from-gdrive.yml`.
    - **Fix**: After editing the workflow, return to **Actions → `Sync from Google Drive`** and click the top **Run workflow** button to start a fresh run (ignore old red history entries).
13. **"Enable debug logging" does not bypass guardrails**:
    - GitHub's **Enable debug logging** only adds system `##[debug]` traces; the workflow's `debug_listing=true` input only lists visible filenames. Neither disables secret/size/case checks—fix the flagged file first before running again.
14. **Synthetic fake tokens inside test files tripping `[SUSPECTED_SECRET]`**:
    - First confirm the flagged line is genuinely a fake test fixture (if real, **revoke immediately**).
    - Next check whether the folder has a **SHA256 manifest** locking that file's hash:
      - No manifest lock: replace the literal with dynamic concatenation (e.g. `"ghp" + "_" + ...`).
      - Manifest-locked (must not alter the sealed package): add an **exact-SHA256 single-file exemption** only in that target repo's workflow (a 1-byte edit invalidates it)—never weaken the generic template rules.

---

## 5. Multi-Plan Coexistence & Windows Case Collisions

1. **Pull before push is normal**: After MCP or GitHub Actions pushes to `main`, the next local `sync.bat` run automatically executes `git pull --rebase --autostash origin main` before pushing local edits.
2. **Avoid Windows case collisions**: GitHub is case-sensitive while Windows is not. Never keep an untracked `agent_guide.md` when remote already tracks `AGENT_GUIDE.md`, or `sync.bat` will abort with `untracked working tree files would be overwritten by merge`.
   - **Safe 3-step fix**: Back up the conflicting local file outside the repo → move/remove the untracked local copy → run `git pull --rebase --autostash origin main` → copy edits back into the tracked file (matching remote casing) and push with `sync.bat`. **Never run `git push --force`.**
