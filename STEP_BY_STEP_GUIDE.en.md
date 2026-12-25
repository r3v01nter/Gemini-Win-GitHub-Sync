# Beginner Step-by-Step Guide: Windows + GitHub Three-Plan Edition (Human + AI Agent)

[Back to English Overview](./README.en.md) | [中文版](./STEP_BY_STEP_GUIDE.md) | [🤖 AI Agent Guide](./AGENT_GUIDE.md) | [Hands-On Lessons & FAQ](./SETUP_LESSONS_AND_FAQ.en.md)

This guide is written for **both non-technical Windows users** and **AI Agents coaching users step by step**.

> **Why this guide matters**  
> Signing in to GitHub, creating a repository, registering an OAuth App, and clicking buttons in desktop app settings **cannot (and should not) be done by an AI Agent**. This guide spells out **which software to open**, **which button to click**, **what you do manually**, and **what you hand off to the Agent**.

---

## Step 0: Pick How You Want to Use It

| Your Daily Use Case | Recommended Plan | Daily Workflow | Trade-offs / Limits | AI Quota Cost |
| :--- | :--- | :--- | :--- | :--- |
| Many files (300+ chapters), or **PDF / Word / images / zip** | **Plan 1: Local Git Script** | Open folder → **double-click `sync.bat`** → press Enter | PC must be on; won't edit docs or open PRs | **0 AI quota** |
| Mostly **≤ 100 KB plain text / Markdown**; chat-based editing, PRs, Issues | **Plan 2: Gemini Desktop + GitHub MCP** | Open a **new Task chat** in Windows Gemini Desktop | Local connector can drop; small text only | **Gemini App quota** (0 Antigravity) |
| **Push from your phone even when PC is off**, or save Gemini outputs/zips to **Google Drive** | **Plan 3: Google Drive + GitHub Actions** | Drop files into `GitHub_Outbox/<repo>` → tap **Run workflow** on mobile | One-way (no auto-delete); one-time Service Account setup | **0 Antigravity quota** |
| Mixed needs | **Coexist (Recommended)** | Plan 3 for mobile/bulk, Plan 1 locally, Plan 2 for repo ops | — | Best of all worlds |

---

## Plan 1: Local Git + One-Click Script (5 Easy Steps)

### Step 1: Create a Private Repo in Your **Browser (GitHub Web)**
- **Who does it**: **You (manual)**
1. Open and sign in to [`https://github.com`](https://github.com).
2. Click **`+`** in the top-right corner → **`New repository`**.
3. Enter a repo name (letters, numbers, hyphens, e.g. `my-notes`).
4. Select **`Private`** (keep personal files private).
5. Optionally check **`Add a README file`**, then click **`Create repository`**.
6. Copy the repository URL (`https://github.com/<username>/<repo>.git`).

### Step 2: Install Git & GitHub CLI on **Windows**
- **Who does it**: **You (manual)** — skip if already installed
1. Install **Git for Windows** from `https://git-scm.com/`.
2. Install **GitHub CLI (`gh`)** from `https://cli.github.com/`.

### Step 3: Sign In & Bind Credentials in **Windows PowerShell**
- **Who does it**: **You (manual — never share login codes or tokens in chat)**
1. Open the Start Menu, search for **PowerShell**, and launch it.
2. Run:
   ```powershell
   gh auth login
   ```
   Choose `GitHub.com` → `HTTPS` → `Login with a web browser`, copy the 8-character code shown, and authorize in the browser.
3. Once signed in, run this **crucial second command** to connect `gh` auth to `git`:
   ```powershell
   gh auth setup-git
   ```

### Step 4: Let Your **Local AI Agent (e.g. Antigravity)** Set Up the Scripts
- **Who does it**: **AI Agent builds it**, you review & confirm
1. Send [`docs/plans/plan1_local_git_agent_sync_2.en.md`](./docs/plans/plan1_local_git_agent_sync_2.en.md) to your local terminal agent with:
   - Your local folder path (e.g. `D:\MyNotes`; if it contains `[ ]` brackets, remind it to use `-LiteralPath`)
   - Your GitHub repo HTTPS URL
   - *(Optional)* If you only want to sync **one subfolder** inside the repo (e.g. `inbox/gemini/pending`), tell it to use `git sparse-checkout init --cone` + `git sparse-checkout set "<subfolder>"`
2. The agent creates:
   - `.gitignore` (blocks `.env`, keys, temp files)
   - `sync.ps1` (saved as **UTF-8 with BOM** so PowerShell 5.1 renders Chinese cleanly)
   - `sync.bat` (starts with `chcp 65001 >nul`)
3. Review the agent's file checklist, reply to confirm, and complete the first push.

### Step 5: Daily Usage
- **Who does it**: **Just double-click (0 AI quota)**
1. Open your synced local folder.
2. Double-click **`sync.bat`**.
3. Type a short commit note (or just press Enter for a timestamp).
4. Wait for the green completion message, then press any key to close. (If any tracked files were deleted locally, the script prints the list first and asks you to type **`Y`** before syncing deletions to GitHub.)

---

## Plan 2: Windows Gemini Desktop Task + GitHub Official Remote MCP (6 Easy Steps)

> **Important (Experimental · version & region dependent)**: Web and mobile Gemini **cannot** mount local folders, and the built-in GitHub integration is **read-only**. This flow worked on a personal Windows 10/11 setup, though Google's official custom MCP Help page currently lists Web/Mobile—fall back to **Plan 1** or **Plan 3** if unavailable on your client.

### Step 1: Open Custom Apps Settings in **Windows Gemini Desktop**
- **Who does it**: **You (manual)**
1. Download/update the latest app from `https://gemini.google/desktop` (Windows 10/11).
2. Sign in with your personal Google account.
3. Click **Settings (bottom-left)** → **Connected Apps** → **`+ Custom`** (top-right).

### Step 2: Enter the Official GitHub MCP URL & Copy the Redirect URI
- **Who does it**: **You (manual)**
1. In the **Connect to MCP server** dialog, enter:
   ```text
   https://api.githubcopilot.com/mcp/
   ```
   *(Free for all GitHub accounts; no Copilot subscription required.)*
2. Click Next. You will see a prompt saying the server does not support automatic registration and asking for an **OAuth Client ID and Client Secret**.
   - **Do not look for a PAT/Header box** — the Windows desktop dialog requires an OAuth App flow.
3. **Keep this dialog open** and click **Copy redirect URI**.

### Step 3: Create an OAuth App in Your **Browser (GitHub Web)**
- **Who does it**: **You (manual)**
1. Open [`https://github.com/settings/applications/new`](https://github.com/settings/applications/new).
2. Fill in the form:
   - **Application name**: e.g. `Gemini-Desktop-MCP`
   - **Homepage URL**: e.g. `https://github.com/<username>`
   - **Authorization callback URL**: **paste** the exact Redirect URI copied from Gemini Desktop
3. Click **Register application**.

### Step 4: Generate Credentials & Authorize in **Gemini Desktop**
- **Who does it**: **You (manual — NEVER paste secrets into chat!)**
1. On your new GitHub OAuth App page:
   - Copy **`Client ID`**
   - Click **`Generate a new client secret`** and copy **`Client Secret`** (shown only once)
2. Switch back to the **Gemini Desktop** dialog:
   - Paste `Client ID` into **Client ID**
   - Paste `Client Secret` into **Client secret**
3. Click **Next** and approve access in the browser pop-up.
4. Once Gemini shows **`GitHub MCP Server`** with its **46 tools** (including `create_or_update_file`, `push_files`, etc.), click **Connect / Link**.

### Step 5: Open a **New Task Chat** & Connect Your Local Folder
- **Who does it**: **You (manual)**
1. **Crucial**: Start a **new chat** in **Task mode** (older chats do not automatically refresh newly linked MCP tools).
2. Click the **Connect local folder** control below the input box and select your target folder.
3. *(Safety rule)* Keep `.env`, `auth.json`, `*.pem`, `*.key`, and secrets out of that folder.

### Step 6: Daily Usage
- **Who does it**: **You give a plain-language request & confirm the list; Gemini does the rest**
1. In your new Task window, say something like:
   > "Check my local notes, show me the file checklist first, and after I confirm, push them to `owner/repo` on `main`."
2. Review the `Add / Update / Skip` list and commit message.
3. Reply to confirm — Gemini pushes directly to GitHub (and can also read repos, create branches, open PRs, and manage Issues).

---

## Plan 3: Google Drive Staging + GitHub Actions Mobile Push (5 Easy Steps)

> Full guide, local `robocopy` bridge, and FAQ: [`docs/plans/plan3_gdrive_dual_sync_guide.en.md`](./docs/plans/plan3_gdrive_dual_sync_guide.en.md).  
> **Command-relay workflow**: You handle a few browser clicks and send the folder ID; **anything automatable via `gh` CLI runs as a single copy-paste PowerShell command** (secrets never enter chat).

### Step 1: Create the Staging Folder & Copy Its ID
1. Create `GitHub_Outbox/<repo-name>` in Google Drive.
2. **Double-click into `<repo-name>`** and copy the 33-character ID after `/folders/` (**not** the parent `GitHub_Outbox` ID).

### Step 2: Create a Read-Only Service Account & Download Its JSON Key
1. Open `https://console.cloud.google.com/` → pick or create a project → enable **`Google Drive API`**.
2. **IAM & Admin → Service Accounts → + Create Service Account** → copy its email (`xxx@...iam.gserviceaccount.com`).
3. Open it → **Keys → Add Key → Create new key → JSON** and download locally.

### Step 3: Share the Folder With the **Service Account Email**
1. Right-click `GitHub_Outbox/<repo-name>` (or the parent `GitHub_Outbox` once to cover future repos) → **Share**.
2. Paste the **`@...iam.gserviceaccount.com`** email (⚠️ **not** your own `@gmail.com`!) → role **Viewer** → uncheck "Notify people" → Share.

### Step 4: Add the Workflow & Pipe Secrets via 1-Line Commands
1. Add `.github/workflows/sync-from-gdrive.yml` to the target repo (optionally set repo variable `TARGET_SUBDIR`).
2. Run in PowerShell (bypasses browser translation quirks; secrets never touch chat):
   ```powershell
   gh secret set GDRIVE_FOLDER_ID --repo <user>/<repo> --body "<subfolder-id>"
   Get-Content -Raw -LiteralPath "<path-to-key.json>" | gh secret set GDRIVE_SA_JSON --repo <user>/<repo>
   ```
3. Move or delete the downloaded `.json` key file afterwards.

### Step 5: Daily Timing Rule (⚠️ Finish the AI Chat FIRST, Then Run!)
- **Do not reverse the order**: Do **not** trigger the workflow mid-conversation before all files finish uploading, and do **not** sit watching the GitHub app while it runs! Follow this exact 3-step loop:
  1. **Let Gemini finish completely**: Wait until Gemini explicitly confirms **"all files are now saved in `GitHub_Outbox/<repo-name>/`."**
  2. **Trigger once manually**: Open the **GitHub Mobile App** (or visit `https://github.com/<user>/<repo>/actions`) → open **`Sync from Google Drive`** → tap **`Run workflow`** → confirm.
  3. **Close the app right away**: **Do not tap Cancel inside the run.** You can immediately switch away or close the app—GitHub's cloud runner finishes in ~20–30 seconds and turns green `✓` even when your PC is powered off.
- *(Optional hands-off mode: uncomment the `schedule` block in `.github/workflows/sync-from-gdrive.yml`—**the example defaults to hourly `0 * * * *`**, or change it to every 3 hours `0 */3 * * *`.)*
- *(Common trap: after editing a workflow, **do NOT click "Re-run" inside an old red run**—it always uses the old YAML snapshot. Always click the top **Run workflow** button for a fresh run! "Enable debug logging" also never bypasses secret guardrails. See [`SETUP_LESSONS_AND_FAQ.en.md`](./SETUP_LESSONS_AND_FAQ.en.md) section 4, items 12–14.)*
- *(Screenshot safety: non-secret UI pages and folder lists are fine to screenshot for AI help; **never screenshot `Client Secret`, PATs, JSON key files, passwords, or personal IDs/invoices**.)*

---

## 3 Golden Rules for Coexisting Plans

1. **Pull before push**: Every MCP upload creates a new commit on GitHub. When you next double-click `sync.bat`, it automatically runs `git pull --rebase --autostash origin main` first — that is normal.
2. **Match filename casing**: GitHub is case-sensitive while Windows is not. Never keep an untracked `agent_guide.md` alongside remote `AGENT_GUIDE.md`. If you hit `untracked working tree files would be overwritten by merge`, follow the 3-step recovery in [`SETUP_LESSONS_AND_FAQ.en.md`](./SETUP_LESSONS_AND_FAQ.en.md) section 5 — **never run `git push --force`**.
3. **Zero secrets in chat or repo**: Never paste `Client Secret`, PATs, or passwords into chat or synced files. If leaked, immediately **Revoke / Delete** it on GitHub and regenerate.

---

## Daily Anti-Confusion Habit: Device Tag + Split Windows (Recommended)

1. **Tag your device at the start of a chat**:
   - Start with **`[PC]`** or **`[Mobile]`** so the AI immediately uses the right pipeline (never giving `D:` / `G:` paths when you're on your phone).
2. **Split your "Creation Chat" from your "Sync Chat" (keeps context clean)**:
   - Paste these short rules once (replace `<user>/<repo>` with your repo):

   **① Creation Chat (writes files only, never pushes)**:
   ```markdown
   This chat only generates content and saves files—do not run Git/GitHub pushes or debug workflows.
   - Save all outputs to Google Drive `GitHub_Outbox/<repo>/` (or the local synced folder on PC).
   - Only after ALL files are saved, end with:
     "[READY TO SYNC] Saved [X] file(s) to [path]. Hand off to the Sync Chat, or open https://github.com/<user>/<repo>/actions and tap Run workflow (close the app after confirming; do not tap Cancel)."
   ```

   **② Sync Chat (handles pushing & logs only, never edits content)**:
   ```markdown
   You are my dedicated sync assistant for `<user>/<repo>`. Never modify creative/project content.
   - Mobile / PC off: verify files are in `GitHub_Outbox/<repo>/`, then remind me to tap Actions → `Sync from Google Drive` → `Run workflow`.
   - On PC: remind me to double-click `sync.bat` (0 AI quota); only use MCP for small plain text after showing a checklist.
   - Log date, commit SHA / run status, file list, and skipped items after each run.
   ```

---

## Coaching Rules for AI Agents

> 1. **Never pretend you can automate manual UI/auth steps** (signing in, running `gh auth login`, creating an OAuth App, enabling Drive API, sharing folders, clicking Connect in Gemini Desktop).
> 2. **Command-relay coaching**: Prefer a 1-line `gh` PowerShell command whenever possible. For web steps, state **which page to open → which button to click → welcome screenshots for review → wait for "done"**, one step at a time.
> 3. **Never ask for secrets**: Never request a `Client Secret`, PAT, JSON private key, or password in chat.
> 4. **Always confirm before writing**: Before any `git push` or MCP write (`push_files` / `create_or_update_file`), show the `Add / Update / Skip` checklist and commit message and wait for explicit approval.
