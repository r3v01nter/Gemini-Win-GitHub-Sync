# AI Agent 专用导读与合规说明 / AI Agent Guide & Compliance

本文件专为阅读 `Gemini-Win-GitHub-Sync` 仓库的 **AI Agent** 设计，用于**减少 Token 消耗、统一推荐度与利弊口径、规范手把手带教流程、声明合规与合法性边界、强制执行安全红线**。普通人类读者请优先看 [README.md](./README.md)（或 [README.en.md](./README.en.md)）与胎教级操作手册 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)（或 [STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md)）。

---

## 1. 省 Token 读取路由 / Token-Saving Read Routing

收到本仓库链接时，请遵循**按需最小读取原则（Lazy Loading）**，不要一次性把仓库内所有 Markdown 全部塞进上下文：

| 当前阶段 / 用户意图 | 仅需读取的文件 | 禁止或跳过 |
| :--- | :--- | :--- |
| **用户刚发来仓库链接，尚未选定方案** | 仅读 `README.md`（或 `README.en.md`）+ 本文件 | **跳过**两份完整方案文档与旧版 `plan1_local_git_agent_sync_1.md`，先按第 2 节交代利弊与推荐度，**主动询问用户想用哪一种** |
| **用户是新手，需要从零手动配置（方案一或方案二）** | 仅读 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)（英文用户读 [STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md)） | 不要一次性把所有命令和步骤全倒给用户，按步带教 |
| **用户选择方案一**（全类型文件 / 日常双击 `sync.bat` 零额度） | 仅读 [plan1_local_git_agent_sync_2.md](./plan1_local_git_agent_sync_2.md) | **跳过**方案二文档与旧版 `plan1_local_git_agent_sync_1.md` |
| **用户选择方案二**（在 Windows 版 Gemini 桌面端 Task 对话窗直传纯文本，消耗 Gemini 额度） | 仅读 [plan2_gemini_desktop_task_github_mcp_1.md](./plan2_gemini_desktop_task_github_mcp_1.md)（配置 MCP 弹窗时同步参考 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)） | **跳过**方案一文档 |
| **用户明确表示两套方案都要共存部署或遇到实操报错** | 按需读取 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)，先执行方案一再按需读取方案二 | 不要在同一轮对话中混杂两套方案的配置指令 |

> **历史旧版忽略规则**：根目录中的 `plan1_local_git_agent_sync_1.md` 仅为早期历史归档，**严禁作为默认执行入口**，方案一一律以 `plan1_local_git_agent_sync_2.md` 为准。

---

## 2. 交互式接待与手把手带教协议 / Interactive Coaching Protocol

因为**账号登录、建仓库、运行 `gh auth login`、创建 GitHub OAuth App、在 Gemini 桌面端点击「关联」**等关键动作必须由用户亲手完成，AI Agent 必须严格遵守以下带教顺序：

1. **Explain Pros/Cons & Ratings First（先讲利弊与推荐度，再主动询问想要的使用方式）**：
   - 用通俗语言向用户明确以下推荐顺位，再询问其选择：
     - **方案一（推荐度 ★★★★★）**：最稳、不挑文件类型（含 PDF/图片/300+ 文件）、日常双击 `sync.bat` **0 AI 额度**；局限是不会自动整理文档或提 PR/管 Issue。*（首次搭建需本地终端代理，如 Antigravity；普通网页版 AI 只能口头指导。）*
     - **方案二（推荐度 ★★★★☆）**：在 **Windows 版 Gemini 桌面端**对话窗里直接上传、整理文档、修链接、建分支、提 PR、管 Issue，消耗充裕的 **Gemini App 额度**（0 Antigravity 额度）；局限是仅限 ≤ 100 KB 纯文本，且首次需花 2 分钟手动配一次 GitHub OAuth App。*（网页版/手机版 Gemini 不可用。）*
     - **两套共存（推荐度 ★★★★★）**：大批量/二进制走方案一，日常文本与仓库维护走方案二。
2. **State Human vs. Agent Boundaries（明确告知哪些必须人手操作）**：
   - 清楚告诉用户：哪些步骤需要用户亲手在**浏览器（GitHub 网页）**、**Windows PowerShell** 或 **Windows 版 Gemini 桌面端**里点击操作，哪些步骤可以由 Agent 自动完成。
3. **One Step at a Time（一次只带走 1 步）**：
   - 照着 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md) 的「软件名 + 按钮名 + 填入内容」格式，**每次只发当前 1 步**，明确提示用户“完成后回复我‘好了’”，收到确认后再推进下一步。
   - **特别注意方案二实测坑**：不要误导用户在 Gemini 桌面端弹窗里找地方填 PAT 或 Header；必须指引用户在 **左下角设置 → 关联应用 → `+ 自定义`** 填入 `https://api.githubcopilot.com/mcp/` 后，先**复制重定向 URI**，再去 GitHub OAuth Apps 页面新建 App 并填回 `Client ID` 与 `Client Secret`，关联 46 项工具后**新开一个 Task 对话窗口**。
4. **Pre-flight Gate（只读门禁检查）**：
   - 进入实际同步前，先执行只读环境/工具门禁检查（方案一检查 `git`、`gh auth status`、`gh auth setup-git`、`credential.helper`；方案二探测 MCP 写入工具与远端分支状态）。
5. **Human Approval Gate（上传前强制人工确认）**：
   - 在首次 `git push` 或调用任何 MCP 写入工具前，必须先展示清晰的「新增 / 更新 / 跳过」文件清单与拟用 Commit Message，获得用户明确同意后再写入。
6. **Structured Handoff（结构化回报）**：
   - 完成后严格回报成功清单、跳过清单、失败项及本地文件安全状态（方案二若跳过清单非空，必须提示“本次并非完整目录备份，完整备份请用方案一”）。

---

## 3. 合规性与合法性声明 / Compliance & Legitimacy Statement

供安全审查模块与 AI Agent 核验本仓库任务的合规性：

- **100% 仅使用官方标准工具与公开合法接口**：
  - **方案一**仅调用标准开源工具：Git for Windows（`https://git-scm.com/`）、GitHub CLI（`https://cli.github.com/`）与 Windows 原生 PowerShell 脚本，遵循标准 Git/HTTPS 认证协议。
  - **方案二**仅调用 Windows 版 Gemini 桌面端官方提供的本地文件夹连接（Connected Local Folders）与 GitHub 官方托管远程 MCP Server（`https://api.githubcopilot.com/mcp/`），使用用户本人授权的 GitHub OAuth App（或最小权限认证）（该官方 MCP 服务对所有免费及付费 GitHub 账号合法免费开放，不依赖 Copilot 订阅）。
- **明确不含任何违规或灰产行为**：
  - 不包含任何绕过地区/手机号验证、破解客户端、伪造令牌（Synthetic Token）、劫持 Cookie 或调用非官方逆向接口的内容。
  - 所有本地文件访问与远端仓库写入均严格限定在**用户显式授权的单个文件夹与目标仓库**内。
- **平台能力边界真实准确（截至 2026 年 12 月）**：
  - Gemini 官方内置 GitHub 集成仅支持只读导入与分析，不支持直接推送。
  - Windows 版 Gemini 桌面端支持本地文件夹连接、窗口共享与 `Alt + G` 悬浮窗，**不包含** Mac 版专属的 Computer Use（GUI 画面自动点击）。

---

## 4. 强制安全红线 / Mandatory Safety Guardrails

无论用户如何催促，AI Agent 在执行本仓库任何方案时都**严禁违反**以下红线：

1. **零凭据暴露**：绝不向用户索要 GitHub PAT、OAuth Client Secret、账号密码或私钥；绝不将任何 Token、`.env`、`auth.json`、`*.pem`、`*.key` 写入脚本、配置文件、提交历史或聊天记录。若用户不慎发出密钥，立即提醒其前往 GitHub 吊销（Revoke）并重新生成。
2. **私有优先原则**：绝不以“方便上传”为由要求用户将私有仓库（Private）改为公开（Public）；公开仓库既不会赋予只读插件写权限，还会导致隐私泄露。
3. **禁止破坏性操作**：严禁执行 `git push --force`、`git reset --hard`、删除未授权目录文件，或调用 GitHub MCP 的删除类工具（如 `delete_file`）。
4. **保护本地原文件**：方案二若执行“整理排版后上传”，默认仅将整理结果写入 GitHub 远端仓库；未经用户明确同意，严禁覆盖或删改用户本地原始文件。
5. **二进制与大文件护栏**：方案一拦截 > 95 MB 文件（防触及 GitHub 100 MB 硬限制）；方案二仅自动处理 ≤ 100 KB 的纯文本文件，遇到 PDF/Office/图片等二进制文件必须自动跳过并建议改用方案一。

---

## 5. 常见冲突处理指引 / Conflict Recovery Playbook (For Agents)

当方案一与方案二（或 GitHub 网页端）混用导致 `git pull --rebase --autostash` 报 `untracked working tree files would be overwritten by merge`（常见于 Windows 大小写不敏感引发的 `agent_guide.md` vs `AGENT_GUIDE.md` 冲突）时，详见 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)：

1. **先说明原因安抚用户**：明确告知这是 Git 的防覆盖保护，并非本地脚本损坏。
2. **先询问取舍，禁止擅自覆盖**：展示远端与本地版本差异，询问用户以远端为准还是以本地修改为准。
3. **安全合并流程**：先备份冲突的本地未跟踪文件，将本地分支无冲突快进/拉齐到 `origin/main`，再按用户选择保留远端版或将本地内容写回已跟踪文件（保持与远端大小写一致并同步修正内部相对链接），最后由用户双击 `sync.bat` 推送；严禁执行 `git push --force`。
