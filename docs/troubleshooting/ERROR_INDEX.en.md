# Error Lookup Index (Token-Saving AI Material Library)

[Back to English Overview](../../README.en.md) | [中文版](./ERROR_INDEX.md) | [Full Lessons & FAQ](../../SETUP_LESSONS_AND_FAQ.en.md) | [🤖 AI Agent Guide](../../AGENT_GUIDE.md)

> **AI Agent Rule (Do NOT read the whole repo first!)**  
> When given an error log or screenshot, **`grep` / match the keyword in this table first** and return the 1-step fix immediately. Only open `SETUP_LESSONS_AND_FAQ.en.md` if no row matches.  
> All examples are redacted placeholders—**never commit real secrets, private keys, or personal emails here.**

---

## 1. Plan 1: Local Git / `sync.ps1` / PowerShell 5.1

| Error Keyword / Symptom | Root Cause (1 line) | 1-Step Fix |
| :--- | :--- | :--- |
| `Test-Path -LiteralPath` returns `False` / `[12]` bracket error | PS 5.1 still wildcard-expands `[ ]` inside `$PWD` for relative paths | Build full path and use `[System.IO.File]::Exists($fullPath)` + `[System.IO.FileInfo]::new($fullPath)` |
| Chinese filename skips >95 MB or secret scan | Git escapes non-ASCII paths and collapses new untracked subfolders | Use `git -c core.quotepath=false status --porcelain -uall` and `git -c core.quotepath=false ls-files` |
| Garbled Chinese / syntax error in `sync.ps1` | PS 5.1 reads BOM-less UTF-8 with the system code page | Save `sync.ps1` as **UTF-8 with BOM** (`EF BB BF`) and keep `chcp 65001 >nul` in `sync.bat` |
| `gh` logged in yet `git push` prompts/fails | `credential.helper` unbound or SSH/HTTPS mismatch | Run `gh auth setup-git` and keep `origin` on `https://` |
| `fatal: couldn't find remote ref main` | Empty remote repo has no branch yet, script still pulled | Upgrade to latest `sync.ps1` (checks `git ls-remote --heads` first and skips pull when empty) |
| `untracked working tree files would be overwritten by merge` | Case-insensitive Windows colliding with remote filename casing | Back up conflicting local file → move untracked copy → `git pull --rebase --autostash origin main` → copy back matching remote casing (never `--force`) |
| `[大小写冲突拦截]` / `[体积拦截]` / `[安全拦截]` | Guardrails blocked a violation safely | Fix casing, move >95 MB file out, or inspect flagged rule (no plaintext echoed) |
| Normal notes (e.g. `llm_token_notes.md`) silently missing | Legacy `.gitignore` had overly broad `*secret*` / `*token*` / `*credential*` | Narrow `.gitignore` to `*secret*.json` / `*credential*.json` / `*.token`; let scripts warn loudly |
| Git rejects `.../tree/main/<subdir>` URL | Git cannot use subfolder web URLs as remotes | Use `git sparse-checkout init --cone` + `git sparse-checkout set "<subdir>"` |
| PowerShell CI test prints `[PASS]` yet exits `1` | Expected non-zero child exit code stayed in `$global:LASTEXITCODE` | Set `$global:LASTEXITCODE = 0` after passing the assertion |
| Unquoted filename with leading space clipped | `$line.Substring(3).Trim()` strips leading spaces | Use `$line.Substring(3).TrimEnd()` |

---

## 2. Plan 2: Windows Gemini Desktop Task + GitHub OAuth MCP

| Error Keyword / Symptom | Root Cause (1 line) | 1-Step Fix |
| :--- | :--- | :--- |
| No PAT/Header box / "automatic registration not supported" | Windows Desktop dialog requires an OAuth App | Click **Copy redirect URI** → register GitHub OAuth App → paste `Client ID` + `Client Secret` |
| 46 GitHub tools missing after linking | Old chats do not refresh newly linked MCP tools | Confirm **Connected / Linked**, then **open a new Task chat** |
| `401` authorization failed | Wrong `Client ID`/`Secret` or Callback URL mismatch | Match Redirect URI character-for-character (never paste/screenshot secrets into chat) |
| `403` permission denied | Account lacks write access on target repo | Check repo ownership/collaborator access (keep repo Private) |
| `409` / `422` conflict | Updating a file without latest `sha` or concurrent change | Re-read target branch file `sha` before retrying |
| Binary files (PDF/Office/images/ZIP) fail or corrupt | MCP text API is only for plain text ≤ 100 KB | Use **Plan 1 (`sync.bat`)** or **Plan 3 (Google Drive + Actions)** |

---

## 3. Plan 3: Google Drive + GitHub Actions `rclone` / Local `robocopy`

| Error Keyword / Symptom | Root Cause (1 line) | 1-Step Fix |
| :--- | :--- | :--- |
| Green run with `Staged 0 file(s)` | Service Account email missing from Share list (silent HTTP 200 `[]`) | Share folder with `xxx@...iam.gserviceaccount.com` as **Viewer** (not personal Gmail) |
| `Error 403: Google Drive API has not been used...` | GCP project owning the JSON key has Drive API disabled | Open `activationUrl` in log → click **Enable** → wait 10–30s and re-run |
| Secret name rejected in GitHub UI | Browser auto-translation or stray spaces/punctuation | Turn off translation or use `gh secret set` via PowerShell |
| `Missing secret GDRIVE_SA_JSON` / `Invalid GDRIVE_FOLDER_ID format` | Typo in secret name, parent ID, or full URL pasted | Double-click into `<repo-name>` and copy only the 33-char ID after `/folders/` |
| **Clicking "Re-run" after fixing workflow still fails** | **Re-run always executes the old YAML snapshot** | Return to **Actions → `Sync from Google Drive`** and click the top **Run workflow** button |
| "Enable debug logging" still fails guardrails | Neither `##[debug]` nor `debug_listing=true` bypasses checks | Fix the flagged file/token before starting a fresh run |
| `[SUSPECTED_SECRET:GITHUB_TOKEN]` on test fixture | Regex matched a realistic mock `gh[pousr]_` / `github_pat_` string | ① Confirm not real (if real, revoke!); ② Check SHA256 manifest: **unlocked** → dynamic concat; **locked** → exact-SHA256 single-file exemption only in that target repo's workflow |
| `[SENSITIVE_NAME:...]` / `[CASE_COLLISION...]` / `[PROTECTED_DIR]` / `nested zip` / `exceeded ceiling` | Guardrail blocked a risky entry | Fix casing, remove sensitive/nested zip entries, and run fresh |
| `mirror_delete=true is forbidden` / `cannot be combined with max_age` / `staged file count is 0` | Destructive-sync safety guard | Disable `mirror_delete`, or use only on non-root, non-empty targets without `max_age` |
| `G:` Drive shows ~249 GB instead of 5 TB | Windows reports `min(cloud quota, cache drive size)` | Move Google Drive Desktop cache to a larger drive |
| Download phase >60s / sluggish | Old delivered bundles accumulated inside `GitHub_Outbox` | Archive completed bundles out of `GitHub_Outbox`, or pass `max_age` (e.g. `24h` / `7d`) |
| `Install rclone` hangs on `apt-get` | Legacy workflow relies on Ubuntu apt mirrors | Update to pinned `rclone v1.76.1` + SHA256-verified workflow |
| Channel B `robocopy` copies raw `.zip` without unzipping | Channel A auto-unzips; Channel B only copies files | Use Channel A for auto-unzip, or unpack in Drive first |
| Mobile run shows `cancelled` | Tapped Cancel while viewing the run | Close the app right after confirming **Run workflow** |
| Worried about `mcp-server-git` `ext::` token leak | Dec 2026 `v2.9.0` advisory only affects local `mcp-server-git` | **Not affected**: none of the 3 plans use local `mcp-server-git` (see [SECURITY.md](../../SECURITY.md)) |

---

## 4. Appending a New Error (For AI Maintainers)

Append **1 compact redacted row** only (keep this file fast to scan):

```markdown
| `<exact error keyword>` | `<1-line root cause>` | `<1-step actionable fix>` |
```
