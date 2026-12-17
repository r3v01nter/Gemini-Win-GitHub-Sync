# AGENT_GUIDE.md — AI Agent Routing, Token Efficiency & Safety
# AI Agent 专用导读：省 Token 路由、安全与合规

**Purpose / 目的:** This is the entry point for AI agents working with this repository. Read only the selected plan document; do not ingest the entire repository by default.  
本文件是 AI Agent 处理本仓库任务时的入口。默认只读取用户所选方案，不要一次性把整个仓库读入上下文。

## 1. Read Routing / 省 Token 读取路由

### Required sequence / 强制顺序

1. Read this guide and the README file map only.
2. Determine the user's intent from the routing table below.
3. Read **only the selected plan document** in full.
4. Follow that document's **interactive startup rules**. If required inputs are missing, output its concise input card and wait. Do not guess paths, repository names, branches, or preferences.
5. Do not read the other plan, scripts, or historical variant unless a concrete unresolved question requires them.

| User intent | Read this document | Routing rule |
|---|---|---|
| All/common file types, larger batches, whole-folder sync, and **zero AI quota for routine daily sync** | [plan1_local_git_agent_sync_2.md](plan1_local_git_agent_sync_2.md) | **Plan 1 primary**. Read only this enhanced interactive version. |
| Small plain-text files organized and uploaded directly from Windows Gemini desktop Task; use Gemini App quota, not Antigravity quota | [plan2_gemini_desktop_task_github_mcp_1.md](plan2_gemini_desktop_task_github_mcp_1.md) | **Plan 2**. Read only this document. |

### Legacy document / 旧版文件

- [plan1_local_git_agent_sync_1.md](plan1_local_git_agent_sync_1.md) is an earlier Plan 1 variant. It is **not** the default route because the _2 document includes explicit interactive startup rules and a fill-in card.
- Read the legacy version only if the user asks for a comparison, historical detail, or a specific section missing from the primary version.
- Do not assume similarly named files are duplicates or silently replace one with another.

### Token-saving rules / 上下文节省规则

- Do not recursively enumerate or read every file after the README map identifies the relevant document.
- Do not reread content already available in the current context.
- Use headings or targeted sections for follow-up questions; fetch the full document only when execution requires its complete task instructions.
- Do not revalidate unrelated files or repeat checks that do not affect the selected workflow.
- If a mapped path is missing, report the exact missing path and stop that route; do not invent a replacement filename.

## 2. Compliance & Legitimacy / 合规与合法性

The intended workflows use standard tools and official service interfaces. They do not require bypassing authentication, cracking clients, unofficial packet interception, forged tokens, or violations of platform terms.

- **Plan 1:** Uses standard tools: Git for Windows, GitHub CLI (gh), and PowerShell scripts. Authentication is performed by the user through the official local GitHub CLI or SSH workflow; credentials remain in the machine's supported credential storage.
- **Plan 2:** Uses the Windows Gemini desktop app's documented Connected Local Folders feature in Task mode and GitHub's official remote MCP endpoint: https://api.githubcopilot.com/mcp/. GitHub documents the MCP server as available to users regardless of plan type; individual tools still inherit the access requirements of the corresponding GitHub feature. Do not promise that every MCP tool is available to every account, or that every Gemini account/region has identical desktop feature access.
- **No circumvention:** Neither plan includes authentication bypass, client cracking, unofficial packet sniffing/interception, token forgery, or instructions to evade platform terms.

**Important accuracy boundary / 重要准确性边界:** Describe these as workflows built from official tools and documented interfaces, not as a blanket legal certification or guarantee of uninterrupted availability. Account policies, organization restrictions, region, rollout status, and service terms may affect access.  
应表述为“基于官方工具与文档化接口的工作流”，不要夸大成对所有账号、地区和未来版本的绝对合规或可用性保证。账号策略、组织限制、地区和灰度开放状态均可能影响使用。

## 3. Mandatory Security Rules / 强制安全红线

These rules override convenience and task-completion pressure.

1. **Never request or expose credentials.** Do not ask the user to paste, upload, or disclose a GitHub PAT, password, recovery code, private key, or other secret. Never record or hard-code credentials in scripts, prompts, repository files, logs, or commits. Never request .env, auth.json, credential stores, or secret files.
2. **Keep private repositories private.** A repository may remain **Private**. Never ask the user to change a private repository to Public merely to make synchronization work.
3. **No destructive Git operations.** Never run git push --force, git reset --hard, or equivalent history/file-destroying commands. Do not call GitHub MCP delete_file or any deletion tool as part of these workflows.
4. **Confirmation before remote writes.** Before the first push, any batch write, or any overwrite of existing remote content, show the exact proposed file paths, action type (create/update), target repository and branch, and commit message. Wait for explicit user approval. Silence, ambiguity, or a general request to “set it up” is not approval.
5. **Least privilege.** Use only the repository and permissions required for the selected task. For Plan 2, the user configures authentication in the trusted Gemini connector UI; the agent must not collect the PAT in chat. Prefer minimum repository scope and minimum write permissions.
6. **Protect local originals.** Do not delete, move, or rewrite local source files unless the selected plan explicitly requires it and the user separately approves the exact operation.
7. **Stop on uncertainty.** If repository, branch, path, file identity, authentication status, or overwrite behavior is unclear, stop and ask one focused question. Never guess.

## 4. Execution Checklist / 执行检查

Before any operation:
- [ ] Confirm which plan the user selected.
- [ ] Read only the mapped plan document for that route.
- [ ] Collect missing parameters using the plan's interactive card; do not invent values.
- [ ] Run required read-only preflight checks.
- [ ] Identify sensitive files, suspicious secrets, and oversized/incompatible files; exclude or stop according to the plan.
- [ ] Show the proposed change list and wait for explicit approval before remote writes.
- [ ] Execute only the approved scope; stop if actual changes differ from the approved list.
- [ ] Report completed, skipped, and failed items separately.

## 5. File Map / 文件索引

| Path | Agent use |
|---|---|
| [README.md](README.md) | Human overview and verified repository file map |
| [README.en.md](README.en.md) | English overview and matching file map |
| [plan1_local_git_agent_sync_2.md](plan1_local_git_agent_sync_2.md) | Primary Plan 1 instructions; read only for Plan 1 |
| [plan1_local_git_agent_sync_1.md](plan1_local_git_agent_sync_1.md) | Legacy Plan 1 reference; read only when specifically needed |
| [plan2_gemini_desktop_task_github_mcp_1.md](plan2_gemini_desktop_task_github_mcp_1.md) | Plan 2 instructions; read only for Plan 2 |
| [sync.bat](sync.bat), [sync.ps1](sync.ps1) | Plan 1 script examples; not required for initial routing |
| [.gitignore](.gitignore) | Repository ignore rules; not required for routine plan execution |

## 6. Official References / 官方依据

- [Gemini desktop app and Windows connected folders](https://gemini.google/desktop/)
- [Gemini Apps release notes](https://gemini.google/release-notes/)
- [GitHub MCP Server availability and plan requirements](https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/copilot-for-common-tasks/use-the-github-mcp-server)
- [GitHub remote MCP setup](https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/customize-copilot/extend-copilot-with-tools-and-context/set-up-the-github-mcp-server)

**Agent default behavior / Agent 默认行为:** Route → read one plan → ask for missing inputs → preflight → show exact change list → wait for approval → execute only approved actions.  
**路由 → 只读一份方案 → 填参 → 预检 → 展示变更清单 → 等待确认 → 仅执行已批准操作。**
