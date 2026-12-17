# Gemini-Win-GitHub-Sync

[中文](./README.md) | [English](./README.en.md) | [Beginner Step-by-Step Guide](./STEP_BY_STEP_GUIDE.en.md) | [🤖 AI Agent Guide (AGENT_GUIDE.md)](./AGENT_GUIDE.md)

A free, open-source toolkit and interactive AI Agent playbook for **Windows 10/11** users to safely sync local folders to **GitHub repositories** (private or public), offering two coexisting approaches: a **zero-quota local Git script** and **direct upload from the Gemini desktop chat window** — complete with **beginner-friendly, bilingual step-by-step instructions written for both humans and AI Agents**.

---

## Why This Repository Exists

Many subscribers run into a practical quota imbalance: **Gemini App (desktop/web) quotas are generous and often go unused**, while **developer agent quotas like Antigravity run out much faster**.

This repository focuses on **smart quota offloading**—moving routine local-folder-to-GitHub syncing off your heavy dev-agent quota:
- Either use **Gemini Desktop Task mode + GitHub's official remote MCP** to organize and push text files directly using your abundant Gemini App quota (**0 Antigravity quota used**);
- Or let an AI agent run a one-time setup to build a **local one-click Git sync script**, making all future daily uploads **0 AI quota** via native Git.

Even if you are new to Git or terminals, just send this repository URL to your AI Agent: it will **ask how you want to use it first, then coach you one manual step at a time** (clearly telling you which app or webpage to open and which button to click, without asking for secrets).

---

## Two Coexisting Plans: Purpose, How They Work & Daily Usage

Both plans are **free, support private repositories, and can coexist on the same Windows PC**.

| Dimension | Plan 1: Local Git + One-Click Script | Plan 2: Gemini Desktop Task + GitHub MCP |
| :--- | :--- | :--- |
| **Document** | [plan1_local_git_agent_sync_2.md](./plan1_local_git_agent_sync_2.md) | [plan2_gemini_desktop_task_github_mcp_1.md](./plan2_gemini_desktop_task_github_mcp_1.md) |
| **Best For** | Long-term backup & version control for all file types (code, Markdown, PDFs, images, archives, 300+ files) | **Uploading, reading repos, branching, PRs, and Issues directly from Gemini Desktop chat** |
| **File Scope** | All file types (single file ≤ 100 MB) | Plain-text / Markdown / code files ≤ 100 KB (recommended ≤ 15 files per batch) |
| **How It Works** | One-time AI setup for pre-flight checks, `.gitignore` safety rules, and script generation; native Git thereafter | Windows Gemini Desktop Task Connected Local Folders + GitHub official remote MCP (`https://api.githubcopilot.com/mcp/`) + OAuth App authorization |
| **Cost** | **Free** (Git / GitHub private repos are free) | **Free** (Gemini Tasks available on eligible personal accounts; GitHub official MCP is free without Copilot) |
| **Daily AI Quota** | **0 AI quota** (runs purely via local Git) | Uses **Gemini App quota**, **0 Antigravity quota** |
| **How to Use Daily** | **Double-click `sync.bat`** in your folder and press Enter | Ask Gemini Desktop Task in natural language in a new chat |

---

## Repository File Map (Human Navigation & Token-Saving Agent Index)

To help AI Agents locate the exact file immediately without wasting tokens scanning the entire repository:

| File Path | Purpose | Who Should Read / When |
| :--- | :--- | :--- |
| [./README.md](./README.md) | Chinese overview: rationale, plan comparison, quick start, and file map | Chinese human readers; primary Agent entry |
| [./README.en.md](./README.en.md) | English overview (1-to-1 mirror of the Chinese README) | English human readers; Agent entry |
| [./STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md) | **Chinese Beginner Step-by-Step Guide**: exact app/button clicks & human vs. Agent division of work | **Chinese beginners**; Agent coaching |
| [./STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md) | **English Beginner Step-by-Step Guide** (1-to-1 mirror of the Chinese guide) | **English beginners**; Agent coaching |
| [./AGENT_GUIDE.md](./AGENT_GUIDE.md) | **AI Agent Guide**: token-saving read routing, manual coaching protocol, compliance statement, and safety guardrails | **Required for AI Agents** (optional for humans) |
| [./SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md) | **Hands-On Lessons & FAQ**: PowerShell BOM & bracket paths, sparse-checkout, Gemini Desktop OAuth setup for GitHub MCP, and dual-plan conflict prevention | Read when setting up MCP or troubleshooting |
| [./plan1_local_git_agent_sync_2.md](./plan1_local_git_agent_sync_2.md) | **Plan 1 Full Guide & Task Spec**: local Git init, credential checks, and zero-quota `sync.bat` | Read **only** when the user picks Plan 1 |
| [./plan2_gemini_desktop_task_github_mcp_1.md](./plan2_gemini_desktop_task_github_mcp_1.md) | **Plan 2 Full Guide & Task Spec**: Windows Gemini Task + GitHub official MCP setup & upload | Read **only** when the user picks Plan 2 |

---

## 3-Step Quick Start (No Command-Line Memorization Needed)

1. **Pick a plan**: Choose **Plan 1** for all file types and 0 daily AI quota, or **Plan 2** to organize and push plain-text notes directly from Gemini Desktop Task mode (or set up both).
2. **Send directly to your AI Agent**: Share this repository URL or [`STEP_BY_STEP_GUIDE.en.md`](./STEP_BY_STEP_GUIDE.en.md) with your AI Agent.
3. **Follow one manual step at a time & confirm**: The agent tells you clearly which actions must be clicked manually in GitHub Web or Windows Gemini Desktop, waits for your confirmation after each step, and always shows a file checklist before pushing.

---

## 3 Essential Ground Rules Before You Start

- **Gemini's built-in GitHub integration is currently read-only**: Web and mobile cannot mount local folders or push files directly—use Windows Desktop with Plan 1 (local Git) or Plan 2 (custom GitHub MCP).
- **Public does not mean writable**: Keep personal study notes and materials in a **Private** repository; making a repo Public never grants write access.
- **Never place secrets in a synced folder or chat**: Keep `.env`, `auth.json`, `*.pem`, `*.key`, API keys, OAuth secrets, and GitHub tokens out of connected directories and chat prompts. If leaked, immediately **Revoke** on GitHub.

---

## Instructions for AI Agents (Interactive Launch Rule)

> When a user sends you this repository link or `README.en.md`, follow these rules and consult [AGENT_GUIDE.md](./AGENT_GUIDE.md) and [STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md):
> 1. **Ask how the user wants to use it first**: Briefly compare **Plan 1** (double-click `sync.bat`, 0 daily AI quota, all file types) vs. **Plan 2** (Windows Gemini Desktop chat, uses Gemini App quota) in plain language, and **ask which plan they want** (or both).
> 2. **Respect human-only steps & coach one step at a time**: Signing in to GitHub, creating a repo, running `gh auth login`, creating an OAuth App, and clicking Connect in Gemini Desktop require **manual human clicks**. Tell the user **which app/webpage to open → which button to click → what to enter → wait for them to reply "done"**, never pretending to automate these or asking for secrets.
> 3. **Load on demand to save tokens**: Do **not** read both full plan documents up front. Once the user chooses a plan, read only the matching file.
> 4. **Always confirm before writing**: Before any `git push` or MCP write call, show the `Add / Update / Skip` checklist and commit message and wait for explicit approval.

---

## Resolving Sync Conflicts (Coexisting Plans & Windows Case Collisions)

When using both local `sync.bat` and GitHub Web or Plan 2 (MCP), you may occasionally see:
`error: The following untracked working tree files would be overwritten by merge`

This is **not** repository or script corruption—it is Git's built-in protection against overwriting untracked local files (commonly triggered on case-insensitive Windows when remote has `AGENT_GUIDE.md` and local has an untracked `agent_guide.md`). Resolve it safely in 3 steps (see [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md) for full hands-on lessons):

1. **Back up first**: Copy the conflicting local file(s) outside the repository.
2. **Sync with remote**: Remove or move the untracked colliding file(s), then run `git pull --rebase --autostash origin main`.
3. **Apply & push**: If you want to keep your local edits, copy your backed-up content into the tracked file(s) (matching remote casing) and double-click `sync.bat` to push. **Never use `git push --force`.**
