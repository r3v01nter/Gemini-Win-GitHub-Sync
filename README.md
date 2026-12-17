# Gemini-Win-GitHub-Sync

[中文](./README.md) | [English](./README.en.md) | [新手胎教级操作手册](./STEP_BY_STEP_GUIDE.md) | [🤖 致 AI Agent 专用导读（AGENT_GUIDE.md）](./AGENT_GUIDE.md)

面向 **Windows 10/11** 用户的免费开源工具箱与 AI Agent 交互式指南，帮助你安全打通**「本地文件夹 ↔ GitHub 仓库」**（私有或公开均可），内置两套**相互独立、可同时共存**的方案，以及**人类一看就懂、AI Agent 也能按步手把手带教**的双语文档。

---

## 这个仓库能帮你实现什么？（核心作用）

配置完成后，你可以用非常省事的方式做到以下事情：

- **在云端对话窗口里用 Gemini 额度直接操控仓库**：在 Windows 版 Gemini 桌面端新建 Task 对话，让 AI 帮你读取/编辑本地文件并直接上传到 GitHub。
- **让 AI 自己帮你整理和维护仓库**：不只是传文件——你还可以直接让 Gemini 检查目录结构、修复失效的超链接、补齐中英文 README 和使用说明、规范命名、新建分支、提交 PR 或管理 Issue。
- **不占开发代理额度，做到零额度大批量备份**：遇到几百个文档、PDF、图片或代码压缩包时，改用本机一键脚本双击 `sync.bat` 同步，日常纯走本机 Git，**0 AI 额度消耗**。
- **新手零门槛落地**：仓库内附带「人机分工」的胎教级操作手册——你把仓库链接发给 AI Agent，它会先问你想怎么用，再一步步告诉你在哪个软件里手动点哪里，不会乱代劳或向你要密钥。

---

## 作者初衷（为什么要做这个仓库）

我日常使用订阅时经常遇到一个很现实的问题：**Gemini App（桌面端 / 网页端）的额度很充裕、平时根本用不完**，反而是 **Antigravity 这类开发代理的额度非常紧张、很容易耗尽**。

所以我做了这个仓库，核心目的就是**把“本地文件读写、上传 GitHub、整理仓库文档”这类高频杂活从昂贵的开发代理额度里拆出来**：
- 平时想边对话边整理文档、改 README、维护仓库，就用 **Gemini 桌面端自己的充裕额度**直接完成；
- 平时做全量备份、传大批量资料或二进制文件，就用**本机一键 Git 脚本**做到 **0 AI 额度消耗**。

同时把我实际配置过程中踩过的坑（PowerShell 中文编码、方括号路径、只同步子目录、Gemini 桌面端必须走 OAuth App 接入 GitHub MCP 等）全部写进文档，让后来者少走弯路。

---

## 两套方案的独立介绍与隔离边界

为了避免混淆，下面把**方案一**和**方案二**彻底拆开说明。它们走的是**完全不同的通道**，职责清晰、互不干扰。

### 方案一：本机 Git + 一键脚本（`sync.bat` / `sync.ps1`）

> **定位**：纯粹的**本机文件增量同步工具**，日常运行完全不经过 AI 对话。

- **对应文档**：[`plan1_local_git_agent_sync_2.md`](./plan1_local_git_agent_sync_2.md)
- **能做什么**：同步本地文件夹里的**所有类型文件**（代码、Markdown、PDF、Word、图片、压缩包，以及 **300+ 文件**等大批量内容；单文件 ≤ 100 MB）。支持通过 `git sparse-checkout` 只同步仓库下的某个子目录。
- **走哪条通道**：你电脑上的 **Git for Windows + GitHub CLI（`gh`）**，通过本机凭据直连 GitHub。
- **日常额度消耗**：**0 AI 额度**（仅首次初始化可用少量代理额度帮你生成脚本，也可以全程手动）。
- **日常怎么用**：打开本地文件夹，**双击 `sync.bat`** → 输入提交说明或直接回车即可。
- **明确不做什么**：不会自动帮你润色文章、整理目录、修链接、提 PR 或管 Issue；它只负责忠实、快速、安全地把文件推上去。

---

### 方案二：Windows 版 Gemini 桌面端 Task + GitHub 官方远程 MCP

> **定位**：**对话式 AI 仓库管家**，用自然语言让你在 Gemini 窗口里读写本地文件并直接操控 GitHub。

- **对应文档**：[`plan2_gemini_desktop_task_github_mcp_1.md`](./plan2_gemini_desktop_task_github_mcp_1.md)（真实 OAuth 配置步骤见 [`SETUP_LESSONS_AND_FAQ.md`](./SETUP_LESSONS_AND_FAQ.md)）
- **能做什么**：在 Windows 版 Gemini 桌面端对话窗里，读取你授权挂载的本地文件夹、把整理好的内容**直接提交到 GitHub**、读取远端仓库、**自己整理文档与修复链接**、创建分支、发起 PR、管理 Issue。
- **走哪条通道**：Windows 版 Gemini 桌面端（Task 模式）+ GitHub 官方远程 MCP（`https://api.githubcopilot.com/mcp/`，免费无需 Copilot 会员）+ **GitHub OAuth App 授权**（桌面端弹窗不支持直填 PAT）。
- **日常额度消耗**：消耗 **Gemini App 额度**，**不消耗 Antigravity 额度**。
- **日常怎么用**：在 Gemini 桌面端**新开一个 Task 对话窗**，连接本地文件夹，直接发自然语言指令即可。
- **明确不做什么**：**不适合**传 PDF、Word、图片、压缩包等二进制文件，也不适合单批大批量同步或 > 100 KB 的大文件；**不能**在网页版/手机版 Gemini 中使用。

---

### 两套方案如何隔离与共存？

| 隔离维度 | 方案一（本机脚本） | 方案二（Gemini MCP） |
| :--- | :--- | :--- |
| **运行位置** | 你电脑本地的 PowerShell / `sync.bat` | Windows 版 Gemini 桌面端 Task 对话窗 |
| **授权方式** | `gh auth login` + `gh auth setup-git` | GitHub OAuth App（Client ID + Secret，在 Gemini 设置页填） |
| **文件边界** | 全类型文件（单文件 ≤ 100 MB，含大批量） | 仅 ≤ 100 KB 纯文本 / Markdown / 代码 |
| **AI 额度** | **0 AI 额度** | **Gemini App 额度**（0 Antigravity 额度） |
| **是否可共存** | 可以！两套方案可同时指向同一个 GitHub 私有仓库。平时用方案二改文档/管仓库，用方案一做大批量/二进制全量备份，互不冲突。 | 可以！每次方案二推送后，下次双击 `sync.bat` 会自动先拉取远端新提交再推送本地改动。 |

---

## 仓库文件地图（人类导航 & Agent 省 Token 索引）

为了避免 AI Agent 反复翻找目录浪费 Token，下表列出了仓库内每个文件的用途与读取时机：

| 文件路径 | 用途说明 | 谁需要读 / 何时读取 |
| :--- | :--- | :--- |
| [./README.md](./README.md) | 中文总览：仓库作用、作者初衷、双方案独立边界与文件地图 | 人类必看；Agent 入口必读 |
| [./README.en.md](./README.en.md) | 英文总览（与中文版内容一一对应） | 英文用户阅读 |
| [./STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md) | **中文胎教级分步操作手册**：逐软件、逐按钮讲清人机分工（人类手动做哪步、Agent 做哪步） | **新手首选**；Agent 带教必读 |
| [./STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md) | **英文胎教级分步操作手册**（与中文版 1:1 对应） | 英文新手；英文带教必读 |
| [./AGENT_GUIDE.md](./AGENT_GUIDE.md) | **AI Agent 专用导读**：省 Token 读取路由、人机带教协议、合规声明与强制安全红线 | **AI Agent 必读**（普通用户可跳过） |
| [./SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md) | **实战避坑与 FAQ**：PowerShell 编码与方括号路径、子目录稀疏检出、OAuth 接入 GitHub MCP 实测修正与双方案防冲突 | 实操配置 MCP 或遇到报错时必看 |
| [./plan1_local_git_agent_sync_2.md](./plan1_local_git_agent_sync_2.md) | **方案一完整指南与任务书**：本地 Git 初始化、凭据校验与 `sync.bat` 零额度同步 | 仅在用户选择**方案一**时读取 |
| [./plan2_gemini_desktop_task_github_mcp_1.md](./plan2_gemini_desktop_task_github_mcp_1.md) | **方案二完整指南与任务书**：Windows Gemini Task + GitHub 官方 MCP 配置与上传 | 仅在用户选择**方案二**时读取 |

---

## 新手 3 步快速开始（不用自己敲命令）

1. **先选方案**：要同步全类型/大批量文件且日常 0 额度，选**方案一**；想在 Gemini 桌面端对话里读写纯文本、整理仓库，选**方案二**（也可以两套都配）。
2. **直接投喂给 AI Agent**：把本仓库地址或 [`STEP_BY_STEP_GUIDE.md`](./STEP_BY_STEP_GUIDE.md) 原样发给你的 AI Agent（方案一交给 Antigravity 等本地终端代理；方案二交给 Windows 版 Gemini 桌面端 Task 模式）。
3. **跟着一步步手动点 + 确认清单**：Agent 会明确告诉你**哪个动作需要你在 GitHub 网页或 Gemini 桌面端亲手点**，每次只走 1 步；准备就绪后展示待上传清单，经你确认再安全提交。

---

## 动手前必看的 3 条避坑与安全前提

- **Gemini 内置 GitHub 集成目前仅支持只读**：网页版和手机版无法挂载本地文件夹或推送，必须在 Windows 版桌面端通过本仓库的方案一（本地 Git）或方案二（自定义 GitHub MCP）补齐写入能力。
- **公开仓库（Public）不等于允许写入**：个人学习笔记和资料请始终保持 **私有（Private）**，切勿为了测试上传把私人仓库改成公开。
- **严禁把敏感凭证放进同步目录或聊天框**：不要存放 `.env`、`auth.json`、`*.pem`、`*.key`、API Key 或 GitHub Token；OAuth Client Secret 与 Token 仅在官方设置页填写，若不慎发在聊天框请立即去 GitHub 吊销（Revoke）。

---

## 致 AI Agent 的阅读提示（Interactive Agent Instructions）

> 如果用户直接将本仓库链接或本 `README.md` 发送给你，请严格遵守以下交互与省 Token 规则，并同步参阅 [AGENT_GUIDE.md](./AGENT_GUIDE.md) 与 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)：
> 1. **先讲人话问需求，禁止替用户拍板**：用通俗简洁的语言分别说明**方案一（双击 `sync.bat` 零额度、全类型文件）**和**方案二（Windows 桌面端对话直传纯文本、可整理仓库、消耗 Gemini 额度）**的边界与日常用法，并**主动询问用户想用哪一种**（或两套共存）。
> 2. **承认人机边界，一步步手把手指导**：由于登录 GitHub、创建私有仓库、配置 `gh auth login`、新建 OAuth App、在 Gemini 桌面端点击「关联」等步骤必须由**用户亲手操作**，请明确告知用户**“打开哪个软件/网页 → 点哪个按钮 → 填什么 → 完成后回复我”**，**每次只带走 1 步**，严禁假装代劳或索要任何密钥。
> 3. **按需读取，禁止整仓通读**：用户选定方案前，不要一次性读取两份完整方案文档；选定后再按需读取对应方案文档。
> 4. **写入远端前强制确认清单**：无论是 `git push` 还是 MCP 写入工具，必须先展示「新增 / 更新 / 跳过」清单与 Commit Message，经用户确认后再执行。

---

## 常见同步冲突自救（双方案共存 / Windows 大小写冲突）

如果同时使用本机 `sync.bat` 与 GitHub 网页端或方案二（MCP），拉取时偶尔可能出现类似提示：
`error: The following untracked working tree files would be overwritten by merge`

这**不是本地仓库或脚本损坏**，而是 Git 的正常防覆盖保护——常见于远端已新增文件（如 `AGENT_GUIDE.md`），而本地存在未纳入跟踪的同名或仅大小写不同的文件（如 `agent_guide.md`，Windows 不区分大小写）。按以下 3 步即可安全解决（更多实战排错详见 [SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md)）：

1. **先备份**：把提示冲突的本地文件复制一份到仓库外目录，避免内容丢失。
2. **对齐远端**：移走本地冲突的未跟踪文件后，执行 `git pull --rebase --autostash origin main` 拉齐远端最新提交。
3. **按需覆写并推送**：若需保留本地修改，将备份内容写回对应已跟踪文件（保持与远端一致的大小写），再双击 `sync.bat` 正常推送；全程**切勿使用 `git push --force`**。
