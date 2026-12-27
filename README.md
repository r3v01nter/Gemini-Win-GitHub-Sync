# Gemini-Win-GitHub-Sync

[中文](./README.md) | [English](./README.en.md) | [新手胎教级操作手册](./STEP_BY_STEP_GUIDE.md) | [🤖 致 AI Agent 专用导读（AGENT_GUIDE.md）](./AGENT_GUIDE.md)

面向 **Windows 10/11 与手机端**用户的免费开源跨设备资料同步工具箱（虽然沿用历史仓库名 `Gemini-Win-GitHub-Sync`，但**不装 Gemini 也能单独使用方案一或方案三**）。帮助你安全打通**「本地文件夹 / Google 云端硬盘 ↔ GitHub 仓库」**（私有或公开均可），内置三套**相互独立、可按需共存**的方案与 AI Agent 选择题向导。

---

## 这个仓库能帮你实现什么？（核心作用）

配置完成后，你可以用非常省事的方式做到以下事情：

- **不占开发代理额度，做到零额度大批量备份**：遇到几百个文档、PDF、图片或代码压缩包时，改用本机一键脚本双击 `sync.bat` 同步，日常纯走本机 Git，**0 AI 额度消耗**；支持 `-DryRun` 预检、自动识别当前分支、常驻 `git cat-file --batch` 快速扫描。
- **电脑关机也能用手机推送（可复用工作流 `workflow_call`）**：通过 Google Drive 中转 + GitHub Actions 可复用工作流（`v1.0.0`），多仓库只需放 ~30 行调用壳并锁定完整 SHA；支持 `push_mode: pr`（开分支提 PR，兼容分支保护）。
- **按需对话式整理文档（实验性，可选）**：在部分 Windows Gemini 桌面端环境下可通过 Task 模式 + GitHub OAuth MCP 整理小体量纯文本与 PR/Issue；官方自定义 MCP 文档目前主要列 Web/Mobile，不可复现时请直接用方案一或方案三。
- **新手零门槛落地**：仓库内附带「人机分工」的胎教级操作手册——你把仓库链接发给 AI Agent，它会先问你想怎么用、讲清利弊与推荐度，再一步步告诉你在哪个软件里手动点哪里，不会乱代劳或向你要密钥。

---

## 设计目标

本工具箱旨在将**「本地文件同步、云端文档整理与仓库维护」**分层解耦，避免把高频备份或文档杂活都堆给高成本开发代理：
- **零额度日常备份**：大批量资料与二进制文件优先走本机一键 Git 脚本（方案一）或 Google Drive 云端中转（方案三）；
- **按需对话式维护**：小体量纯文本、README 润色与 PR/Issue 管理可按环境选择桌面端 AI + GitHub MCP（方案二，实验性）；
- **可复现与防误操作**：集中沉淀 PowerShell 5.1 中文编码、`[ ]` 方括号路径、删除确认、密钥拦截与排查案例库，减少新手反复踩坑。

---

## 30 秒速选：按「设备端」一看就懂（新手推荐度）

- **【电脑端】日常最稳、最简单（主力）** → **方案一**：文件放本地文件夹 → 双击 `sync.bat` 回车（首次 **中** / 日常 **极低**，**0 AI 额度**）。
- **【电脑端】想边聊边整理文档 / 修链接 / 管 PR 与 Issue（辅助 · 实验性）** → **方案二**：Windows 版 Gemini 桌面端 Task 模式 + GitHub OAuth MCP（受客户端版本与地区影响；官方自定义 MCP 帮助页目前主要列 Web/Mobile）。
- **【手机端】出门在外 / 电脑彻底关机推大批量或 `.zip`（主力）** → **方案三**：文件存进 Google Drive `GitHub_Outbox/<仓库名>/` → **等 AI 全部存完后** → 手机 GitHub App 点「运行工作流」（首次 **高**，配一次服务账号 / 日常 **极低**，点完即可直接关 App）。
- **长期主力推荐**：三套方案**按需共存**，日常开聊顺手带一句 **`【电脑端】`** 或 **`【手机端】`**，AI 就不会给错步骤！

> **一键复制开场白（发给任何 AI 最稳）**：
> ```text
> 请先阅读 https://github.com/r3v01nter/Gemini-Win-GitHub-Sync 的 AGENT_GUIDE.md；先别输出长篇报告或命令，按里面的「选择题向导协议」一步步出选择题带我选，并且每题都带“大白话解释”选项。
> ```

> **找对你的 AI 搭档（避免走错窗口）**：
> - **方案一首次搭建**：发给**具备本机终端权限的 AI 代理**（如 Antigravity）可直接帮你生成脚本；若发给普通网页版 AI，它只能充当教练口头一步步指导你手动建文件。
> - **方案二日常使用**：必须在 **Windows 版 Gemini 桌面端（Task 模式）** 中操作，网页版与手机版无法挂载本地文件夹。

---

## 三套方案的独立介绍与隔离边界

为了避免混淆，下面把**方案一**、**方案二**和**方案三**彻底拆开说明。它们走的是**完全不同的通道**，职责清晰、互不干扰。

### 方案一：本机 Git + 一键脚本（`sync.bat` / `sync.ps1`）

> **定位**：纯粹的**本机文件增量同步工具**，日常运行完全不经过 AI 对话。  
> **新手推荐度**：首次配置 **中** ｜ 日常使用 **极低**（最稳、几乎不挑环境、日常 0 AI 额度）

- **对应文档**：[`docs/plans/plan1_local_git_agent_sync_2.md`](./docs/plans/plan1_local_git_agent_sync_2.md)
- **能做什么**：同步本地文件夹里的**常见文件类型**（代码、Markdown、PDF、Word、图片、压缩包，以及 **300+ 文件**等大批量内容；受 GitHub 100 MB 硬限及脚本 95 MB 拦截约束）。自动识别当前 Git 分支（支持 `-Branch` 覆盖），内置 `-DryRun` 变更预检汇总、常驻单进程 `git cat-file --batch` 扫描（≤ 4 MB 内存直扫）、PS 5.1 高速分块扫描、高精度敏感文件名规则（不再误杀 `token_budget.md` / `Secret_Realm.md`）与防单 `\x00` 绕过扫描。支持通过 `git sparse-checkout` 只同步仓库下的某个子目录。
- **走哪条通道**：你电脑上的 **Git for Windows + GitHub CLI（`gh`）**，通过本机凭据直连 GitHub。
- **日常额度消耗**：**0 AI 额度**（仅首次初始化可用少量代理额度帮你生成脚本，也可以全程手动）。
- **日常怎么用**：打开本地文件夹，**双击 `sync.bat`** → 输入提交说明或直接回车即可。
- **主要利弊**：
  - ✅ 优点：不挑文件类型、支持大批量同步、0 AI 额度、配置一次长期省心。
  - ⚠️ 局限：**不会**自动帮你润色文章、整理目录、修链接、提 PR 或管 Issue；**本地删除文件也会同步删除远端对应文件**（新版 `sync.ps1` 已默认增加删除清单预警，须手动输入 `Y` 才继续）。

---

### 方案二：Windows 版 Gemini 桌面端 Task + GitHub 官方远程 MCP

> **定位**：**对话式 AI 仓库管家（实验性）**，用自然语言让你在 Gemini 窗口里读写本地文件并直接操控 GitHub。  
> **官方边界拆解（截至 2026 年 12 月）**：
> - **Windows 本地文件夹能力**：Google 官方已明确支持（Windows 10/11 18+ 个人账号，排除 EEA/英国/瑞士/尼日利亚与 Workspace）。
> - **桌面端自定义 MCP 接入能力**：目前缺少第三方可复现的版本号与脱敏实测截图证据，且 Google 官方自定义 MCP 帮助页（`support.google.com/gemini/answer/17209137`）仍标注网页版与手机版，**官方文档尚未明确覆盖桌面端**。无法复现时请改用**方案一或方案三**。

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
> **新手推荐度**：首次配置 **高** ｜ 日常使用 **极低**（已端到端实测跑通，日常 0 AI 额度）

- **对应文档与模板**：[`docs/plans/plan3_gdrive_dual_sync_guide.md`](./docs/plans/plan3_gdrive_dual_sync_guide.md)、[`.github/workflows/sync-from-gdrive-reusable.yml`](./.github/workflows/sync-from-gdrive-reusable.yml)（**`workflow_call` 单一真源**）、[`.github/workflows/sync-from-gdrive.yml`](./.github/workflows/sync-from-gdrive.yml)（薄调用壳）、[`scripts/sync_gdrive_bridge_example.ps1`](./scripts/sync_gdrive_bridge_example.ps1)、[`scripts/gdrive_outbox_archive_helper.gs`](./scripts/gdrive_outbox_archive_helper.gs)（可选云盘自动归档脚本）
- **工作流关键参数速查**（完整说明与排障见方案三文档）：
  - **Inputs**：`target_subdir`（默认兜底 `inbox/gdrive`，已修复纯空格回退；填 `.` / `ROOT` 才允许根目录）、`unzip_archives`（默认 `true`）、`export_google_docs`（默认 `false`）、`push_mode`（`direct` 默认直推 / `pr` 新建分支并开 PR，兼容分支保护）、`commit_message`（可选）、`debug_listing`（默认 `false`）、`skip_nested_zips`（默认 `false` 拦截嵌套包；`true` 跳过并告警）、`mirror_delete`（默认 `false`，仅非根目录、未设 `max_age` 且非空拉取时可用）、`confirm_mirror_delete`（**两阶段快照确认**：留空/`PREVIEW` 仅 dry-run，**公开仓默认脱敏不列出待删文件名**，私有仓或 `debug_listing=true` 才展示；填 `DELETE:<数量>:<16位SHA256>` 且完全匹配才删除）、`max_age`（可选，如 `24h` / `7d`，加速大中转目录）；另提供仅调用方 YAML 可传入的 `exempt_github_token_sha256`（精确 SHA256 豁免已核验合成测试夹具，不暴露在手动按钮中）。
  - **下载上限、归档提醒与密钥作用域**：拉取前与拉取后**双重校验** **`5,000` 个文件 / `1 GiB`**（堵住 Google Docs 导出体积盲区），达 **`3,000` / `600 MiB`** 主动告警；密钥仅注入校验与下载两个 step，临时 `GH_TOKEN` 仅注入开 PR step。
  - **Variable / Secrets**：`TARGET_SUBDIR`（仓库默认目录）、`GDRIVE_SA_JSON`、`GDRIVE_FOLDER_ID`。
  - **默认语义**：**不删除**远端已有文件；多仓库统一通过 `workflow_call` 锁定本仓完整 commit SHA 复用，无需复制粘贴 600+ 行 YAML；因 SA 保持只读，Actions 不会清理云盘旧文件，需要自动归档可按需粘贴 [`scripts/gdrive_outbox_archive_helper.gs`](./scripts/gdrive_outbox_archive_helper.gs) 到 Google Apps Script。
- **能做什么**：Gemini 只管把成品（散文件、文件夹或 `.zip` 压缩包）存进 Google Drive 的 `GitHub_Outbox/<仓库名>/`；之后无论电脑是否开机，都能在**手机 GitHub App / 浏览器点 `Run workflow`** 由 GitHub Actions + `rclone` 自动拉取（可安全解压 `.zip`、防路径穿越/敏感文件/大小写撞名）并原生 `git push`；电脑开机时也可用本机 `robocopy` 桥接脚本单向增量同步到本地独立 Git 仓库。
- **日常额度消耗**：**0 Antigravity 额度**（公开仓标准运行器免费不计额；私有仓按 GitHub 月度金额池计费——截至 2026 年底 Free 为 \$12/月、Pro 为 \$18/月，标准 2 核 Linux \$0.006/分钟折合约 2,000 / 3,000 分钟，Windows/macOS 费率更高）。
- **日常交互时序（重要）**：**先让 Gemini 全部做完并存进云盘 → AI 提醒你 → 你再打开手机 GitHub App 点「运行工作流」→ 点完确认直接关 App**（切勿提前运行或误点取消）。
- **关键避坑**：**严禁把 `.git` 目录直接放进 `G:` 盘**；Google Drive 桌面版缓存建议迁到机械盘/大空间盘以防占满 C 盘，并确保把中转文件夹共享给 **Service Account 邮箱**（不是你自己的 Gmail 地址）。

---

### 三套方案如何隔离与共存？（作用 · 弊端 · 使用场景）

| 维度 | 方案一（本机脚本） | 方案二（Gemini MCP） | 方案三（Google Drive 双通道） |
| :--- | :--- | :--- | :--- |
| **首次配置难度** | **中**（装 Git/`gh` + 初始化一次） | **中**（需配一次 GitHub OAuth App） | **高**（需建 GCP 服务账号 + 共享目录 + Secrets） |
| **日常使用难度** | **极低**（双击 `sync.bat`） | **低**（聊天发一句话） | **极低**（手机点一下「运行工作流」） |
| **核心作用** | 本机常见文件一键增量同步 | 对话式 AI 仓库管家（改文档、管 PR/Issue） | 电脑关机也能用手机触发的云端中转大批量推送 |
| **主要优势** | 最稳、0 AI 额度、支持常见资料与 300+ 文件 | 免敲命令、边聊边整理并维护仓库、用 Gemini 额度 | 不受 MCP 100 文件/小文件限制、支持 `.zip` 自动解压 |
| **弊端 / 文件限制** | 需电脑开机；受 GitHub 100 MB 硬限（95 MB 拦截）；不会自动整理文档 | 仅限 ≤ 100 KB 纯文本；桌面端连本地易断线/授权中断 | 单向同步（不自动删远端旧文件）；单文件 ≤ 95 MB |
| **最适合场景** | 电脑本地大量文档、代码、PDF/图片长期备份 | 平时想在聊天框润色文档、修链接、管分支/Issue | 手机端/外出办公、经常把成品或 `.zip` 存入 Google Drive 后推送 |
| **运行位置** | 本地 PowerShell / `sync.bat` | Windows 版 Gemini 桌面端 Task 对话窗 | GitHub Actions 云端（或本机 `robocopy` 桥接） |
| **授权方式** | `gh auth login` + `gh auth setup-git` | GitHub OAuth App（Client ID + Secret） | Google Service Account JSON + 单个共享文件夹 |
| **AI 额度** | **0 AI 额度** | **Gemini App 额度**（0 Antigravity 额度） | **0 Antigravity 额度** |
| **是否可共存** | 可以；按「先拉后推」并保持大小写一致可大幅降低冲突（并发修改同一文件仍可能需手动合并）。 | 同左 | 同左 |

---

## 仓库目录结构（已按用途归类）

```text
Gemini-Win-GitHub-Sync/
├── .gitattributes                      # 统一 LF/CRLF 行尾规范
├── .github/
│   ├── dependabot.yml                  # Actions 依赖月度自动检查
│   └── workflows/
│       ├── repo-check.yml              # 仓库自检（链接/BOM/密钥/YAML/pwsh/护栏测试）
│       ├── sync-from-gdrive-reusable.yml # 方案三 workflow_call 可复用核心工作流（单一真源）
│       └── sync-from-gdrive.yml        # 方案三手动触发薄调用壳（含 push_mode: direct/pr）
├── LICENSE                             # MIT 开源协议
├── SECURITY.md                         # 安全政策（报告方式、吊销流程与已知漏洞排除说明）
├── README.md / README.en.md            # 中英文总览、作用/弊端/场景对比与入口
├── STEP_BY_STEP_GUIDE.md / .en.md      # 中英文三方案胎教级操作手册（最简人机接力版）
├── AGENT_GUIDE.md                      # AI Agent 专用导读（省 Token 路由、向导协议与红线）
├── SETUP_LESSONS_AND_FAQ.md / .en.md   # 中英文实战避坑大全（BOM/方括号/OAuth/大小写冲突）
├── sync.bat / sync.ps1                 # 方案一根目录双击一键同步脚本
├── docs/
│   ├── assets/                         # 脱敏 SVG 示意图（无真实邮箱/密钥）
│   │   ├── plan1_git_gh_sync_flow.svg
│   │   └── plan3_gdrive_share_diagram.svg
│   ├── troubleshooting/                # AI 省 Token 报错素材库（总索引中英文 + 4 类中文独立案例卡，共 47 条）
│   │   ├── ERROR_INDEX.md / .en.md
│   │   └── cases/                      # 仅中文：按类拆分的独立案例卡（PS/Git、MCP、GDrive/Actions、安全/CI）
│   ├── plans/                          # 三套正式方案主文档（均含 .md 与 .en.md）
│   │   ├── plan1_local_git_agent_sync_2.md / .en.md
│   │   ├── plan2_gemini_desktop_task_github_mcp_1.md / .en.md
│   │   └── plan3_gdrive_dual_sync_guide.md / .en.md
│   └── archive/                        # 历史旧版归档（默认跳过）
│       └── plan1_local_git_agent_sync_1.md
└── scripts/
    ├── gdrive_outbox_archive_helper.gs # 可选：Google Apps Script 自动归档云盘旧文件（保持 SA 只读）
    └── sync_gdrive_bridge_example.ps1  # 方案三本机 G: 盘 → 本地仓库 robocopy 桥接示例
```

---

## 仓库文件地图（人类导航 & Agent 省 Token 索引）

为了避免 AI Agent 反复翻找目录浪费 Token，下表列出了仓库内每个文件的用途与读取时机：

| 文件路径 | 用途说明 | 谁需要读 / 何时读取 |
| :--- | :--- | :--- |
| [./README.md](./README.md) | 中文总览：仓库作用、设计目标、速选指南、三方案独立边界与文件地图 | 人类必看；Agent 入口必读 |
| [./README.en.md](./README.en.md) | 英文总览（与中文版内容一一对应） | 英文用户阅读 |
| [./STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md) | **中文胎教级分步操作手册**：逐软件、逐按钮讲清人机分工（人类手动做哪步、Agent 做哪步） | **新手首选**；Agent 带教必读 |
| [./STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md) | **英文胎教级分步操作手册**（与中文版 1:1 对应） | 英文新手；英文带教必读 |
| [./AGENT_GUIDE.md](./AGENT_GUIDE.md) | **AI Agent 专用导读**：省 Token 读取路由、推荐度话术、人机带教协议与安全红线 | **AI Agent 必读**（普通用户可跳过） |
| [./SECURITY.md](./SECURITY.md) | **安全政策**：密钥泄露吊销流程、问题报告渠道与 `mcp-server-git` 漏洞排除说明 | 安全审查 / 发现疑似泄露时查看 |
| [./SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md) / [.en.md](./SETUP_LESSONS_AND_FAQ.en.md) | **实战避坑与 FAQ（中英文）**：PowerShell 编码与方括号路径、子目录稀疏检出、OAuth 接入 GitHub MCP、方案三 Service Account 排错与多方案防冲突 | 需要完整背景原理时查看 |
| [./docs/troubleshooting/ERROR_INDEX.md](./docs/troubleshooting/ERROR_INDEX.md) / [.en.md](./docs/troubleshooting/ERROR_INDEX.en.md) | **报错速查素材库（中英文，AI 省 Token 专用）**：按「报错关键词 → 根因 → 一步修复」汇总三方案全部高频报错 | **遇到报错首选**（Agent 精准 `grep` 省 Token） |
| [./docs/plans/plan1_local_git_agent_sync_2.md](./docs/plans/plan1_local_git_agent_sync_2.md) / [.en.md](./docs/plans/plan1_local_git_agent_sync_2.en.md) | **方案一正式主文档与任务书（中英文）**：本地 Git 初始化、凭据校验与 `sync.bat` 零额度同步 | 仅在用户选择**方案一**时读取 |
| [./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.md) / [.en.md](./docs/plans/plan2_gemini_desktop_task_github_mcp_1.en.md) | **方案二正式主文档与任务书（中英文）**：Windows Gemini Task + GitHub 官方 MCP（OAuth）配置与上传 | 仅在用户选择**方案二**时读取 |
| [./docs/plans/plan3_gdrive_dual_sync_guide.md](./docs/plans/plan3_gdrive_dual_sync_guide.md) / [.en.md](./docs/plans/plan3_gdrive_dual_sync_guide.en.md) | **方案三正式主文档（中英文）**：Google Drive 中转 + GitHub Actions / 本机 `robocopy` 双通道配置与避坑指南 | 仅在用户选择**方案三**（手机/云端直推）时读取 |
| [./.github/workflows/sync-from-gdrive-reusable.yml](./.github/workflows/sync-from-gdrive-reusable.yml) | **方案三可复用核心工作流（`workflow_call`）**：单一真源（拉取前后双限额、高精度规则、防单 `\x00` 绕过、`push_mode: pr`、公开仓 Preview 脱敏） | 多仓统一锁定 SHA 调用 |
| [./.github/workflows/sync-from-gdrive.yml](./.github/workflows/sync-from-gdrive.yml) | **方案三手动触发薄调用壳**：暴露 `workflow_dispatch` 按钮并调用复用核心 | 启用云端直推时放入目标仓库 |
| [./scripts/gdrive_outbox_archive_helper.gs](./scripts/gdrive_outbox_archive_helper.gs) | **可选 Google Apps Script 归档脚本**：定时将旧中转文件移至 `GitHub_Outbox_Archive/`（不赋权给 Actions） | 云盘文件增多时按需启用 |
| [./scripts/sync_gdrive_bridge_example.ps1](./scripts/sync_gdrive_bridge_example.ps1) | **方案三本机桥接脚本示例**：PowerShell 5.1 兼容的 `G:` 盘 → 本地仓库 `robocopy` 单向增量拷贝（UTF-8 BOM） | 需要本机桥接 `G:` 盘时参考 |
| [./.github/workflows/repo-check.yml](./.github/workflows/repo-check.yml) | **仓库自检 CI**：Ubuntu + Windows PS 5.1 双环境校验链接、BOM、密钥、YAML、`bash -n`、SVG、删除预警与护栏测试 | 自动运行 / 排查 CI 时查看 |
| [./.github/dependabot.yml](./.github/dependabot.yml) | **Dependabot 配置**：每月检查 GitHub Actions 依赖更新 | 维护依赖时查看 |
| [./.gitattributes](./.gitattributes) / [./.gitignore](./.gitignore) / [./LICENSE](./LICENSE) | **基础仓库配置与协议**：统一 LF/CRLF 行尾、精准忽略敏感凭据/缓存、MIT 开源协议 | 初始化新仓库时参考 |
| [./sync.bat](./sync.bat) / [./sync.ps1](./sync.ps1) | **方案一本机同步脚本**：双击入口与 UTF-8 BOM 安全同步脚本（含密钥扫描、大小写检查与删除 `Y` 确认） | 使用方案一时直接复用 |
| [./docs/assets/plan1_git_gh_sync_flow.svg](./docs/assets/plan1_git_gh_sync_flow.svg) / [plan3](./docs/assets/plan3_gdrive_share_diagram.svg) | **脱敏 SVG 示意图**：方案一分工简图与方案三子文件夹 ID / 服务账号共享避坑图 | 新手入门 / 录教程参考 |
| [./docs/troubleshooting/cases/powershell_and_git_windows.md](./docs/troubleshooting/cases/powershell_and_git_windows.md) | **案例卡 01（仅中文）**：PowerShell 5.1 与本地 Git（16 条） | 总索引 `E-PS-*`/`E-GIT-*` 按需跳转 |
| [./docs/troubleshooting/cases/gemini_mcp_oauth.md](./docs/troubleshooting/cases/gemini_mcp_oauth.md) | **案例卡 02（仅中文）**：Gemini 桌面端 Task + GitHub OAuth MCP（6 条） | 总索引 `E-MCP-*` 按需跳转 |
| [./docs/troubleshooting/cases/gdrive_and_github_actions.md](./docs/troubleshooting/cases/gdrive_and_github_actions.md) | **案例卡 03（仅中文）**：Google Drive 与 GitHub Actions（15 条） | 总索引 `E-GD-*`/`E-GA-*` 按需跳转 |
| [./docs/troubleshooting/cases/security_guardrails_and_ci.md](./docs/troubleshooting/cases/security_guardrails_and_ci.md) | **案例卡 04（仅中文）**：安全护栏、CI 自检与工具链（10 条） | 总索引 `E-SEC-*`/`E-CI-*` 按需跳转 |
| [./docs/archive/plan1_local_git_agent_sync_1.md](./docs/archive/plan1_local_git_agent_sync_1.md) | *(历史旧版归档)* 方案一早期草稿，已被 `_2.md` 取代 | **默认跳过**，请勿作为执行入口 |

---

## 新手 3 步快速开始（不用自己敲命令）

1. **先选方案**：看上方「30 秒速选」，按你的设备端（`【电脑端】` / `【手机端】`）与文件类型挑方案一、二、三或按需共存。
2. **发给对应的 AI Agent**：把本仓库地址或 [`STEP_BY_STEP_GUIDE.md`](./STEP_BY_STEP_GUIDE.md) 原样发给你的 AI Agent（方案一首次搭建交给 Antigravity 等本地终端代理；方案二交给 Windows 版 Gemini 桌面端 Task 模式）。
3. **跟着一步步手动点 + 确认清单**：Agent 会先讲清利弊和推荐度，再明确告诉你**哪个动作需要你在 GitHub 网页或 Gemini 桌面端亲手点**（每次只走 1 步）；准备就绪后展示待上传清单，经你确认再安全提交。

---

## 脱敏示意图（速看易踩坑点）

- **方案一原理简图（`Git`、`gh` 与 `sync.bat` 的分工）**：
  ![方案一 Git、gh 与 sync.bat 关系示意图](./docs/assets/plan1_git_gh_sync_flow.svg)
- **方案三两个最高频踩坑点（复制子文件夹 ID + 共享给服务账号邮箱）**：
  ![方案三 Google Drive 子文件夹 ID 与服务账号共享脱敏示意图](./docs/assets/plan3_gdrive_share_diagram.svg)

---

## 动手前必看的 4 条避坑与安全前提

- **Gemini 内置 GitHub 集成目前仅支持只读**：网页版和手机版无法挂载本地文件夹或推送，必须在 Windows 版桌面端通过本仓库的方案一（本地 Git）或方案二（自定义 GitHub MCP）补齐写入能力。
- **公开仓库（Public）不等于允许写入**：个人学习笔记和资料请始终保持 **私有（Private）**，切勿为了测试上传把私人仓库改成公开。
- **严禁把敏感凭证或隐私文件放进同步目录或聊天框**：密钥扫描拦不住身份证、账单、个人隐私照片，这类文件请自行判断不要上传；**`Client Secret`、PAT、JSON 密钥与密码页面绝对不要截图发给 AI**（只截无密钥的设置入口/文件夹列表即可）。若密钥不慎泄露，请立即去 GitHub 吊销（Revoke）。
- **私有仓库（Private）≠ 绝对无风险**：仓库协作者以及你本人授权过的 OAuth/GitHub 应用仍可访问内容，请定期检查授权列表。

---

## 致 AI Agent 的阅读提示（Interactive Wizard Instructions）

> 如果用户直接将本仓库链接或本 `README.md` 发送给你，**严禁一上来输出长篇报告或几十条命令**！请严格遵循 [AGENT_GUIDE.md](./AGENT_GUIDE.md) 的 **「选择题向导协议」**：
> 1. **先自检能力 + 一句话安全回报（≤ 4 行）**：明确自己是否有本机终端/GitHub 权限（普通聊天 AI 不得假装代劳），并确认三套方案均只使用官方合法接口、支持私有仓库。
> 2. **出 3 道极简选择题**（支持按钮则出按钮，否则用 `1 / 2 / 3` 编号；**每道题末尾都必须带一个「用大白话解释这一步的原理/影响」选项**，用户点了就先用 2–4 句讲明白再让其重选）：
>    - ① 是否需要先了解运行逻辑？（是 / 否 / 大白话解释）
>    - ② 是否由 AI 全程引导/代理推进？（是 / 否 / 大白话解释）
>    - ③ 选择方案：`1` 本机脚本（首次 **中** / 日常 **极低**） / `2` Gemini OAuth MCP（首次 **中** / 日常 **低**） / `3` Google Drive 云端直推（首次 **高** / 日常 **极低**） / `4` 多套共存 / `5` 大白话解释原理与区别。
> 3. **AI 先干完能干的 → 再交给人手收尾**：有权限的 Agent 先一次性完成预检、脚本/Workflow 生成与校验，最后只集中给出必须用户亲手做的几步（优先给一行 `gh` 命令，密钥走本地管道 `Get-Content -Raw -LiteralPath "<json>" | gh secret set ...`）。
> 4. **按需读取 + 上传前确认 + 方案三时序**：默认跳过 `docs/archive/`；写入前必须先展示「新增 / 更新 / 跳过」清单等用户确认；方案三必须**全部存完后再提醒点「运行工作流」（点完即关 App，勿点取消）**。

---

## 常见同步冲突自救（多方案共存 / Windows 大小写冲突）

如果同时使用本机 `sync.bat` 与 GitHub 网页端或方案二（MCP），拉取时偶尔可能出现类似提示：
`error: The following untracked working tree files would be overwritten by merge`

这**不是本地仓库或脚本损坏**，而是 Git 的正常防覆盖保护——常见于远端已新增文件（如 `AGENT_GUIDE.md`），而本地存在未纳入跟踪的同名或仅大小写不同的文件（如 `agent_guide.md`，Windows 不区分大小写）。按以下 3 步即可安全解决（更多实战排错详见 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)）：

1. **先备份**：把提示冲突的本地文件复制一份到仓库外目录，避免内容丢失。
2. **对齐远端**：移走本地冲突的未跟踪文件后，执行 `git pull --rebase --autostash origin main` 拉齐远端最新提交。
3. **按需覆写并推送**：若需保留本地修改，将备份内容写回对应已跟踪文件（保持与远端一致的大小写），再双击 `sync.bat` 正常推送；全程**切勿使用 `git push --force`**。
