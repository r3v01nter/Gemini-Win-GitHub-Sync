# Error Lookup Index (Token-Saving AI Material Library · 47 Cases)

[Back to English Overview](../../README.en.md) | [中文版](./ERROR_INDEX.md) | [Full Lessons & FAQ](../../SETUP_LESSONS_AND_FAQ.en.md) | [🤖 AI Agent Guide](../../AGENT_GUIDE.md)

> **AI Agent Rule (Do NOT read the whole repo first!)**  
> 1. **`grep` / match the error keyword below**—most cases resolve directly from the **1-Step Fix** column.  
> 2. Only open the **1 matching standalone case library** (40–90 lines each, detailed ZH cards) when you need full copy-paste commands:
>    - [01 · PowerShell 5.1 & Local Git (16 cases)](./cases/powershell_and_git_windows.md)
>    - [02 · Gemini Desktop Task + GitHub OAuth MCP (6 cases)](./cases/gemini_mcp_oauth.md)
>    - [03 · Google Drive & GitHub Actions (15 cases)](./cases/gdrive_and_github_actions.md)
>    - [04 · Security Guardrails, CI & Tooling (10 cases)](./cases/security_guardrails_and_ci.md)
> 3. All entries are redacted generic templates—**never commit real secrets, private keys, or personal emails.**

---

## 1. Windows PowerShell 5.1 & Local Git (Details: [powershell_and_git_windows.md](./cases/powershell_and_git_windows.md))

| ID | Error Keyword / Symptom | 1-Step Fix |
| :--- | :--- | :--- |
| `E-PS-01` | `Test-Path` / `Get-Content -LiteralPath` fails or returns `False` in `[12]` folder | Build full path and use `[System.IO.File]::Exists($fullPath)` / `ReadAllText` |
| `E-PS-02` | `fatal: not a git repository` / `Permission denied` (`System32`) | Use `Set-Location -LiteralPath "<dir>"` and verify `$PWD.ProviderPath` |
| `E-PS-03` | Chinese filename or new subfolder skips >95 MB / secret scan | Use `git -c core.quotepath=false status --porcelain -uall` and `ls-files` |
| `E-PS-04` | Garbled Chinese / syntax error in `sync.ps1` | Save `.ps1` as **UTF-8 with BOM**, keep `chcp 65001 >nul` in `sync.bat` |
| `E-PS-05` | `NativeCommandError` / `RemoteException` on Git `LF/CRLF` warning | Keep `$ErrorActionPreference = 'Continue'` around `git`/`gh`, check `$LASTEXITCODE` |
| `E-PS-06` | `<< 'PYEOF'` throws `MissingFileSpecification` in PowerShell | Use single-quoted here-string `@' ... '@ \| python -` |
| `E-PS-07` | Unquoted filename starting with space gets clipped | Use `$line.Substring(3).TrimEnd()` (not `.Trim()`) |
| `E-PS-08` | Non-interactive test of `sync.ps1` hangs on `Read-Host` | Pipe input: `"" \| powershell.exe ... -File sync.ps1` |
| `E-PS-09` | `robocopy` trailing `\"` escape / exit codes `1–7` treated as errors | `.TrimEnd('\')` non-root paths; treat `< 8` as OK and reset `$global:LASTEXITCODE = 0` |
| `E-PS-10` | `vssadmin` returns `correct permissions` error | Run inside an elevated (Administrator) terminal |
| `E-GIT-01` | `gh` logged in yet `git push` prompts/fails | Run `gh auth setup-git`; keep `origin` on `https://` |
| `E-GIT-02` | `fatal: couldn't find remote ref main` | Use latest `sync.ps1` (`git ls-remote --heads` skips pull on empty remote) |
| `E-GIT-03` | `failed to push ... (fetch first)` / `non-fast-forward` | Run `git pull --rebase origin main` then push (never `--force`) |
| `E-GIT-04` | `untracked working tree files would be overwritten by merge` | Back up → move untracked copy → `git pull --rebase --autostash origin main` → restore matching casing |
| `E-GIT-05` | Normal notes (e.g. `llm_token_notes.md`) silently ignored | Narrow `.gitignore` to `*secret*.json` / `*credential*.json` / `*.token` |
| `E-GIT-06` | Using `.../tree/main/<subdir>` as `git remote` fails | Use `git sparse-checkout init --cone` + `set "<subdir>"` |

---

## 2. Windows Gemini Desktop Task + GitHub OAuth MCP (Details: [gemini_mcp_oauth.md](./cases/gemini_mcp_oauth.md))

| ID | Error Keyword / Symptom | 1-Step Fix |
| :--- | :--- | :--- |
| `E-MCP-01` | No PAT/Header box / "automatic registration not supported" | Click **Copy redirect URI** → create GitHub OAuth App → paste `Client ID` + `Client Secret` |
| `E-MCP-02` | 46 GitHub tools missing after linking | Verify **Connected / Linked**, then **open a new Task chat** |
| `E-MCP-03` | Web/mobile Gemini cannot write local files or push | Use Desktop Task/Plan 1 on PC; Plan 3 when mobile or PC is off |
| `E-MCP-04` | `401` / `403` / `409` / `422` | Match Redirect URI (`401`), check repo write access (`403`), refresh `sha` (`409/422`) |
| `E-MCP-05` | PDF/Word/images/ZIP or >100 KB corrupt/fail | Switch to Plan 1 (`sync.bat`) or Plan 3 (Google Drive + Actions) |
| `E-MCP-06` | AI dumps a long essay or pretends to run local commands | Paste the README's 1-line starter prompt to enforce the wizard |

---

## 3. Google Drive & GitHub Actions (Details: [gdrive_and_github_actions.md](./cases/gdrive_and_github_actions.md))

| ID | Error Keyword / Symptom | 1-Step Fix |
| :--- | :--- | :--- |
| `E-GD-01` | Green run with `Staged 0 file(s)` | Add `xxx@...iam.gserviceaccount.com` as **Viewer** under Share (not personal Gmail) |
| `E-GD-02` | `Error 403: Google Drive API has not been used...` | Click `activationUrl` in log → **Enable** → wait 10–30s → run fresh |
| `E-GD-03` | `Invalid GDRIVE_FOLDER_ID format` or wrong folder | **Double-click into** `<repo-name>`, copy only the 33-char ID after `/folders/` |
| `E-GD-04` | Secret name rejected in GitHub UI | Turn off browser auto-translation or run `gh secret set` via PowerShell |
| `E-GD-05` | `G:` Drive shows ~249 GB instead of 5 TB | Move Google Drive Desktop cache to a larger drive |
| `E-GD-06` | Drive search for `GitHub_Outbox/<repo>` returns nothing | Drive search doesn't parse `/`; browse via **My Drive** |
| `E-GD-07` | Offline `G:` stopped the rest of `sync.ps1` | Upgrade to latest `sync_gdrive_bridge_example.ps1` (`$SkipGDriveBridge = $true`) |
| `E-GD-08` | Channel B `robocopy` copies raw `.zip` without unzipping | Use Channel A for auto-unzip, or unpack in Drive first |
| `E-GD-09` | Download >60s / `.git` locked on `G:` Drive | Archive old bundles or set `max_age` (`24h`); never place `.git` on `G:` |
| `E-GA-01` | **Clicking "Re-run" after fixing workflow still fails** | **Re-run always runs the old YAML snapshot**—click top **Run workflow** |
| `E-GA-02` | "Enable debug logging" still fails guardrails | Neither `##[debug]` nor `debug_listing=true` bypasses checks—fix flagged file |
| `E-GA-03` | Unchecked `unzip_archives` still unzips | Pass raw `RAW_*` via `env` and normalize in bash with `${RAW_*:-true}` |
| `E-GA-04` | `Install rclone` hangs on `apt-get` | Use pinned `rclone v1.76.1` + SHA256-verified workflow |
| `E-GA-05` | `Invalid max_age` / `mirror_delete` / `Snapshot mismatch` | Use `24h`/`7d`; two-phase `PREVIEW` (list + hash in Summary), then `DELETE:<count>:<sha256_16>` |
| `E-GA-06` | Mobile run shows `cancelled` / Node.js 20 warning | Close app after confirming (don't tap Cancel); pin `checkout` full SHA (`v7.0.1`) |

---

## 4. Security Guardrails, CI & Tooling (Details: [security_guardrails_and_ci.md](./cases/security_guardrails_and_ci.md))

| ID | Error Keyword / Symptom | 1-Step Fix |
| :--- | :--- | :--- |
| `E-SEC-01` | Synthetic test token triggers `[SUSPECTED_SECRET:GITHUB_TOKEN]` | Confirm fake → unlocked: dynamic concat; SHA256-locked: exact-SHA256 single-file exemption in target repo only |
| `E-SEC-02` | `[SENSITIVE_NAME]` / `[CASE_COLLISION]` / `[PROTECTED_DIR]` / `nested zip` / `exceeded ceiling` | Remove or repackage the flagged entry and run fresh |
| `E-SEC-03` | Worried about `mcp-server-git` `ext::` token leak | **Not affected** (no local `mcp-server-git`; see [SECURITY.md](../../SECURITY.md)) |
| `E-SEC-04` | Public Actions logs expose filenames | Remove default `rclone lsf -R`; use `git commit -q` / `git push -q` |
| `E-CI-01` | `[FAIL] secret-cross-chunk` | Insert whitespace before fake token so regex `\b` boundary holds |
| `E-CI-02` | PS regression test prints `[PASS]` yet exits `1` | Explicitly reset `$global:LASTEXITCODE = 0` after passing assertion |
| `E-CI-03` | `[BROKEN_LINK]` / `[MISSING_BOM]` / `[PYEOF_PARSE]` | Fix relative depth/case, re-save UTF-8 BOM, skip `repo-check.yml` self-scan |
| `E-CI-04` | `ModuleNotFoundError: No module named 'yaml'` | Install `pip install pyyaml` locally or trust `Repository Self-Check` CI |
| `E-CI-05` | SVG text clipped / `gh api` base64 diff misaligned | Render via headless browser & add height; strip `\s` before base64 decode |
| `E-CI-06` | `windows-latest` inline `shell: powershell` breaks on Chinese literals | Runner temp `.ps1` has no UTF-8 BOM; build Chinese strings via `[regex]::Unescape('\u...')` |

---

## 5. Appending a New Error

Add **1 row** here and **1 redacted card** in the matching `cases/*.md` file:

```markdown
| `<ID>` | `<exact error keyword>` | `<1-step fix>` |
```
