# 案例库 02：Windows Gemini 桌面端 Task + GitHub OAuth MCP 报错（脱敏通用）

[返回报错总索引](../ERROR_INDEX.md) | [返回中文总览](../../../README.md)

---

## E-MCP-01：弹窗没有 PAT / Header 输入框，提示“不支持自动注册”

- **真实报错**：“此服务器不支持自动注册，请输入你的 OAuth 客户端 ID 和客户端密钥”
- **根因**：Windows 版 Gemini 桌面端的「连接到 MCP 服务器」弹窗不支持直填 Fine-grained PAT 或自定义 HTTP Header，强制走 OAuth App。
- **修复**：保持弹窗不关 → 点「复制重定向 URI」→ 打开 `https://github.com/settings/applications/new` 新建 OAuth App 并粘贴回调地址 → 生成并回填 `Client ID` 和 `Client Secret`（**严禁发进聊天框**）。

## E-MCP-02：授权成功但对话里找不到 `GitHub MCP Server` 的 46 项工具

- **真实报错**：AI 声称“没有 GitHub 写入工具”
- **根因**：旧对话窗口不会自动刷新新关联的 MCP 工具清单；或者未在设置页完成最后一步「关联」。
- **修复**：在「左下角设置 → 关联应用」确认已点击「关联」并看到 46 项工具列表，然后**新开一个 Task（任务）模式对话窗口**。

## E-MCP-03：网页版 / 手机版 Gemini 无法读写本地文件夹或推送 GitHub

- **真实报错**：找不到本地文件夹按钮，或自带 GitHub 集成提示只读无法写入
- **根因**：Gemini 官方内置 GitHub 集成截至 2026-12 仅支持只读；网页版与手机版无法挂载本地硬盘目录。
- **修复**：电脑端改用 **Windows 版 Gemini 桌面端 Task 模式**（方案二）或 **`sync.bat`**（方案一）；手机端或电脑关机改用 **Google Drive + GitHub Actions**（方案三）。

## E-MCP-04：MCP 返回 `401` / `403` / `409` / `422`

- **`401`（授权失败）**：`Client ID` / `Client Secret` 填错或 OAuth Callback URL 与弹窗重定向 URI 不逐字一致 → 重新核对并授权（不把密钥发给 AI）。
- **`403`（无写权限）**：当前 GitHub 账号对目标仓库无写入权 → 检查归属/协作者权限（无需把私有仓改公开）。
- **`409` / `422`（冲突/校验失败）**：用 `create_or_update_file` 更新已有文件时缺少最新 `sha`，或远端分支发生了并发提交 → 先重读目标分支文件的最新 `sha` 再重试。

## E-MCP-05：PDF / Word / 图片 / `.zip` 或 >100 KB 文件传坏或超时

- **真实报错**：编码乱码、截断、超上下文或接口限流
- **根因**：MCP 文本写入接口仅适合 ≤ 100 KB 的纯文本 / Markdown / 代码（单批建议 ≤ 15 个文件）。
- **修复**：将二进制或大批量文件交给**方案一（`sync.bat`）**或**方案三（Google Drive + GitHub Actions）**。

## E-MCP-06：AI 读完文档后输出长篇论文，或假装能替你点授权 / 跑命令

- **真实报错**：普通聊天 AI 给出几十行本机命令或直接索要密钥
- **根因**：未先做 AI 自身能力自检，混淆了「普通聊天 AI」「本地终端 Agent」「已授权 GitHub Agent」。
- **修复**：给 AI 发仓库时附带 README 顶部的「一键复制开场白」，强制按 [AGENT_GUIDE.md](../../../AGENT_GUIDE.md) 第 2 节先自检能力并出带「大白话解释」选项的 3 道选择题。
