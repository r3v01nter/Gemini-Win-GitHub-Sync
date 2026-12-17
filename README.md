# Gemini-Win-GitHub-Sync

[中文](./README.md) | [English](./README.en.md) | [新手胎教级操作手册](./STEP_BY_STEP_GUIDE.md) | [🤖 致 AI Agent 专用导读（AGENT_GUIDE.md）](./AGENT_GUIDE.md)

帮助 **Windows 10/11** 用户将本地文件夹安全同步到 **GitHub 仓库**（私有或公开均可），提供**「零额度本机脚本」**与**「Gemini 对话窗口直传」**两套可共存的免费开源方案，并内置**人类一看就懂、AI Agent 也能按步手把手带教**的双语指南与任务书。

---

## 为什么做这个仓库？

很多订阅用户在日常使用中会遇到一个很现实的额度分布问题：**Gemini App（桌面端/网页端）的额度非常充裕、经常用不完**，而 **Antigravity 等开发代理的额度反而紧张、容易耗尽**。

这个仓库的核心想法就是做**额度分流与合理利用**：把“本地文件夹 ↔ GitHub 仓库”的同步工作从高频开发代理额度中剥离出来——
- 要么利用 **Gemini 桌面端自身的充裕额度**，通过官方标准接口在对话窗口里直接整理并提交文本文件（**不消耗 Antigravity 额度**）；
- 要么只在首次初始化时用极少量额度搭好**本机一键 Git 脚本**，后续日常同步纯走本机 Git，做到 **0 AI 额度消耗**。

哪怕你不熟悉命令行或 Git 概念也没关系：你只需把本仓库链接发给你的 AI Agent，它会**先问你想怎么用，再像教练一样一步步告诉你在哪个软件里手动点哪里**（登录、创建 OAuth App、授权按钮等必须由人手操作，Agent 不会乱代劳或索要密钥）。

---

## 两套方案对比：作用、原理与日常怎么用

两套方案**完全免费、均支持私有仓库、且可以在同一台电脑上共存**（比如日常纯文本笔记用方案二，大批量资料和 PDF/图片用方案一）。

| 对比维度 | 方案一：本地 Git + 一键脚本 | 方案二：Gemini 桌面端 Task + GitHub MCP |
| :--- | :--- | :--- |
| **对应文档** | [plan1_local_git_agent_sync_2.md](./plan1_local_git_agent_sync_2.md) | [plan2_gemini_desktop_task_github_mcp_1.md](./plan2_gemini_desktop_task_github_mcp_1.md) |
| **核心作用** | 全类型文件（代码、Markdown、PDF、图片、压缩包等）长期增量备份与版本管理 | **在 Gemini 对话窗口里用自然语言直接上传、读库、建分支、提 PR、管 Issue** |
| **适用文件** | 所有常见文件类型（单文件 ≤ 100 MB，含 300+ 文件大批量） | ≤ 100 KB 的纯文本 / Markdown / 代码文件（单批建议 ≤ 15 个） |
| **实现原理** | 首次由 AI 代理完成环境检测、`.gitignore` 敏感拦截与脚本生成；后续纯走本机 Git | Windows 版 Gemini 桌面端 Task 连接本地文件夹 + GitHub 官方远程 MCP（`https://api.githubcopilot.com/mcp/`）+ OAuth App 授权 |
| **费用** | **免费**（Git / GitHub 私有仓库免费） | **免费**（Gemini Tasks 个人账号可用；GitHub 官方 MCP 免费，无需 Copilot 会员） |
| **日常额度消耗** | **0 AI 额度消耗**（纯本机执行） | 消耗 **Gemini App 额度**，**不消耗 Antigravity 额度** |
| **日常怎么用** | 在文件夹里**双击 `sync.bat`**，按回车即可自动推送 | 在新建的 Gemini 桌面端 Task 对话框里发自然语言指令即可 |

---

## 仓库文件地图（人类导航 & Agent 省 Token 索引）

为了避免 AI Agent 反复翻找目录浪费 Token，下表列出了仓库内每个文件的用途与读取时机：

| 文件路径 | 用途说明 | 谁需要读 / 何时读取 |
| :--- | :--- | :--- |
| [./README.md](./README.md) | 中文总览：项目初衷、双方案对比、极简上手与文件地图 | 人类必看；Agent 入口必读 |
| [./README.en.md](./README.en.md) | 英文总览（与中文版内容一一对应） | 英文用户阅读 |
| [./STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md) | **中文胎教级分步操作手册**：逐软件、逐按钮讲清人机分工（人类手动做哪步、Agent 做哪步） | **新手首选**；Agent 带教必读 |
| [./STEP_BY_STEP_GUIDE.en.md](./STEP_BY_STEP_GUIDE.en.md) | **英文胎教级分步操作手册**（与中文版 1:1 对应） | 英文新手；英文带教必读 |
| [./AGENT_GUIDE.md](./AGENT_GUIDE.md) | **AI Agent 专用导读**：省 Token 读取路由、人机带教协议、合规声明与强制安全红线 | **AI Agent 必读**（普通用户可跳过） |
| [./SETUP_LESSONS_AND_FAQ.md](./SETUP_LESSONS_AND_FAQ.md) | **实战避坑与 FAQ**：PowerShell 编码与方括号路径、子目录稀疏检出、OAuth 接入 GitHub MCP 实测修正与双方案防冲突 | 实操配置 MCP 或遇到报错时必看 |
| [./plan1_local_git_agent_sync_2.md](./plan1_local_git_agent_sync_2.md) | **方案一完整指南与任务书**：本地 Git 初始化、凭据校验与 `sync.bat` 零额度同步 | 仅在用户选择**方案一**时读取 |
| [./plan2_gemini_desktop_task_github_mcp_1.md](./plan2_gemini_desktop_task_github_mcp_1.md) | **方案二完整指南与任务书**：Windows Gemini Task + GitHub 官方 MCP 配置与上传 | 仅在用户选择**方案二**时读取 |

---

## 新手 3 步快速开始（不用自己敲命令）

1. **先选方案**：要同步全类型文件且追求日常 0 额度，选**方案一**；想直接在 Gemini 桌面端对话里边整理纯文本边提交，选**方案二**（也可以两套都配）。
2. **直接投喂给 AI Agent**：把本仓库地址或 [`STEP_BY_STEP_GUIDE.md`](./STEP_BY_STEP_GUIDE.md) 原样发给你的 AI Agent（方案一交给 Antigravity 等本地终端代理；方案二交给 Windows 版 Gemini 桌面端 Task 模式）。
3. **跟着一步步手动点 + 确认清单**：Agent 会明确告诉你**哪个动作需要你在 GitHub 网页或 Gemini 桌面端亲手点**，每次只走 1 步；等准备就绪后展示待上传清单，经你确认再安全提交。

---

## 动手前必看的 3 条避坑与安全前提

- **Gemini 内置 GitHub 集成目前仅支持只读**：网页版和手机版无法挂载本地文件夹或推送，必须在 Windows 版桌面端通过本仓库的方案一（本地 Git）或方案二（自定义 GitHub MCP）补齐写入能力。
- **公开仓库（Public）不等于允许写入**：个人学习笔记和资料请始终保持 **私有（Private）**，切勿为了测试上传把私人仓库改成公开。
- **严禁把敏感凭证放进同步目录或聊天框**：不要存放 `.env`、`auth.json`、`*.pem`、`*.key`、API Key 或 GitHub Token；OAuth Client Secret 与 Token 仅在官方设置页填写，若不慎发在聊天框请立即去 GitHub 吊销（Revoke）。

---

## 致 AI Agent 的阅读提示（Interactive Agent Instructions）

> 如果用户直接将本仓库链接或本 `README.md` 发送给你，请严格遵守以下交互与省 Token 规则，并同步参阅 [AGENT_GUIDE.md](./AGENT_GUIDE.md) 与 [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)：
> 1. **先讲人话问需求，禁止替用户拍板**：用通俗简洁的语言介绍**方案一（双击 `sync.bat` 零额度、全类型文件）**和**方案二（Windows 桌面端对话直传纯文本、消耗 Gemini 额度）**的日常用法，并**主动询问用户想用哪一种**（或两套共存）。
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
