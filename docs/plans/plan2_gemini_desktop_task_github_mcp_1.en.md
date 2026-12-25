[Back to English Overview](../../README.en.md) | [中文版](./plan2_gemini_desktop_task_github_mcp_1.md) | [Beginner Guide](../../STEP_BY_STEP_GUIDE.en.md) | [🤖 AI Agent Guide](../../AGENT_GUIDE.md)

# Plan 2: Windows Gemini Desktop Task + GitHub Official Remote MCP

This plan is for users who want to converse in **Windows Gemini Desktop (Task mode)** to read an authorized local folder, polish plain-text documents, and push/manage a **GitHub repository** (Private or Public) using **Gemini App quota** (**0 Antigravity quota**).

> **Official Support Split (Dec 2026)**:
> - **Windows local folders (officially supported)**: Google explicitly supports Task mode + connected local folders on Windows 10/11 (personal 18+ accounts; excludes Workspace and EEA/UK/Switzerland/Nigeria).
> - **Desktop custom MCP connector (verified personally, not yet explicitly documented by Google)**: Verified on a personal Windows setup (46 GitHub MCP tools via OAuth App), while Google's official custom MCP Help page (`https://support.google.com/gemini/answer/17209137`) currently lists Web/Mobile only. *(Reproducibility evidence pending: exact Gemini Desktop & Windows version numbers, redacted settings screenshots, OAuth tool-list capture, and sample R/W log.)* Fall back to **Plan 1** or **Plan 3** if unavailable.

> **Best Fit**: Plain text/Markdown/code files **≤ 100 KB**, small batches, link fixing, branching, PRs, and Issues. For PDFs, Office files, images, `.zip` archives, or 300+ file batches, use **Plan 1 (`sync.bat`)** or **Plan 3 (Google Drive + GitHub Actions)**.

---

## 1. Key Facts & Verified Setup Path (OAuth App Required)

- **Built-in GitHub integration is read-only**; web and mobile Gemini cannot mount local Windows folders.
- **Official remote MCP URL**: `https://api.githubcopilot.com/mcp/` (free for all GitHub accounts; no Copilot subscription required).
- **Critical verified finding**: The Windows Gemini Desktop **Connect to MCP server** dialog **does not accept a direct PAT or custom HTTP Header**—it requires a **GitHub OAuth App** (`Client ID` + `Client Secret`). See [`SETUP_LESSONS_AND_FAQ.en.md`](../../SETUP_LESSONS_AND_FAQ.en.md) for details.

### Setup in 4 Steps (Manual)
1. Install/update Windows Gemini Desktop from [https://gemini.google/desktop](https://gemini.google/desktop).
2. Open **Settings (bottom-left) → Connected Apps → `+ Custom`**, enter `https://api.githubcopilot.com/mcp/`, and click **Copy redirect URI**.
3. Open [https://github.com/settings/applications/new](https://github.com/settings/applications/new), register an OAuth App using the copied Redirect URI as **Authorization callback URL**, then copy **Client ID** and generate **Client Secret** (never paste secrets into chat!).
4. Paste both into Gemini Desktop, authorize in the browser, verify **`GitHub MCP Server`** shows **46 tools** (`create_or_update_file`, `push_files`, etc.), click **Connect / Link**, then **open a new Task chat** and attach your local folder.

---

## 2. Boundaries & Cost

| Dimension | Details |
| :--- | :--- |
| **Cost / Quota** | Gemini Desktop & GitHub MCP are free; daily usage consumes **Gemini App quota** (**0 Antigravity quota**) |
| **File Scope** | Plain text / Markdown / code ≤ 100 KB (skip binaries & oversized files) |
| **Safety** | Never place secrets in the connected folder; OAuth `Client Secret` stays only in desktop settings |
| **Local Backups** | Gemini temporary backups expire after 24h or a new task—do not treat them as your main backup |

---

## 3. Task Prompts

### 3.1 Pre-flight Directory Check (Optional, Local Agent)
```markdown
# Task: Prepare a Safe Local Folder for Gemini Desktop Task + GitHub MCP
- Target local folder: [e.g. D:\StudyNotes]
- Target GitHub repo (record only, do not push): [owner/repo]

1. Scan for sensitive filenames (`.env*`, `auth.json`, `*token*`, `*secret*`, `*credential*`, `*.pem`, `*.key`, `id_rsa*`) and real secret patterns.
2. Classify files into: (a) plain text ≤ 100 KB, (b) large text > 100 KB, (c) binary files (recommend Plan 1/3).
3. Suggest batching if > 15 text files, and output a manual OAuth App checklist (never ask for secrets).
```

### 3.2 Daily Upload & Repo Management (Windows Gemini Desktop Task Mode)
```markdown
# Task: Organize and Upload Selected Local Text Files via GitHub MCP
- Target repo: [owner/repo]
- Branch: [main]
- Local scope: [e.g. all .md files]
- Repo path prefix: [optional, e.g. notes/]
- Formatting mode: [Upload as-is / Format remotely only without modifying local originals]
- Existing-file policy: [Ask first / Add only / Allow updates]

## Pre-flight Gate
1. Probe MCP write tools (`push_files` / `create_or_update_file`). If missing, stop and remind me to verify `GitHub MCP Server` is linked and open a new Task chat.
2. Check target branch and existing filenames (respect exact casing for Windows safety).
3. Process only plain text ≤ 100 KB (max 15 files per batch); skip binaries, > 100 KB files, and any suspected secrets.

## Approval Gate & Execution
1. Show `Add / Update / Skip` list + commit message (`docs: sync <summary>`) and wait for explicit approval.
2. Prefer `push_files` for atomic commit; if using `create_or_update_file`, fetch latest `sha` first. Stop on 401/403/409/rate limit without blind retries.

## Red Lines & Report
- Never call `delete_file`; never modify files outside the path prefix; never overwrite local originals without permission.
- Report: (1) committed files + links, (2) skipped list + reasons, (3) errors/fixes, (4) local file safety note (+ remind "not a full backup—use Plan 1/3 for complete backups" when anything was skipped).
```

---

## 4. Troubleshooting

- **No PAT/Header field in dialog**: Expected on Windows Gemini Desktop—use the GitHub OAuth App flow above.
- **Tools missing after linking**: Start a **new Task chat** after clicking Connect / Link.
- **`401` / `403` / `409`**: Check OAuth Client ID/Secret & exact Redirect URI match (`401`), repo write access (`403`), or refresh latest `sha` before updating (`409`/`422`).
- **Keep repos Private**: OAuth authorization supports Private repos cleanly.
