# Gemini-Win-GitHub-Sync

[中文](./README.md) | [English](./README.en.md) | [新手胎教级操作手册](./STEP_BY_STEP_GUIDE.md) | [🤖 致 AI Agent 专用导读（AGENT_GUIDE.md）](./AGENT_GUIDE.md)

面向 **Windows 10/11** 用户的免费开源工具箱与 AI Agent 交互式指南，帮助你安全打通**「本地文件夹 / Google 云端硬盘 ↔ GitHub 仓库」**（私有或公开均可），内置三套**相互独立、可同时共存**的方案，以及**人类一看就懂、AI Agent 也能按步手把手带教**的双语文档。

---

## 这个仓库能帮你实现什么？（核心作用）

配置完成后，你可以用非常省事的方式做到以下事情：

- **在云端对话窗口里用 Gemini 额度直接操控仓库**：在 Windows 版 Gemini 桌面端新建 Task 对话，让 AI 帮你读取/编辑本地文件并直接上传到 GitHub。
- **让 AI 自己帮你整理和维护仓库**：不只是传文件——你还可以直接让 Gemini 检查目录结构、修复失效的超链接、补齐中英文 README 和使用说明、规范命名、新建分支、提交 PR 或管理 Issue。
- **不占开发代理额度，做到零额度大批量备份**：遇到几百个文档、PDF、图片或代码压缩包时，改用本机一键脚本双击 `sync.bat` 同步，日常纯走本机 Git，**0 AI 额度消耗**。
- **新手零门槛落地**：仓库内附带「人机分工」的胎教级操作手册——你把仓库链接发给 AI Agent，它会先问你想怎么用、讲清利弊与推荐度，再一步步告诉你在哪个软件里手动点哪里，不会乱代劳或向你要密钥。

---

## 作者初衷（为什么要做这个仓库）

我日常使用订阅时经常遇到一个很现实的问题：**Gemini App（桌面端 / 网页端）的额度很充裕、平时根本用不完**，反而是 **Antigravity 这类开发代理的额度非常紧张、很容易耗尽**。

所以我做了这个仓库，核心目的就是**把“本地文件读写、上传 GitHub、整理仓库文档”这类高频杂活从昂贵的开发代理额度里拆出来**：
- 平时想边对话边整理文档、改 README、维护仓库，就用 **Gemini 桌面端自己的充裕额度**直接完成；
- 平时做全量备份、传大批量资料或二进制文件，就用**本机一键 Git 脚本**做到 **0 AI 额度消耗**。

同时把我实际配置过程中踩过的坑（PowerShell 中文编码、方括号路径、只同步子目录、Gemini 桌面端必须走 OAuth App 接入 GitHub MCP 等）全部写进文档，让后来者少走弯路。

---

## 30 秒速选：按「设备端」一看就懂（新手推荐度）

- **【电脑端】日常最稳、最简单（主力）** → **方案一（推荐度：★★★★★）**：文件放本地文件夹 → 双击 `sync.bat` 回车，**0 AI 额度**。
- **【电脑端】想边聊边整理文档 / 修链接 / 管 PR 与 Issue（辅助）** → **方案二（推荐度：★★★★☆）**：Windows 版 Gemini 桌面端 Task 模式挂载本地文件夹 + GitHub OAuth MCP（首次需 2 分钟配 OAuth）。
- **【手机端】出门在外 / 电脑彻底关机推大批量或 `.zip`（主力）** → **方案三（推荐度：★★★★★）**：文件存进 Google Drive `GitHub_Outbox/<仓库名>/` → **等 AI 全部存完后** → 手机 GitHub App 点「运行工作流」（点完即可直接关 App）。
- **长期主力推荐**：三套方案**按需共存（★★★★★）**，日常开聊顺手带一句 **`【电脑端】`** 或 **`【手机端】`**，AI 就不会给错步骤！

> **找对你的 AI 搭档（避免走错窗口）**：
> - **方案一首次搭建**：发给**具备本机终端权限的 AI 代理**（如 Antigravity）可直接帮你生成脚本；若发给普通网页版 AI，它只能充当教练口头一步步指导你手动建文件。
> - **方案二日常使用**：必须在 **Windows 版 Gemini 桌面端（Task 模式）** 中操作，网页版与手机版无法挂载本地文件夹。

---

## 三套方案的独立介绍与隔离边界

为了避免混淆，下面把**方案一**、**方案二**和**方案三**彻底拆开说明。它们走的是**完全不同的通道**，职责清晰、互不干扰。

### 方案一：本机 Git + 一键脚本（`sync.bat` / `sync.ps1`）

> **定位**：纯粹的**本机文件增量同步工具**，日常运行完全不经过 AI 对话。  
> **新手推荐度**：★★★★★（最稳、几乎不挑环境、日常 0 AI 额度）

- **对应文档**：[`docs/plans/plan1_local_git_agent_sync_2.md`](./docs/plans/plan1_local_git_agent_sync_2.md)
- **能做什么**：同步本地文件夹里的**所有类型文件**（代码、Markdown、PDF、Word、图片、压缩包，以及 **300+ 文件**等大批量内容；单文件 ≤ 100 MB）。支持通过 `git sparse-checkout` 只同步仓库下的某个子目录。
- **走哪条通道**：你电脑上的 **Git for Windows + GitHub CLI（`gh`）**，通过本机凭据直连 GitHub。
- **日常额度消耗**：**0 AI 额度**（仅首次初始化可用少量代理额度帮你生成脚本，也可以全程手动）。
- **日常怎么用**：打开本地文件夹，**双击 `sync.bat`** → 输入提交说明或直接回车即可。
- **主要利弊**：
  - ✅ 优点：不挑文件类型、支持大批量同步、0 AI 额度、配置一次长期省心。
  - ⚠️ 局限：**不会**自动帮你润色文章、整理目录、修链接、提 PR 或管 Issue；仅负责忠实、快速、安全地同步文件。

---

### 方案二：Windows 版 Gemini 桌面端 Task + GitHub 官方远程 MCP

> **定位**：**对话式 AI 仓库管家**，用自然语言让你在 Gemini 窗口里读写本地文件并直接操控 GitHub。  
> **新手推荐度**：★★★★☆（功能最智能，首次需在浏览器与桌面端花 2 分钟完成 OAuth App 授权）

- **对应文档**：[`docs/plans/plan2_gemini_desktop_task_github_mcp_1.md`](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md)（真实 OAuth 配置步骤见 [`SETUP_LESSONS_AND_FAQ.md`](./SETUP_LESSONS_AND_FAQ.md)）
- **能做什么**：在 Windows 版 Gemini 桌面端对话窗里，读取你授权挂载的本地文件夹、把整理好的内容**直接提交到 GitHub**、读取远端仓库、**自己整理文档与修复链接**、创建分支、发起 PR、管理 Issue。
- **走哪条通道**：Windows 版 Gemini 桌面端（Task 模式）+ GitHub 官方远程 MCP（`https://api.githubcopilot.com/mcp/`，免费无需 Copilot 会员）+ **GitHub OAuth App 授权**（桌面端弹窗不支持直填 PAT）。
- **日常额度消耗**：消耗 **Gemini App 额度**，**不消耗 Antigravity 额度**。
- **日常怎么用**：在 Gemini 桌面端**新开一个 Task 对话窗**，连接本地文件夹，直接发自然语言指令即可。
- **主要利弊**：
  - ✅ 优点：无需敲命令、边聊边整理文档直接上传、能全盘维护仓库与 PR/Issue，充分利用充裕的 Gemini App 额度。
  - ⚠️ 局限：**不适合**传 PDF、Word、图片、压缩包等二进制文件或 > 100 KB 大文件，也不适合单批大批量同步；**不能**在网页版/手机版 Gemini 中使用。

---

### 方案三：Google Drive 中转 + GitHub Actions / 本机双通道同步（手机/云端增强）

> **定位**：**电脑关机也能用手机一键推送**的云端中转通道，彻底绕开 Gemini 桌面端本地断线与 GitHub MCP 单批 100 文件/小文件限制。  
> **新手推荐度**：★★★★★（已端到端实测跑通，日常 0 AI 额度）

- **对应文档与模板**：[`docs/plans/plan3_gdrive_dual_sync_guide.md`](./docs/plans/plan3_gdrive_dual_sync_guide.md)、[`.github/workflows/sync-from-gdrive.yml`](./.github/workflows/sync-from-gdrive.yml)、[`scripts/sync_gdrive_bridge_example.ps1`](./scripts/sync_gdrive_bridge_example.ps1)
- **工作流关键参数速查**（完整说明与排障见方案三文档）：
  - **Inputs**：`target_subdir`（默认兜底 `inbox/gdrive`，填 `.` / `ROOT` 才允许根目录）、`unzip_archives`（默认 `true`）、`export_google_docs`（默认 `false`）、`commit_message`（可选）、`debug_listing`（默认 `false`，不打印文件名）、`mirror_delete`（默认 `false`，仅非根目录允许 `--delete`）。
  - **Variable / Secrets**：`TARGET_SUBDIR`（仓库默认目录）、`GDRIVE_SA_JSON`、`GDRIVE_FOLDER_ID`。
  - **默认语义**：**不删除**远端已有文件，日志与 Actions Summary **不输出**文件清单和凭据。
- **能做什么**：Gemini 只管把成品（散文件、文件夹或 `.zip` 压缩包）存进 Google Drive 的 `GitHub_Outbox/<仓库名>/`；之后无论电脑是否开机，都能在**手机 GitHub App / 浏览器点 `Run workflow`** 由 GitHub Actions + `rclone` 自动拉取（可安全解压 `.zip`、防路径穿越/敏感文件/大小写撞名）并原生 `git push`；电脑开机时也可用本机 `robocopy` 桥接脚本单向增量同步到本地独立 Git 仓库。
- **日常额度消耗**：**0 Antigravity 额度**（公开仓库 Actions 免费无限用，私有仓库每月免费 2,000 分钟）。
- **日常交互时序（重要）**：**先让 Gemini 全部做完并存进云盘 → AI 提醒你 → 你再打开手机 GitHub App 点「运行工作流」→ 点完确认直接关 App**（切勿提前运行或误点取消）。
- **关键避坑**：**严禁把 `.git` 目录直接放进 `G:` 盘**；Google Drive 桌面版缓存建议迁到机械盘/大空间盘以防占满 C 盘，并确保把中转文件夹共享给 **Service Account 邮箱**（不是你自己的 Gmail 地址）。

---

### 三套方案如何隔离与共存？（作用 · 弊端 · 使用场景）

| 维度 | 方案一（本机脚本） | 方案二（Gemini MCP） | 方案三（Google Drive 双通道） |
| :--- | :--- | :--- | :--- |
| **核心作用** | 本机全类型文件一键增量同步 | 对话式 AI 仓库管家（改文档、管 PR/Issue） | 电脑关机也能用手机触发的云端中转大批量推送 |
| **主要优势** | 最稳、0 AI 额度、支持 PDF/图片/300+ 文件 | 免敲命令、边聊边整理并维护仓库、用 Gemini 额度 | 不受 MCP 100 文件/小文件限制、支持 `.zip` 自动解压、断线零烦恼 |
| **弊端 / 局限** | 需电脑开机；不会自动整理文档或提 PR | 仅限 ≤ 100 KB 纯文本；桌面端连本地易断线/授权中断；需 2 分钟配 OAuth | 单向同步（不自动删远端旧文件）；首次需建只读服务账号并共享目录 |
| **最适合场景** | 电脑本地大量资料、源码、图片/PDF 长期备份 | 平时想在聊天框润色文档、修链接、管分支/Issue | 手机端/外出办公、经常由 Gemini 产出一大包文件存入 Google Drive 后推送 |
| **运行位置** | 本地 PowerShell / `sync.bat` | Windows 版 Gemini 桌面端 Task 对话窗 | GitHub Actions 云端（或本机 `robocopy` 桥接） |
| **授权方式** | `gh auth login` + `gh auth setup-git` | GitHub OAuth App（Client ID + Secret） | Google Service Account JSON + 单个共享文件夹 |
| **AI 额度** | **0 AI 额度** | **Gemini App 额度**（0 Antigravity 额度） | **0 Antigravity 额度** |
| **是否可共存** | 可以！三套方案均走标准 `git pull --rebase` 对齐远端，指向同一仓库完全不冲突。 | 同左 | 同左 |

---

## 仓库目录结构（已按用途归类）

```text
Gemini-Win-GitHub-Sync/
├── .github/workflows/
│   └── sync-from-gdrive.yml            # 方案三云端 Workflow（支持手机一键触发与 .zip 安全解压）
├── README.md / README.en.md            # 中英文总览、作用/弊端/场景对比与入口
├── STEP_BY_STEP_GUIDE.md / .en.md      # 中英文三方案胎教级操作手册（最简人机接力版）
├── AGENT_GUIDE.md                      # AI Agent 专用导读（省 Token 路由、命令接力带教协议与红线）
├── SETUP_LESSONS_AND_FAQ.md            # 实战避坑大全（BOM/方括号/OAuth/大小写冲突）
├── sync.bat / sync.ps1                 # 方案一根目录双击一键同步脚本
├── docs/
│   ├── plans/                          # 三套正式方案主文档
│   │   ├── plan1_local_git_agent_sync_2.md
│   │   ├── plan2_gemini_desktop_task_github_mcp_1.md
│   │   └── plan3_gdrive_dual_sync_guide.md
│   └── archive/                        # 历史旧版归档（默认跳过）
│       └── plan1_local_git_agent_sync_1.md
└── scripts/
    └── sync_gdrive_bridge_example.ps1  # 方案三本机 G: 盘 → 本地仓库 robocopy 桥接示例
```

---

## 仓库文件地图（人类导航 & Agent 省 Token 索引）

为了避免 AI Agent 反复翻找目录浪费 Token，下表列出了仓库内每个文件的用途与读取时机：

| 文件路径 | 用途说明 | 谁需要读 / 何时读取 |
| :--- | :--- | :--- |
| [./README.md](./README.md) | 中文总览：仓库作用、作者初衷、推荐度速选、三方案独立边界与文件地图 | 人类必看；Agent 入口必读 |
| [./README.en.md](./README.en.md) | 英文总览（与中文版内容一一对应） | 英文用户阅读 |
| [./STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md) | **中文胎教级分步操作手册**：逐软件、逐按钮讲清人机分工（人类手动做哪步、Agent 做哪步） | **新手首选**；Agent 带教必读 |
| [./STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md) | **英文胎教级分步操作手册**（与中文版 1:1 对应） | 英文新手；英文带教必读 |
| [./AGENT_GUIDE.md](./AGENT_GUIDE.md) | **AI Agent 专用导读**：省 Token 读取路由、推荐度话术、人机带教协议与安全红线 | **AI Agent 必读**（普通用户可跳过） |
| [./SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md) / [.en.md](./SETUP_LESSONS_AND_FAQ.en.md) | **实战避坑与 FAQ（中英文）**：PowerShell 编码与方括号路径、子目录稀疏检出、OAuth 接入 GitHub MCP、方案三 Service Account 排错与多方案防冲突 | 实操配置 MCP/云端直推或遇到报错时必看 |
| [./docs/plans/plan1_local_git_agent_sync_2.md](./docs/plans/plan1_local_git_agent_sync_2.md) / [.en.md](./docs/plans/plan1_local_git_agent_sync_2.en.md) | **方案一正式主文档与任务书（中英文）**：本地 Git 初始化、凭据校验与 `sync.bat` 零额度同步 | 仅在用户选择**方案一**时读取 |
| [./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md) / [.en.md](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md) | **方案二正式主文档与任务书（中英文）**：Windows Gemini Task + GitHub 官方 MCP（OAuth）配置与上传 | 仅在用户选择**方案二**时读取 |
| [./docs/plans/plan3_gdrive_dual_sync_guide.md](./docs/plans/plan3_gdrive_dual_sync_guide.md) / [.en.md](./docs/plans/plan3_gdrive_dual_sync_guide.en.md) | **方案三正式主文档（中英文）**：Google Drive 中转 + GitHub Actions / 本机 `robocopy` 双通道配置与避坑指南 | 仅在用户选择**方案三**（手机/云端直推）时读取 |
| [./.github/workflows/sync-from-gdrive.yml](./.github/workflows/sync-from-gdrive.yml) | **方案三云端 Workflow 模板**：`rclone` 拉取共享目录、安全解压 `.zip`、防撞/敏感拦截并原生推送 | 启用云端直推时放入目标仓库 |
| [./scripts/sync_gdrive_bridge_example.ps1](./scripts/sync_gdrive_bridge_example.ps1) | **方案三本机桥接脚本示例**：PowerShell 5.1 兼容的 `G:` 盘 → 本地仓库 `robocopy` 单向增量拷贝（UTF-8 BOM） | 需要本机桥接 `G:` 盘时参考 |
| [./docs/archive/plan1_local_git_agent_sync_1.md](./docs/archive/plan1_local_git_agent_sync_1.md) | *(历史旧版归档)* 方案一早期草稿，已被 `_2.md` 取代 | **默认跳过**，请勿作为执行入口 |

---

## 新手 3 步快速开始（不用自己敲命令）

1. **先选方案**：看上方「30 秒速选」，按你的设备端（`【电脑端】` / `【手机端】`）与文件类型挑方案一、二、三或按需共存。
2. **发给对应的 AI Agent**：把本仓库地址或 [`STEP_BY_STEP_GUIDE.md`](./STEP_BY_STEP_GUIDE.md) 原样发给你的 AI Agent（方案一首次搭建交给 Antigravity 等本地终端代理；方案二交给 Windows 版 Gemini 桌面端 Task 模式）。
3. **跟着一步步手动点 + 确认清单**：Agent 会先讲清利弊和推荐度，再明确告诉你**哪个动作需要你在 GitHub 网页或 Gemini 桌面端亲手点**（每次只走 1 步）；准备就绪后展示待上传清单，经你确认再安全提交。

---

## 动手前必看的 3 条避坑与安全前提

- **Gemini 内置 GitHub 集成目前仅支持只读**：网页版和手机版无法挂载本地文件夹或推送，必须在 Windows 版桌面端通过本仓库的方案一（本地 Git）或方案二（自定义 GitHub MCP）补齐写入能力。
- **公开仓库（Public）不等于允许写入**：个人学习笔记和资料请始终保持 **私有（Private）**，切勿为了测试上传把私人仓库改成公开。
- **严禁把敏感凭证放进同步目录或聊天框**：不要存放 `.env`、`auth.json`、`*.pem`、`*.key`、API Key 或 GitHub Token；OAuth Client Secret 与 Token 仅在官方设置页填写，若不慎发在聊天框请立即去 GitHub 吊销（Revoke）。

---

## 致 AI Agent 的阅读提示（Interactive Agent Instructions）

> 如果用户直接将本仓库链接或本 `README.md` 发送给你，请严格遵守以下交互与省 Token 规则，并同步参阅 [AGENT_GUIDE.md](./AGENT_GUIDE.md) 与 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)：
> 1. **先讲人话交代利弊与推荐度，再问用户选择**：用通俗简洁的语言对比**方案一（★★★★★ 电脑主力、0 额度、全类型文件）**、**方案二（★★★★☆ 电脑对话管库、用 Gemini 额度、≤ 100 KB 纯文本）**、**方案三（★★★★★ 手机/云端关机可推、支持 `.zip` 与大批量、0 Antigravity 额度）**及**多套共存（★★★★★）**，并主动询问用户想用哪一种。
> 2. **承认人机边界，一步步手把手指导**：由于登录 GitHub、创建私有仓库、配置 `gh auth login`、新建 OAuth App、在 Gemini 桌面端点击「关联」等步骤必须由**用户亲手操作**，请明确告知用户**“打开哪个软件/网页 → 点哪个按钮 → 填什么 → 完成后回复我”**，**每次只带走 1 步**，严禁假装代劳或索要任何密钥。
> 3. **按需读取，禁止整仓通读**：用户选定方案前，不要一次性读取三份完整方案文档，且**默认跳过历史旧版 `docs/archive/plan1_local_git_agent_sync_1.md`**；选定后再按需读取对应正式主文档。
> 4. **最简人机接力**：能用 `gh` CLI 一行命令搞定的步骤（如 `gh secret set`、`gh workflow run`），优先直接给用户复制粘贴跑；涉及密钥文件时用本地管道 `Get-Content -Raw -LiteralPath "<json>" | gh secret set ...` 直传，**严禁要求用户把密钥发进聊天框**。
> 5. **写入远端前强制确认清单**：无论是 `git push` 还是 MCP 写入工具，必须先展示「新增 / 更新 / 跳过」清单与 Commit Message，经用户确认后再执行。
> 6. **方案三收尾提醒（先产出、后运行）**：每次把全部文件存进 Google Drive 的 `GitHub_Outbox/<仓库名>/` 后，必须主动提醒用户**现在再**打开手机 GitHub App 点「运行工作流」完成推送，并说明**点完确认即可直接关闭 App（不要点取消）**，附上 `https://github.com/<用户名>/<仓库名>/actions` 直达链接。
> 7. **设备端标签与双窗口分工**：用户开聊时若未说明 `【电脑端】` 或 `【手机端】`，且问题涉及本地路径或手机操作，请先用 1 句话确认设备端（手机端**严禁**给 `D:` / `G:` 盘路径）；长篇/大型项目建议引导用户拆分「创作窗口（只存文件 + 发交接卡）」与「推送窗口（只管同步与记忆）」，详情见 [AGENT_GUIDE.md](./AGENT_GUIDE.md) 第 2.5 节。

---

## 常见同步冲突自救（多方案共存 / Windows 大小写冲突）

如果同时使用本机 `sync.bat` 与 GitHub 网页端或方案二（MCP），拉取时偶尔可能出现类似提示：
`error: The following untracked working tree files would be overwritten by merge`

这**不是本地仓库或脚本损坏**，而是 Git 的正常防覆盖保护——常见于远端已新增文件（如 `AGENT_GUIDE.md`），而本地存在未纳入跟踪的同名或仅大小写不同的文件（如 `agent_guide.md`，Windows 不区分大小写）。按以下 3 步即可安全解决（更多实战排错详见 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)）：

1. **先备份**：把提示冲突的本地文件复制一份到仓库外目录，避免内容丢失。
2. **对齐远端**：移走本地冲突的未跟踪文件后，执行 `git pull --rebase --autostash origin main` 拉齐远端最新提交。
3. **按需覆写并推送**：若需保留本地修改，将备份内容写回对应已跟踪文件（保持与远端一致的大小写），再双击 `sync.bat` 正常推送；全程**切勿使用 `git push --force`**。
