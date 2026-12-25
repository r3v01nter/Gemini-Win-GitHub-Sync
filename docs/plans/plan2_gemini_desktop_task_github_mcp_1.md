# 方案二：Windows 版 Gemini 桌面端 Task 模式 + GitHub 官方 MCP 同步方案

本方案面向希望直接在 **Windows 版 Gemini 桌面应用**的 **Task（任务）模式**中，用自然语言指挥 AI 读取授权本地文件夹并直接提交到 **GitHub 仓库**（私有或公开均可）的用户。核心思路是：**利用 Windows 版 Gemini 桌面端的本地文件夹连接能力，配合 GitHub 官方远程 MCP Server 补齐写入权限，使日常整理与上传都在 Gemini 桌面端内一站式完成，且运行阶段不消耗 Antigravity 额度。**

> **状态与官方边界拆解（截至 2026 年 12 月）**：
> - **Windows 本地文件夹能力（官方明确支持）**：Google 官方已在 Windows 10/11 正式版支持 Task 模式连接本地文件夹（限 18+ 个人账号，排除 Workspace 与 EEA/英国/瑞士/尼日利亚）。
> - **桌面端自定义 MCP 接入能力（实测功能，官方文档尚未明确覆盖）**：个人 Windows 环境已实测通过 OAuth 接入 46 项 GitHub MCP 工具；但 Google 自定义 MCP 帮助页（`https://support.google.com/gemini/answer/17209137`）目前仍标注网页版与手机版。*(可复现证据待补齐：Gemini Desktop 具体版本号、Windows 版本、脱敏设置入口截图、OAuth 工具清单截图与代表性读写记录。)* 若你的客户端未出现入口，请改用**方案一**或**方案三**。

> **选型提示**：本方案最适合**纯文本类文件**（Markdown、代码、JSON、CSV、笔记等，≤ 100 KB）的智能整理、小批量上传以及仓库日常维护（读库、建分支、提 PR、管 Issue）。如果你需要频繁批量同步几百个文件，或包含 PDF、Word、图片、压缩包等**二进制大文件**，请优先使用**方案一（本地 Git 零额度同步）**或**方案三（Google Drive 中转 + GitHub Actions）**，速度更稳且不易损坏文件。

---

## 1. 实现功能

完成配置后，你可以在 Windows 版 Gemini 桌面端实现以下能力：

- **自然语言触发本地文件上传**：在 Task 模式中直接用一句话要求 Gemini 读取授权本地文件夹里的指定文本/代码文档，并创建或更新到目标 GitHub 仓库。
- **边整理边提交 & 自主整理仓库**：不仅能上传，还可以让 Gemini 帮你润色文档、修复失效的相对超链接、补齐中英文 README、创建分支、提交 PR 或管理 Issue。
- **精准权限隔离**：本地侧仅限你明确连接的文件夹；GitHub 侧通过你本人授权的 **GitHub OAuth App** 接入，仓库可保持私有，无需公开。
- **不依赖本地 Git 命令行**：日常使用时无需打开 PowerShell，也不用记 Git 命令，直接在图形界面对话中完成。
- **窗口共享辅助**：结合 Windows 版 Gemini 桌面端的窗口共享与 `Alt + G` 悬浮窗，可边看资料边发起任务。

---

## 2. 工作原理与影响分析

### 2.1 为什么需要接入 GitHub MCP？

- **官方内置 GitHub 集成仅支持只读**：截至 2026 年 12 月，Gemini App 自带的 GitHub 连接主要用于导入仓库和代码分析，不支持写入文件或提交推送（即使仓库设为公开也无法直接写入）。
- **网页版 / 手机版不能挂载本地文件夹**：必须在 **Windows 版 Gemini 桌面端**操作。
- **通过自定义 MCP 补齐写入能力**：在桌面端 **左下角设置 → 关联应用（Connected Apps） → `+ 自定义`** 中接入 GitHub 官方托管的远程 MCP 服务（`https://api.githubcopilot.com/mcp/`），并通过 **GitHub OAuth App** 授权，即可开启读写、建分支、提 PR、管 Issue 等 **46 项工具**（包括 `push_files`、`create_or_update_file`）。

### 2.2 本方案的底层链路

1. **本地文件侧**：Windows 版 Gemini 桌面端（2026 年 12 月 15 日更新）在 Task 模式下提供 **Connected Local Folders（连接本地文件夹）**，允许 Gemini 在安全沙盒内读取与编辑你手动指定的本地目录。
2. **远端仓库侧**：Gemini Task 通过已关联的 **GitHub MCP Server**（OAuth App 授权）调用 GitHub API，将整理好的文件内容提交到你指定的仓库与分支。
3. **与 Mac 版 Computer Use 的区别**：本方案走的是「本地文件系统访问 + MCP API 写入」，不是 Mac 版的 GUI 画面点击控制（Computer Use 截至 2026 年 12 月仍仅支持 Apple Silicon Mac）。

### 2.3 带来的影响与安全边界

| 维度 | 正面影响 | 需要注意的边界与风险 |
| :--- | :--- | :--- |
| **权限与安全** | 本地仅限授权目录；OAuth 凭据仅填入桌面端设置页，不经聊天窗口 | `Client Secret` 绝不能写入任何文档或发在聊天中；若不慎泄露应立即前往 GitHub 吊销（Revoke） |
| **本地文件保护** | Gemini 在处理授权文件夹时会生成临时备份 | 官方临时备份在发起新任务或 24 小时后会被清除，**不可替代你自己的独立备份** |
| **文件类型与批量上限** | 极适合 Markdown、代码、纯文本的智能加工与提交 | MCP 文本接口不适合传输 PDF/Office/图片等二进制文件及超大文件；单次上传文件过多易触及上下文或接口限流 |
| **平台与账号限制** | Windows 10/11 即可运行，支持 18 岁以上个人 Google 账号 | 需开启账号活动记录（History）与 Tasks 权限；工作/学校 Workspace 账号及部分受限地区可能不可用 |

---

## 3. 费用与额度消耗说明

| 项目 / 阶段 | 费用 | AI 额度消耗 | 说明 |
| :--- | :--- | :--- | :--- |
| **Windows 版 Gemini 桌面端** | 免费 | 无 | 官方免费下载（`gemini.google/desktop`） |
| **Gemini Tasks（含本地文件夹连接）** | 免费（个人账号可用） | 消耗 **Gemini App 额度** | 2026 年 12 月起 Tasks 已向 190 个国家/地区的 18+ 个人免费账号开放；订阅 Pro/Ultra 额度更高 |
| **GitHub 官方远程 MCP Server** | **免费** | 无 | 所有 GitHub 免费及付费账号均可使用 `https://api.githubcopilot.com/mcp/`，**不需要购买 GitHub Copilot**（仅 Copilot 专属工具需付费订阅） |
| **搭建辅助（若用 Antigravity 协助预检）** | 免费 | 仅搭建时消耗极少量 Antigravity 额度 | 可选步骤；也可以完全手动配置，0 Antigravity 消耗 |
| **日常上传与整理（在 Gemini 桌面端 Task 触发）** | 免费（额度内） | 消耗 **Gemini App Task 额度**，**不消耗 Antigravity 额度** | 每次对话式整理和调用 MCP 工具都会计入 Gemini App 的任务使用额度 |

---

## 4. 实施前准备与分步指南（实测 OAuth 正确路径）

> **重要实测修正**：Windows 版 Gemini 桌面端的「连接到 MCP 服务器」弹窗**不支持直接填写 Fine-grained PAT 或自定义 HTTP Header**，弹窗会提示 *“此服务器不支持自动注册，请输入你的 OAuth 客户端 ID 和客户端密钥”*。请严格按下方 OAuth App 4 步配置（完整图文避坑见 [`SETUP_LESSONS_AND_FAQ.md`](../../SETUP_LESSONS_AND_FAQ.md)）。

### 4.1 安装并更新 Windows 版 Gemini 桌面端

1. 前往官方页面 [https://gemini.google/desktop](https://gemini.google/desktop) 下载或更新 `GeminiSetup.exe` 至最新版本（支持 Windows 10/11）。
2. 使用 18 岁以上的个人 Google 账号登录，并在账号设置中确认已开启 **History（活动记录）** 与 **Tasks**。

### 4.2 在 Gemini 桌面端填入 MCP 地址并复制重定向 URI（人工操作）

1. 打开 Windows 版 Gemini 桌面端 → 点击 **左下角「设置」** → 进入 **「关联应用（Connected Apps）」** → 点击右上角 **`+ 自定义`**。
2. 在弹窗中填入 GitHub 官方远程 MCP 地址：
   ```text
   https://api.githubcopilot.com/mcp/
   ```
3. 点击下一步后，弹窗提示“此服务器不支持自动注册，请输入你的 OAuth 客户端 ID 和客户端密钥”。
4. **先不要关掉这个弹窗**，点击弹窗里的 **「复制重定向 URI」**。

### 4.3 在 GitHub 创建 OAuth App 并完成授权（人工操作）

1. 浏览器打开 GitHub OAuth Apps 创建页：[https://github.com/settings/applications/new](https://github.com/settings/applications/new)。
2. 填写表单：
   - **Application name**：易识别名称（如 `Gemini-Desktop-MCP`）。
   - **Homepage URL**：你的 GitHub 主页或仓库地址。
   - **Authorization callback URL**：**完整粘贴**刚才从 Gemini 弹窗复制的「重定向 URI」。
3. 点击 **Register application** 创建。
4. 在新建的 OAuth App 页面点击 **Generate a new client secret**，分别复制 **`Client ID`** 和 **`Client Secret`**（只显示这一次，**严禁发在聊天窗口或存入项目文件**）。
5. 切回 Gemini 桌面端弹窗，将 `Client ID` 和 `Client Secret` 分别填入 **「客户端 ID」** 和 **「客户端密钥」**，点击 **「下一步」** 并在浏览器完成授权。
6. 看到 **`GitHub MCP Server`** 及 `create_or_update_file` 等 **46 项工具**后，点击 **「关联」**。

### 4.4 新开 Task 对话挂载本地文件夹并测试

1. **必须新开一个对话窗口**（旧窗口不会自动刷新新挂载的 MCP 工具），切换到 **Task** 模式。
2. 点击输入框下方的本地文件夹连接入口，先选择一个**只放 1–2 个测试文本文件的独立目录**作为授权文件夹。
3. 发送第 5.2 节的「日常上传任务书」，观察其预检、列出提交清单并在你确认后写入目标仓库。

---

## 5. 交给 Agent 执行的任务书（可直接复制）

本方案包含两份任务书：第一份用于**搭建前的本地目录预检**（可交给 Antigravity 完成）；第二份用于**配好 MCP 后的日常上传**（直接发给 Windows 版 Gemini 桌面端 Task 模式）。

### 5.1 搭建前预检任务书（交给 Antigravity，可选）

```markdown
# 任务书：为 Gemini 桌面端 Task + GitHub MCP 方案准备安全的本地同步目录

## 1. 任务目标
我准备在 Windows 版 Gemini 桌面端的 Task 模式中连接本地文件夹，并通过 GitHub 官方 MCP 上传到我的 GitHub 仓库。请你帮我先对本地目录做安全预检、文件分类和兼容评估，避免后续 MCP 上传报错或泄露隐私。

## 2. 输入参数（用户填写）
- 待同步的本地文件夹路径：[填写你的本地路径，例如 D:\StudyNotes]
- 目标 GitHub 仓库（仅作记录，不需要你推送）：[填写 owner/repo，例如 username/study-notes]

## 3. 执行步骤要求
1. **敏感文件与密钥特征扫描**：
   - 检查文件名是否包含：`.env`、`.env.*`、`auth.json`、`*token*`、`*secret*`、`*credential*`、`*.pem`、`*.key`、`id_rsa*`。
   - 扫描纯文本内容是否包含疑似密钥前缀：`ghp_`、`github_pat_`、`AIza`、`sk-`、`AKIA`。
   - 若命中任何项，列出完整路径并建议移出该目录。
2. **MCP 适用性分类检查**：
   - 将目录内文件分为三类并统计数量与体积：
     - **适合 MCP 直传的纯文本文件**（`.md`, `.txt`, `.json`, `.yaml`, `.csv`, `.py`, `.js`, `.ts`, `.html`, `.css` 等，且单文件 ≤ 100 KB）。
     - **超大文本文件**（> 100 KB，提醒可能截断或超时）。
     - **二进制文件**（`.pdf`, `.docx`, `.xlsx`, `.pptx`, `.png`, `.jpg`, `.zip`, `.exe` 等，提示 MCP 文本写入不适合处理此类文件，建议改用方案一本地 Git）。
3. **目录索引草案（只读建议，不擅自删改原文）**：
   - 如适合同步的文件超过 5 个，可提出一份 `INDEX.md` 目录草案供我确认后再写入。
4. **人工配置核对清单**：
   - 输出一份精简的 Gemini 桌面端 OAuth App 接入核对清单（左下角设置 → 关联应用 → `+ 自定义` → `https://api.githubcopilot.com/mcp/` → 复制重定向 URI → 新建 GitHub OAuth App → 填回 Client ID / Client Secret → 关联 46 项工具 → 新开 Task 对话），绝不要向我索要任何密钥。

## 4. 安全红线
- 绝对不要向我索要 GitHub Client Secret、Token 或密码，也不要将任何凭据写入本地文件。
- 不要直接删除或移动我的原始文件；如需清理，先列清单等我确认。

## 5. 结构化验收回报
请按以下 4 项输出报告：
1. 敏感信息扫描结果（通过 / 命中文件列表）。
2. 文件分类统计表（适合 MCP / 超大文本 / 二进制文件）。
3. 建议单次 MCP 上传的批次拆分方案（若合适文件超过 15 个）。
4. 下一步我在 Gemini 桌面端与 GitHub OAuth Apps 页面需要手动点击的配置核对清单。
```

### 5.2 日常上传任务书（配好 MCP 后，交给 Windows 版 Gemini 桌面端 Task 模式）

```markdown
# 任务书：将本地授权文件夹中的指定文本文件整理并上传至 GitHub 仓库

## 1. 任务目标
请读取我当前在 Task 模式中连接的本地文件夹，通过已绑定的 GitHub MCP 将符合条件的文本文件安全提交到我的目标仓库。

## 2. 输入参数（用户填写）
- 目标 GitHub 仓库：[填写 owner/repo，例如 username/study-notes]
- 目标分支：[填写分支名，例如 main]
- 本次需要上传的本地范围：[填写范围，例如 全部 .md 文件 / 或 week03 子目录]
- 仓库内目标保存路径前缀：[填写路径，例如 notes/2026-12/，留空则放仓库根目录]
- 是否需要上传前整理排版：[原样上传 / 仅整理排版后写入远端仓库（不改动本地原文件）]
- 同名文件处理策略：[先询问我 / 仅新增不覆盖 / 允许更新已有文件]

## 3. 前置门禁检查（Pre-flight Gate，不通过则中止并说明原因）
1. **MCP 工具探测**：先检查当前会话是否已加载 GitHub MCP，并确认可用的写入工具名称（如 `push_files` 或 `create_or_update_file`）。若未检测到任何写入工具，立即中止并提示我确认「关联应用」中已关联 `GitHub MCP Server`，并**新开一个 Task 对话窗口**。
2. **远程仓库与分支校验**：用只读工具确认目标仓库与目标分支可访问，并读取目标保存路径下的现有文件列表以识别同名冲突（注意 Windows 大小写不敏感，禁止以不同大小写重复建同名文件）。
3. **本地文件筛选与安全拦截**：
   - **仅处理纯文本文件**（如 `.md`, `.txt`, `.json`, `.csv`, 常见代码文件），且单文件不超过 **100 KB**、单次最多 **15 个文件**。
   - 遇到二进制文件（PDF、Office、图片、压缩包等）或超大文件时，**自动跳过并记录到跳过清单**（不要强行编码上传，避免损坏文件）。
   - 扫描文本内容，若发现疑似密钥/Token（`gh[pousr]_`、`github_pat_`、`AIza`、`sk-`、`AKIA`、私钥头、GCP 服务账号 JSON、JWT、Bearer Token、数据库连接串密码段、`auth.json`、`.env`），**立即跳过并在清单中标红提醒（绝不回显密钥原文）**。

## 4. 整理边界、确认门禁与执行上传
1. **本地原文件与远端版本的明确边界**：
   - 若上方选择了「仅整理排版后写入远端仓库」，你整理、汇总或转换后的 Markdown 内容**仅直接提交到 GitHub 远端仓库**，**不要修改或覆盖我的本地原始文件**；如你认为有必要同步回写本地文件，必须单独列出改动点并征得我明确同意后再改本地。
2. **上传前必须展示确认清单并等待我回复**：
   - 本次将 **新增** 的仓库文件路径列表
   - 本次将 **更新** 的仓库文件路径列表（如有同名文件，说明差异点）
   - 本次 **跳过** 的文件清单及原因（二进制/过大/疑似敏感）
   - 拟使用的 Commit Message（格式：`docs: sync [简短内容概括]`）
3. **获得我明确同意后再调用写入工具**：
   - 若支持批量提交工具（如 `push_files`），优先合并为一次 Commit 提交；若仅支持单文件工具（如 `create_or_update_file`），先读取已有文件对应的 `sha` 再逐个更新，避免 `409/422` 冲突报错。
   - 若中途某文件报错（如 401/403/限流），立即停止后续写入，如实汇报已成功和未成功的文件清单，不要盲目重试。

## 5. 安全红线
- 严禁调用任何删除类工具（如 `delete_file`）。
- 严禁修改目标路径前缀以外的仓库文件，严禁未经明确同意覆盖或删除我的本地原始文件。
- 严禁在未经我确认清单前直接写入远程仓库。

## 6. 结构化回报模板
执行完成后，请严格按以下 4 项回报：
1. **成功提交清单**：每个文件的仓库路径 + 对应 Commit/文件链接。
2. **跳过文件清单**：文件名 + 跳过原因。
3. **失败项与修复建议**：若有报错，列出具体状态码（如 401/403/409）及排查建议；无则写“无”。
4. **本地文件状态确认与备份提醒**：
   - 确认本地原文件未被删除或未经同意改写。
   - **若本次跳过清单非空**，必须在结尾显式输出提示：「注意：本次仅同步了符合条件的纯文本文件，并非本地文件夹的完整备份；完整目录备份请使用方案一（本地 Git）或方案三（Google Drive + GitHub Actions）。」
```

---

## 6. 常见问题与安全提示

- **为什么 Gemini 桌面端弹窗里没有地方填 PAT 或 Header？**：实测 Windows 版桌面端不支持直填 PAT，请按第 4.2、4.3 节走 **GitHub OAuth App** 流程（复制重定向 URI → 新建 OAuth App → 填回 `Client ID` 与 `Client Secret`）。
- **关联完成后新建对话仍找不到 GitHub 工具**：确认已在「关联应用」中看到 `GitHub MCP Server` 及 46 项工具并点击了「关联」，且务必**新开一个 Task 对话窗口**重试。
- **找不到 Windows 桌面端的本地文件夹连接入口**：先从 `gemini.google/desktop` 更新至最新版并重启应用，同时确认登录的是 18+ 个人账号且已开启 History。
- **MCP 提示 `401` / `403` / `409` 错误**：
  - `401` / 授权失败：OAuth `Client ID`、`Client Secret` 填错或回调 URL 与弹窗复制的重定向 URI 不完全一致。
  - `403`：目标仓库未授权当前 GitHub 账号写入。
  - `409` / `422`：更新已有文件时缺少最新 `sha` 或远端分支发生并发变更，重新读取目标分支状态后再试即可。
- **仓库需要改成公开吗？**：**不需要。** OAuth 授权后可正常读写私有仓库，个人学习资料建议始终保持 Private。
