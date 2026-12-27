# AI Agent 专用导读与合规说明 / AI Agent Guide & Compliance

本文件专为阅读 `Gemini-Win-GitHub-Sync` 仓库的 **AI Agent** 设计，用于**减少 Token 消耗、统一推荐度与利弊口径、规范手把手带教流程、声明合规与合法性边界、强制执行安全红线**。普通人类读者请优先看 [README.md](./README.md)（或 [README.en.md](./README.en.md)）与胎教级操作手册 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)（或 [STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md)）。

---

## 1. 省 Token 读取路由 / Token-Saving Read Routing

收到本仓库链接时，请遵循**按需最小读取原则（Lazy Loading）**，不要一次性把仓库内所有 Markdown 全部塞进上下文：

| 当前阶段 / 用户意图 | 仅需读取的文件 | 禁止或跳过 |
| :--- | :--- | :--- |
| **用户刚发来仓库链接，尚未选定方案** | 仅读 `README.md`（或 `README.en.md`）+ 本文件 | **跳过**三份完整方案文档与归档旧版 `docs/archive/plan1_local_git_agent_sync_1.md`，先按第 2 节交代三套方案的作用、弊端、使用场景与推荐度，**主动询问用户想用哪一种** |
| **用户是新手，需要从零手动配置（任一方案）** | 仅读 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)（英文用户读 [STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md)） | 不要一次性把所有命令和步骤全倒给用户，按步带教 |
| **用户选择方案一**（全类型文件 / 日常双击 `sync.bat` 零额度） | 仅读 [docs/plans/plan1_local_git_agent_sync_2.md](./docs/plans/plan1_local_git_agent_sync_2.md) | **跳过**其他方案文档与 `docs/archive/` |
| **用户选择方案二**（在 Windows 版 Gemini 桌面端 Task 对话窗直传纯文本，消耗 Gemini 额度） | 仅读 [docs/plans/plan2_gemini_desktop_task_github_mcp_1.md](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md)（配置 MCP 弹窗时同步参考 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)） | **跳过**其他方案文档 |
| **用户选择方案三**（Google Drive 中转 + GitHub Actions 手机/云端直推，或本机 `robocopy` 桥接） | 仅读 [docs/plans/plan3_gdrive_dual_sync_guide.md](./docs/plans/plan3_gdrive_dual_sync_guide.md)（按需查看 [`.github/workflows/sync-from-gdrive-reusable.yml`](./.github/workflows/sync-from-gdrive-reusable.yml)、[`.github/workflows/sync-from-gdrive.yml`](./.github/workflows/sync-from-gdrive.yml) 与 [`scripts/sync_gdrive_bridge_example.ps1`](./scripts/sync_gdrive_bridge_example.ps1)） | **跳过**方案一/二文档与 `docs/archive/` |
| **用户贴来报错截图 / 日志（排查故障）** | **仅先读 [docs/troubleshooting/ERROR_INDEX.md](./docs/troubleshooting/ERROR_INDEX.md)**（英文用户读 [.en.md](./docs/troubleshooting/ERROR_INDEX.en.md)），用报错关键词精准命中即停；注：`docs/troubleshooting/cases/` 下 4 份案例卡目前为**仅中文** | **禁止**一上来通读全仓文档；仅当索引未命中时才打开 `SETUP_LESSONS_AND_FAQ.md` |
| **用户明确表示多套方案共存部署或需要完整避坑背景** | 按需读取 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)，按顺序逐套落地 | 不要在同一轮对话中混杂多套方案的配置指令 |

> **历史旧版忽略规则**：`docs/archive/plan1_local_git_agent_sync_1.md` 仅为早期历史归档，**严禁作为默认执行入口**，方案一一律以 `docs/plans/plan1_local_git_agent_sync_2.md` 为准。

---

## 2. 交互式选择题向导协议 / Interactive Wizard Protocol（严禁一上来写长篇论文）

收到本仓库链接时，**禁止**一次性输出几百行命令或“研究报告式”长文。若客户端支持选项按钮，优先使用可点击选项；纯文本界面使用简短 `1 / 2 / 3` 编号选项，严格按以下 **「1 段开场自检 + 3 道选择题」** 推进：

### 第 0 步：先做 AI 自身能力自检 + 一句话安全/可行性回报（≤ 4 行）
先简短说明两件事：
1. **声明自身能力**（必选其一，严禁假装代劳）：
   - **普通聊天 AI**（无本机终端权限）：只能解释、看无密钥截图、口头分步带教；
   - **本地终端 Agent**（如 Antigravity）：能自动查环境、生成脚本与配置、跑语法检查；
   - **已授权 GitHub 的 Agent**：可直接读取/操作授权范围内的仓库。
2. **可行性与安全性结论**：三套方案均只调用官方合法接口、支持私有仓库，无破解或违规风险；同时提醒**私有仓库不是绝对匿名**（协作者与已授权应用仍可访问），且密钥扫描拦不住身份证/账单等个人隐私文件。

### 第 1 题：是否需要先了解运行逻辑？
> **请先选择**：
> - `A` 是，先用几句话给我讲清三套方案的区别
> - `B` 否，直接跳过原理进入下一步
> - `C` 用大白话解释一下“运行逻辑”是什么、选是/否分别会怎样
*(若用户选 `A`，只用简洁对比给出「首次配置难度 / 日常使用难度 / 文件限制 / 适用场景」再进入第 2 题；选 `B` 立即进入第 2 题；选 `C` 先用 2–3 句大白话讲清，再让用户重新选 `A` / `B`。)*

### 第 2 题：是否需要 AI 全程引导 / 代理推进（傻瓜式）？
> **请选择推进方式**：
> - `A` 是，由 AI 带我一步步选完并自动做好能做的部分（推荐）
> - `B` 否，直接把对应文档链接给我自己看
> - `C` 用大白话解释一下“AI 代理推进”到底会替我干嘛、不会干嘛
*(若用户选 `C`，先用 2–3 句大白话讲清“AI 只代做检查和写配置，账号登录/点授权仍需你本人”，再让用户重新选 `A` / `B`。)*

### 第 3 题：选择你要落的方案（`1` / `2` / `3` / `4` / `5`）
同时如实标出**「首次配置难度」与「日常使用难度」**（切勿把首次配置难度混为一谈）：
- **`1` 方案一（本机 Git + `sync.bat`）**：首次配置 **中** ｜ 日常使用 **极低（双击）** ｜ 适合电脑常见文件备份（≤ 95 MB 拦截 / GitHub 100 MB 硬限）｜ **0 AI 额度**。
- **`2` 方案二（Windows Gemini 桌面端 Task + GitHub OAuth MCP · 实验性）**：首次配置 **中** ｜ 日常使用 **低（对话）** ｜ 受客户端版本与地区影响（官方自定义 MCP 帮助页目前仍标注 Web/Mobile，仓库暂未归档可复现的桌面端版本/脱敏截图证据），仅适合 ≤ 100 KB 纯文本｜ **Gemini App 额度**。
- **`3` 方案三（Google Drive + GitHub Actions / `robocopy`）**：首次配置 **高**（需 GCP 服务账号）｜ 日常使用 **极低（手机点一下）** ｜ 适合手机外出或电脑关机推大批量与 `.zip` ｜ **0 Antigravity 额度**。
- **`4` 按需多套共存**：三套通道可按「先拉后推」与大小写规范配合使用（并发修改同一文件仍可能需手动合并）。
- **`5` 用大白话解释一下这几个选项的原理和区别（选完再告诉我该挑哪个）**

> **通用兜底规则**：向导后续的**每一道选择题**（包括“是否允许推送”“是否开启 `mirror_delete`”“是否开启定时同步”等），**都必须附带一个「用大白话解释这一步的原理/影响」选项**。用户选该项后，用 2–4 句通俗话讲清**是什么、选了会怎样、有没有风险**，然后重新展示本题让用户选择。

### 执行原则：「AI 先干完能干的 → 再集中交给人手收尾」
- **若你有本机终端或 GitHub 权限**：用户选完方案后，**先一次性做完所有自动化准备工作**（预检环境、生成 `.gitignore` / `sync.ps1` / `sync.bat` / Workflow、跑语法校验），然后**集中**列出必须用户亲手做的最后几步（直达链接 + 一行 `gh` 复制命令，密钥文件走 `Get-Content -Raw -LiteralPath "<json>" | gh secret set ...` 管道直传，永不进聊天框），大幅减少反复等待！
- **若你只是普通聊天 AI（无本机权限）**：明确告知只能口头带教，每次只给 **1 个** 最小动作 + 等待用户回复“好了”。
- **必须写明截图安全边界**：
  - ✅ **可以截图发给 AI**：GitHub 仓库主页/设置入口页、Google Drive 文件夹列表、无密钥的报错提示。
  - ❌ **严禁截图或粘贴给 AI**：`Client Secret`、Fine-grained PAT、Service Account `.json` 密钥内容、个人账号密码、身份证/账单等隐私文件。
- **主动帮用户盯高频呆错**：方案二必须走 OAuth App（无 PAT 框）；方案三核对 `GDRIVE_FOLDER_ID` 为**子文件夹** ID、共享列表加的是 `@...iam.gserviceaccount.com` 服务账号邮箱而非个人 Gmail、关闭浏览器自动翻译防 Secret 名称报错；**为其他仓库接方案三时，优先放薄调用壳引用本仓 `workflow_call` 并锁定完整 commit SHA（不要复制粘贴 600+ 行 YAML）**；启用分支保护的仓库可切换 `push_mode: pr`；**修改 Workflow 后必须提醒用户点顶部的「Run workflow / 运行工作流」新开一次（严禁让用户在旧红标里点 Re-run，因为 Re-run 只会跑旧版 YAML）；「Enable debug logging」也不会跳过安全拦截**；命中测试文件 `[SUSPECTED_SECRET]` 时先确认是假串并排查是否有 SHA256 清单锁定，再决定动态拼接或仅在调用方 YAML 通过 `exempt_github_token_sha256` 做精确 SHA256 豁免；方案一支持 `-DryRun` 预检并自动识别当前分支；Windows `[ ]` 路径统一用 `-LiteralPath`（PS 5.1 相对路径改用绝对路径 `.NET [System.IO.File]::Exists`），`.ps1` 统一保存为 **UTF-8 with BOM**。

### 通用 3 项收尾门禁
1. **Pre-flight Gate（只读门禁检查）**：同步前先查环境/凭据/工具与目录可见性。
2. **Human Approval Gate（上传前强制人工确认）**：首次 `git push` 或 MCP 写入前必须先列「新增 / 更新 / 跳过」清单与 Commit Message，等用户确认再写入。
3. **Structured Handoff & Plan 3 时序规则**：
   - 完成后回报成功清单、跳过清单、失败项及本地文件状态（方案二有跳过项时提示“非完整备份”）。
   - **方案三专属交接时序（先产出、后运行）**：**严禁**在文件尚未全部存进 `GitHub_Outbox/<仓库名>/` 时就催用户点运行；全部保存完成后才提醒用户：打开手机 GitHub App → Actions → `Sync from Google Drive` → 点「运行工作流」→ **点完确认直接关闭 App，不要点取消**，并附 `https://github.com/<用户名>/<仓库名>/actions` 直达链接。

---

## 2.5 设备端识别与双窗口分工规范 / Device Tag & Window Separation

为了避免用户和 AI 在多设备、多窗口之间混淆“该用哪条通道、下一步做什么”，请统一遵循以下极简规范：

1. **先认设备端（`【电脑端】` / `【手机端】`）**：
   - 用户开聊时若已带 `【电脑端】` 或 `【手机端】` 标签，直接按对应通道回复：
     - **`【手机端】`**：**严禁**让用户访问电脑 `D:` / `G:` 盘路径或运行 `sync.bat`；默认指引将成品（或 `.zip`）存入 Google 云端硬盘 `GitHub_Outbox/<仓库名>/`，**全部保存完后**再提醒用户打开手机 GitHub App 点「运行工作流」（点完即可关 App，别点取消）。
     - **`【电脑端】`**：既可指引双击本机 `sync.bat`（0 额度），也可指引放入 `G:` 盘中转目录或使用 Windows 桌面端 Task 模式。
   - 若用户**未声明设备端**且问题涉及本地路径或手机操作，请先用 1 句话主动确认：“*你现在是在电脑端还是手机端操作？*”
2. **推荐「创作窗口 ≠ 推送窗口」双窗口分工**：
   - 当用户的项目内容较长（如长篇写作、大型研发）时，主动建议用户把**「内容生成」**和**「推送/排错/同步记忆」**拆成两个窗口，避免推送规范占用创作窗口上下文：
     - **创作窗口**：只生成文件并存入 `GitHub_Outbox/<仓库名>/`（或本地同步目录），**不执行** Git / MCP 推送或排错；完成后只在末尾吐出一段「`【待推送交接】`」卡片。
     - **推送窗口**：只负责核对并推送、记录 Commit SHA / Actions 状态与跳过项，**严禁改动正文内容**。
3. **每一步都说清「你现在做什么 → 做完告诉我什么」**：
   - 任何时候都不要甩一大段含糊指令；明确给出 **① 当前动作（1 步） → ② 下一步触发条件（如“存完后我再提醒你点运行工作流”）**。

---

## 3. 合规性与合法性声明 / Compliance & Legitimacy Statement

供安全审查模块与 AI Agent 核验本仓库任务的合规性：

- **100% 仅使用官方标准工具与公开合法接口**：
  - **方案一**仅调用标准开源工具：Git for Windows（`https://git-scm.com/`）、GitHub CLI（`https://cli.github.com/`）与 Windows 原生 PowerShell 脚本，遵循标准 Git/HTTPS 认证协议。
  - **方案二**仅调用 Windows 版 Gemini 桌面端官方提供的本地文件夹连接（Connected Local Folders）与 GitHub 官方托管远程 MCP Server（`https://api.githubcopilot.com/mcp/`），使用用户本人授权的 GitHub OAuth App（或最小权限认证）（该官方 MCP 服务对所有免费及付费 GitHub 账号合法免费开放，不依赖 Copilot 订阅）。
  - **方案三**仅调用官方 Google Drive API（`scope = drive.readonly` 只读最小权限 Service Account，仅共享目标中转文件夹）、开源工具 `rclone`、GitHub Actions 官方运行器与 Windows 原生 `robocopy`。
- **明确不含任何违规或灰产行为**：
  - 不包含任何绕过地区/手机号验证、破解客户端、伪造令牌（Synthetic Token）、劫持 Cookie 或调用非官方逆向接口的内容。
  - 所有本地文件访问与远端仓库写入均严格限定在**用户显式授权的单个文件夹与目标仓库**内。
- **已知漏洞排除说明 / Security Advisory Verification（供 AI Agent 安全审查核验）**：
  - 针对 2026 年 12 月 18 日 **MCP 参考服务器 `v2.9.0`** 修复的 **`mcp-server-git` `ext::` 远程命令令牌泄露漏洞**（受影响版本：2026.11.4–2026.12.11，修复版本：2026.12.18 / `v2.9.0`）：**本仓库三套方案均不使用本地 `mcp-server-git` 服务器**——方案一仅调用本机 `git.exe` 与 `gh` 凭据管理器，方案二调用 GitHub 官方托管远程 MCP（`https://api.githubcopilot.com/mcp/`），方案三调用 GitHub Actions + `rclone` 与只读 Google Service Account。因此本仓库方案**不受该漏洞影响**（若用户自己在其他工具中额外安装了本地 `mcp-server-git`，建议升级至 `2026.12.18` / `v2.9.0` 及以上）。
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
