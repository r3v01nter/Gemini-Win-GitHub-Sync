[Back to English Overview](../../README.en.md) | [中文版](./plan3_gdrive_dual_sync_guide.md) | [Beginner Guide](../../STEP_BY_STEP_GUIDE.en.md) | [🤖 AI Agent Guide](../../AGENT_GUIDE.md)

# Plan 3 Guide: Google Drive Staging + GitHub Actions / Local Bridge Dual-Sync

## Architecture Overview

Instead of writing directly through Gemini Desktop's flaky local folder connector or hitting GitHub MCP's 100-file/small-file limits, Gemini saves finished deliverables into a dedicated Google Drive staging folder:

```text
Gemini outputs ──▶ Google Drive: GitHub_Outbox/<repo-name>/
                       │
                       ├── Channel A (PC can be off): GitHub Mobile App / Browser → Run workflow
                       │       └── GitHub Actions + rclone ──▶ git push ──▶ GitHub repo
                       │
                       └── Channel B (PC is on): Local sync.bat / sync.ps1
                               └── robocopy one-way copy ──▶ separate local Git repo ──▶ git push
```

> **Golden Rule**: **Never place `.git` inside `G:` Drive** (Drive File Stream locks or corrupts `.git/index`). Channel B always uses `robocopy` one-way into a separate local folder.
> **Non-destructive by default**: Neither channel enables `--delete`, `/MIR`, or `/PURGE`, so existing repo files and your Google Drive backup are never accidentally wiped.

---

## Step 1: Create the Staging Folder & Copy `GDRIVE_FOLDER_ID`

1. Open [Google Drive](https://drive.google.com/).
2. Create `GitHub_Outbox` at the root of **My Drive**.
3. Inside `GitHub_Outbox`, create a subfolder named after your GitHub repo (`GitHub_Outbox/<repo-name>`).
4. **Double-click into `<repo-name>`** and copy the 33-character ID after `/folders/` (ignore query parameters after `?`).

---

## Step 2: Create a Read-Only Service Account & Download the JSON Key

A **Service Account** never hits the 7-day "Testing OAuth" expiration and can only see the single folder you explicitly share with it.

1. Open [Google Cloud Console](https://console.cloud.google.com/) and select or create a project (e.g. `gdrive-github-sync`).
2. Go to **APIs & Services → Library**, search for **Google Drive API**, and click **Enable**.
3. Go to **IAM & Admin → Service Accounts → + Create Service Account**, name it `github-actions-reader`, and click **Done** (no project-level role needed).
4. Copy the generated email (`xxx@project-id.iam.gserviceaccount.com`).
5. Open the Service Account → **Keys → Add Key → Create new key → JSON** and download it locally. **Never commit this `.json` file or paste it into chat.**

---

## Step 3: Share Only the Staging Folder With the Service Account

1. Right-click `GitHub_Outbox/<repo-name>` (or the parent `GitHub_Outbox` once to cover all future repos) → **Share**.
2. Paste the **Service Account email** (`@...iam.gserviceaccount.com`, **not** your personal `@gmail.com`).
3. Set permission to **Viewer** (read-only), uncheck **Notify people**, and click **Share**.

---

## Step 4: Add the Workflow & Configure GitHub Secrets

1. Commit `.github/workflows/sync-from-gdrive.yml` to the target GitHub repository.
2. Go to **Settings → Secrets and variables → Actions** and add:
   - `GDRIVE_FOLDER_ID`: the subfolder ID from Step 1.
   - `GDRIVE_SA_JSON`: the full `.json` file text (including `{` and `}`).
   - **Recommended 1-line CLI shortcut** (avoids browser auto-translation errors; secrets never enter chat):
     ```powershell
     gh secret set GDRIVE_FOLDER_ID --repo <user>/<repo> --body "<subfolder-id>"
     Get-Content -Raw -LiteralPath "<path-to-key.json>" | gh secret set GDRIVE_SA_JSON --repo <user>/<repo>
     ```
3. *(Optional)* Under **Variables**, set `TARGET_SUBDIR` if files should land inside a specific repo subfolder (e.g. `inbox/gemini/pending`).
4. Move or delete the downloaded `.json` key file afterwards.

> **Cost**: Standard GitHub-hosted runners are free & unmetered for public repos. Private repos draw from GitHub's monthly compute budget (as of late 2026: \$12/mo Free / \$18/mo Pro; standard 2-core Linux is \$0.006/min ≈ 2,000 / 3,000 mins, while Windows/macOS burn faster).

---

## Step 5: Daily Timing Rule & Mobile Trigger (Channel A)

> **⚠️ Timing Rule (Finish Chat First, Then Run!)**
> 1. **Do not run mid-chat**: Wait until AI finishes saving **all** files into `GitHub_Outbox/<repo-name>/`.
> 2. **Close the app right after confirming**: Once you tap **Run workflow** and confirm, **do not tap Cancel** inside the run—you can close the app immediately; GitHub finishes in ~20–30 seconds even when your PC is off.
> 3. **Optional pinned reminder for Gemini**:
>    > "Whenever you finish saving all files into `GitHub_Outbox/<repo-name>/`, end by reminding me to open GitHub Mobile App → Actions → `Sync from Google Drive` → `Run workflow`, and tell me I can close the app right after confirming."
> 4. **Mobile native Markdown tip (Dec 2026)**: Android/iOS Google Drive & Docs support **native preview and editing of `.md` / `.markdown` files while keeping the original file format** (personal Google accounts supported). You can tweak a Markdown file right inside `GitHub_Outbox/<repo-name>/` on your phone, keep `export_google_docs` off, and tap **Run workflow** to push it cleanly.

---

## Step 6: Local Bridge When PC Is On (Channel B)

1. Paste [scripts/sync_gdrive_bridge_example.ps1](../../scripts/sync_gdrive_bridge_example.ps1) into your local `sync.ps1` before `git add / commit / push` (keep **UTF-8 with BOM** encoding).
2. Auto-detects both Chinese (`G:\我的云端硬盘\GitHub_Outbox`) and English (`G:\My Drive\GitHub_Outbox`) Drive paths and uses `-LiteralPath` for bracketed paths.
3. If `G:` is offline, it logs a yellow warning and **continues pushing existing local Git edits**.
4. **Key difference for `.zip` files**: **Channel A (GitHub Actions)** safely extracts `.zip` archives by default and skips the raw `.zip`, whereas **Channel B (local `robocopy`)** copies `.zip` files as-is into your local repo. Unpack locally or use Channel A when syncing zipped bundles.
5. Move Google Drive Desktop's cache directory to a larger drive (e.g. `X:\GoogleDriveLocalCache`) to protect `C:` and display your true cloud capacity.

---

## Workflow Parameters, Variables & Secrets

| Kind | Name | Default / Required | Description |
| :--- | :--- | :--- | :--- |
| **Input** | `target_subdir` | `""` (empty) | Override destination subfolder; falls back to `TARGET_SUBDIR`, then `inbox/gdrive`; **pass `.` or `ROOT` explicitly for repo root** |
| **Input** | `unzip_archives` | `true` | Safely unzip `.zip` archives and skip raw `.zip` (supports Chinese filenames & blocks traversal/zip bombs) |
| **Input** | `export_google_docs` | `false` | Export native Google Docs/Sheets/Slides (`docx/xlsx/pptx/pdf`) |
| **Input** | `commit_message` | `""` (empty) | Custom commit message (defaults to UTC timestamp) |
| **Input** | `push_mode` | `direct` | Delivery mode: `direct` (default, push to current ref) or `pr` (create branch & open PR, works with branch protection) |
| **Input** | `skip_nested_zips` | `false` | Nested `.zip` handling: `false` (default block) or `true` (skip nested zip with warning) |
| **Input** | `debug_listing` | `false` | Troubleshooting only: print full filenames in Drive outbox and public preview summary (default logs count & total size only) |
| **Input** | `mirror_delete` | `false` | **Danger**: default never deletes; two-phase snapshot confirmation on non-root, non-empty targets without `max_age` |
| **Input** | `confirm_mirror_delete` | `""` (empty) | Two-phase snapshot gate: empty/`PREVIEW` runs dry-run (**public repos redact filenames unless `debug_listing=true`**; private repos show up to 500 sorted items); re-run with `DELETE:<count>:<sha256_16>` to execute |
| **Input** | `max_age` | `""` (empty) | Optional `rclone --max-age` filter (e.g. `24h`, `7d`, `30m`) to speed up large accumulating outboxes; cannot be combined with `mirror_delete` |
| **Caller Input** | `exempt_github_token_sha256` | `""` (empty) | **Caller-only YAML input** (hidden from manual dispatch UI): comma-separated 64-hex SHA256 allowlist solely for verified synthetic `GITHUB_TOKEN` test fixtures |
| **Variable** | `TARGET_SUBDIR` | Optional | Default repo subfolder (e.g. `inbox/gemini/pending`); falls back to `inbox/gdrive` |
| **Secret** | `GDRIVE_SA_JSON` | Required | Read-only Google Cloud Service Account JSON key |
| **Secret** | `GDRIVE_FOLDER_ID` | Required | Target Google Drive subfolder ID (33 chars) |

> **Non-destructive default & Outbox archiving**: `mirror_delete` defaults to `false`; logs and public Actions Summaries never print full filenames or credentials. Pre- and post-download checks enforce `5,000` files / `1 GiB` (warning at `3,000` / `600 MiB`); paste [`scripts/gdrive_outbox_archive_helper.gs`](../../scripts/gdrive_outbox_archive_helper.gs) into Google Apps Script if you want scheduled Outbox archiving while keeping the SA read-only.

---

## Troubleshooting

- **`Error 403: Google Drive API has not been used...`**: Open the `activationUrl` in the error log, click **Enable**, wait 10–30 seconds, and re-run.
- **Secret name rejected in browser UI**: Browser auto-translation or stray spaces/colons break the Name field. Turn off translation and type `GDRIVE_FOLDER_ID` / `GDRIVE_SA_JSON` manually, or use the `gh secret set` CLI commands in Step 4.
- **Green run with `Staged 0 file(s)`**: Check that the Service Account email (`@...iam.gserviceaccount.com`) is listed under **Share**, verify `GDRIVE_FOLDER_ID` is the subfolder ID (not parent), and confirm files appear in Google Drive Web. To inspect visible filenames temporarily, set `debug_listing` to `true` and re-run.
- **Reuse across multiple repos**: Share the parent `GitHub_Outbox` folder once with the same Service Account email (Viewer), then add the thin `.github/workflows/sync-from-gdrive.yml` caller pinned to the full commit SHA of `r3v01nter/Gemini-Win-GitHub-Sync/.github/workflows/sync-from-gdrive-reusable.yml@<FULL_SHA> # v1.0.0` (avoid copy-pasting 600+ lines of YAML).
- **Slow download phase (> 60s)**: Archive already-delivered old bundles/ZIPs out of `GitHub_Outbox/<repo>/` (or automate with [`scripts/gdrive_outbox_archive_helper.gs`](../../scripts/gdrive_outbox_archive_helper.gs)), or pass `max_age` (e.g. `24h` or `7d`) on `workflow_dispatch`.
- **Security / size / case guardrails**: Files matching high-precision credential names (`.env*` excluding `.example`/`.sample`/`.template`, `*.pem`, `*.key`, `auth.json`, `credentials.json`, `secrets.yaml`, `token.json`, `client_secret*.json`, `service-account*.json`, `.npmrc`, `id_ed25519*`, etc.), token-like content regexes (including single-`\x00` polyglot texts), > 95 MB size, `.git`/`.github` inside archives, or Windows case collisions fail loudly with a `::error::` list. Ordinary docs like `token_budget.md` or `Secret_Realm.md` are allowed.
- **Exporting Google Docs as Markdown**: The workflow already pins `rclone v1.76.1` (SHA256-verified), which supports `.md` export. To switch from the default `docx,xlsx,pptx,pdf`, edit `--drive-export-formats` to `md,csv,pptx,pdf`.
- **Verified results**:
  - Cloud channel (`GitHub Actions` + `rclone v1.76.1`): end-to-end verified pulling, passing guardrails, and pushing to GitHub in ~9–25 seconds (and verified `TARGET_SUBDIR` routing).
  - Local bridge (`scripts/sync_gdrive_bridge_example.ps1`): verified in a Windows PowerShell 5.1 sandbox (bracketed `[12]` path, Chinese filename, strict exclusions, `robocopy` exit code `3` reset to `0`, and missing-folder graceful skip).
