# Gemini-Win-GitHub-Sync

[中文](README.md) | [English](README.en.md)  
[🤖 给 AI Agent 的专用导读与合规说明（AGENT_GUIDE.md）](AGENT_GUIDE.md)

## 项目定位

在 Windows 上安全连接本地文件夹与 GitHub，把日常文件同步从高频开发代理额度中分流出去：使用 Gemini 桌面端 Task + GitHub 官方 MCP 完成文本整理与上传，或只在首次初始化时借助 AI 配好本地 Git 脚本，之后日常同步不消耗 AI 额度。

## 为什么做这个仓库

一些订阅用户的 Gemini App 额度相对充裕，而 Antigravity 等开发代理的额度更容易成为日常工作瓶颈。本仓库提供两套 Windows 工作流，把普通文件整理、备份和上传从开发代理的高频额度中剥离：

- **方案一：本地 Git 零额度脚本。** 首次由 AI Agent 协助检查环境、初始化仓库并生成同步脚本；之后运行本机 sync.bat / sync.ps1，由 Git 完成增量提交与推送，日常同步为 **0 AI 额度消耗**。
- **方案二：Gemini 桌面端 Task + GitHub 官方 MCP。** 在 Windows Gemini 桌面端 Task 模式中连接指定本地文件夹，通过 GitHub 官方远程 MCP 写入目标仓库；日常任务消耗 Gemini App 额度，**不消耗 Antigravity 额度**。

普通用户不必先学会命令行：把仓库链接或对应方案文档原样交给自己的 AI Agent，让 Agent 按文档的交互式启动规则询问必要参数、展示操作清单，再由用户确认执行。

## 两套方案对比

| 对比项 | 方案一：本地 Git 零额度脚本 | 方案二：Gemini Task + GitHub MCP |
|---|---|---|
| 主要用途 | 本地文件夹与 GitHub 的常规同步、备份 | 让 Gemini 在本地授权文件夹中整理并上传文本内容 |
| 费用 | Git / GitHub 基础工具与个人仓库可免费使用；以各自服务规则为准 | GitHub MCP 服务可用；Gemini 使用量按账号计划与功能额度为准 |
| 首次搭建额度 | 需要少量 AI 辅助（可由开发代理完成） | 需要配置 Gemini 桌面端与 GitHub MCP；可按文档自行设置 |
| 日常额度 | **0 AI 额度**，本机 Git 执行 | 消耗 **Gemini App** 任务额度；不消耗 Antigravity 额度 |
| 文件适用范围 | 适合多类型文件及较大批量；仍受 GitHub 单文件大小、仓库容量及 Git 适用性限制 | 主要面向纯文本；方案任务书建议单文件 ≤ 100 KB、单批 ≤ 15 个文件 |
| 推荐场景 | 长期备份、全目录同步、代码/文档/图片/PDF 等多类型文件 | 少量 Markdown、TXT、JSON、CSV、代码等文本文件的智能整理与提交 |

> 选择建议：需要多类型文件、批量同步或长期日常备份，优先方案一；只处理小体积纯文本，并希望直接在 Gemini 桌面端完成整理和上传，选择方案二。

## 仓库文件地图

以下路径已按当前仓库默认分支的实际文件清单核对。路径为仓库相对路径，文件名区分大小写。

| 文件路径 | 用途说明 | 谁需要读 / 何时读取 |
|---|---|---|
| [AGENT_GUIDE.md](AGENT_GUIDE.md) | AI Agent 的快速路由、省 Token 读取策略、安全红线与合规边界 | **Agent 必读**；接手仓库任务时先读 |
| [plan1_local_git_agent_sync_2.md](plan1_local_git_agent_sync_2.md) | 方案一交互式增强版任务书，包含填参卡片、预检、首次推送门禁与脚本要求 | **仅选方案一时读取；Agent 主版本** |
| [plan1_local_git_agent_sync_1.md](plan1_local_git_agent_sync_1.md) | 方案一较早版本，内容与增强版重叠，但缺少完整交互式启动规则 | 仅查阅旧版差异或历史内容时读取；**非默认入口** |
| [plan2_gemini_desktop_task_github_mcp_1.md](plan2_gemini_desktop_task_github_mcp_1.md) | Windows Gemini 桌面端 Task + GitHub 官方 MCP 配置指南及日常上传任务书 | **仅选方案二时读取** |
| [sync.bat](sync.bat) | 方案一 Windows 双击启动入口示例 | 仅在方案一实际部署后查看或运行本地生成版本 |
| [sync.ps1](sync.ps1) | 方案一 PowerShell 同步脚本示例 | 仅在方案一实际部署后查看或运行本地生成版本 |
| [.gitignore](.gitignore) | 忽略 Windows 临时文件、常见缓存及凭据类文件的规则 | 维护仓库或核对忽略规则时读取 |

**版本说明：** 当前仓库实际包含两份方案一文档和一份方案二文档。plan1_local_git_agent_sync_2.md 增加了交互式启动规则和填参卡片，是默认推荐版本；plan1_local_git_agent_sync_1.md 保留为旧版参考。本次 README 更新不会合并、覆盖或改写任何方案文档正文。

## 普通用户：3 步开始

1. **选方案。** 多类型文件/批量/日常零额度同步选方案一；小体积纯文本、希望在 Gemini 桌面端直接操作选方案二。
2. **交给 Agent。** 把本仓库链接或对应方案文档原样发给你的 AI Agent，并说明选择的方案。
3. **按卡片填参并确认。** 按 Agent 给出的填参卡片提供必要信息；执行前核对文件清单、目标仓库和操作范围，明确确认后再允许写入或推送。

## 安全原则

- 仓库可以保持 **Private**；不需要为了同步而公开私人仓库。
- 不要在聊天中发送 GitHub Token、密码或其他凭据。方案二的认证信息只应在受信任的客户端连接器设置中配置。
- 首次推送、批量写入或覆盖远程文件前，必须审阅待操作清单并明确确认。
- 不使用强制推送或破坏性重置；不把密钥、环境变量文件或认证配置提交到仓库。
- 功能开放范围、账号资格、地区限制和额度规则可能变化；实际使用前请以 Google 与 GitHub 官方文档及客户端界面为准。

## 官方资料

- [Gemini 桌面端](https://gemini.google/desktop/)
- [Gemini Apps 发布说明](https://gemini.google/release-notes/)
- [GitHub MCP Server 文档](https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/copilot-for-common-tasks/use-the-github-mcp-server)
- [GitHub MCP Server 设置指南](https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/customize-copilot/extend-copilot-with-tools-and-context/set-up-the-github-mcp-server)
