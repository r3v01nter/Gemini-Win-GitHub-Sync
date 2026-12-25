# 方案一：Windows 本地 Git + AI 代理初始化与零额度一键同步方案

本方案面向希望在 **Windows 10/11** 上将本地学习资料、文档或代码自动同步到 **GitHub 仓库**（私有或公开均可）的个人开发者与学习者。核心思路是：**仅在首次搭建阶段由 AI 代理（如 Antigravity 或支持本地终端的编程代理）完成环境检测、Git 初始化、安全忽略规则与同步脚本编写；搭建完成后，日常上传完全由本机 Git 脚本执行，不消耗任何 AI 额度。**

---

## 1. 实现功能

完成配置后，你可以在 Windows 本机实现以下能力：

- **本地文件夹与 GitHub 仓库绑定**：将指定本地文件夹初始化为 Git 仓库并关联到你的 GitHub 远程仓库（支持私有仓库，无需公开；支持空仓库与已有初始文件的非空仓库）。
- **自动化敏感信息与大文件双层拦截**：不仅在首次初始化时扫描敏感文件和超大文件，日常运行的同步脚本也会在提交前做二次高危文件名和大文件拦截。
- **一键零额度增量同步**：生成兼容 Windows PowerShell 5.1 / 7+ 的 `sync.ps1` 与双击可用的 `sync.bat`，自动完成中文路径处理、拉取远端更新、增量提交与推送，冲突时给出清晰恢复命令。
- **完整版本回溯**：所有修改均保留 Git 提交历史，误删或改坏文档时可随时回滚。
- **按需调用 AI 整理**：日常纯同步 0 AI 消耗；仅在需要整理目录、润色文档或写 README 时再调用 AI 代理。

---

## 2. 工作原理与影响分析

### 2.1 为什么不直接用 Gemini 内置的 GitHub 集成？

截至 2026 年 12 月，Gemini 官方内置的 GitHub 集成属于**只读**模式，仅支持导入仓库和分析代码，不支持直接向仓库写入文件、创建 Commit 或执行 Push。即便将仓库设为公开（Public），也只代表外部可读，写入操作依然必须持有合法的写权限认证凭证。

### 2.2 本方案的底层原理

本方案绕开了云端只读接口，直接在 Windows 本地闭环完成：

1. **认证层**：通过 Windows 本机的 GitHub CLI（`gh auth login` + `gh auth setup-git`）或 SSH Key 完成一次性身份认证，凭据保存在本机安全存储中，不经过第三方中转。
2. **搭建层（AI 仅介入一次）**：将本地文件夹交给 Antigravity（或 Gemini CLI 等终端代理），由 AI 完成环境预检、Git 凭据关联校验、中文路径/编码适配、安全扫描、仓库初始化与一键同步脚本生成。
3. **运行层（纯本地执行）**：日常同步直接运行本机 `sync.bat` / `sync.ps1` 调用 `git.exe` 推送至 GitHub，全程不触发大模型推理请求。

### 2.3 带来的影响与边界

| 维度 | 正面影响 | 需要注意的边界与风险 |
| :--- | :--- | :--- |
| **隐私与安全** | 仓库可保持私有（Private）；文件直接从本机传至 GitHub，不经额外第三方服务器 | 务必配合 `.gitignore` 与脚本二次拦截，严禁将 `.env`、API Key、Cookie、Token 等凭证提交进仓库 |
| **文件类型与体积** | 支持文本、代码、PDF、图片等各类文件增量同步，速度快且不受云端超时限制 | GitHub 单文件硬限制为 100 MB；超大视频/压缩包不适合直接存入普通 Git 仓库（建议忽略或使用 Git LFS） |
| **额度与成本** | 日常上传完全不消耗 AI 额度，适合高频备份与长期学习记录 | 若本机直连 GitHub 不稳定，需为 Git 配置本地代理或改用 SSH 443 端口 |
| **多端触发** | Windows 本机双击即可完成 | 默认仅在本机触发；电脑关机或手机外出请配合**方案三（Google Drive + GitHub Actions）** |

---

## 3. 费用与额度消耗说明

| 项目 / 阶段 | 费用 | AI 额度消耗 | 说明 |
| :--- | :--- | :--- | :--- |
| **Git for Windows / GitHub CLI** | 免费 | 无 | 开源工具，官方免费下载 |
| **GitHub 个人账号与仓库** | 免费 | 无 | 公开仓库与私有仓库均免费 |
| **首次搭建（Antigravity）** | 免费（个人 Google 账号可用） | 消耗极少量 Antigravity 额度 | 仅在初始化仓库和生成脚本时调用一次 |
| **首次搭建（开源 Gemini CLI 备选）** | 免费档可用 | 消耗 Google AI Studio 免费 API Key 额度 | 2026 年 6 月起，个人 Google 账号终端登录已迁移至 Antigravity CLI；开源 Gemini CLI 需使用 AI Studio API Key（免费档有每日请求上限，限指定免费模型） |
| **日常文件上传（运行同步脚本）** | **免费** | **0 消耗** | 纯本地 Git 命令执行，不调用任何 AI 模型 |

---

## 4. 实施前准备与分步指南

### 4.1 前置准备（人工完成，约 3–5 分钟）

1. **安装 Git**：从官方地址 [https://git-scm.com/](https://git-scm.com/) 下载并安装 Git for Windows（保持默认选项即可）。
2. **完成 GitHub 本机认证并绑定 Git 凭据（推荐 HTTPS 方式）**：
   - 从官方地址 [https://cli.github.com/](https://cli.github.com/) 安装 GitHub CLI (`gh`)。
   - 在 PowerShell 中依次运行 `gh auth login`（默认选 **HTTPS** 协议，通过浏览器完成登录）和 **`gh auth setup-git`**，确保 Git 自动复用 `gh` 的凭据，避免后续推送弹窗要求输入密码。
   - 仅当本机网络 443 端口 HTTPS 确实不可用时，再考虑配置 SSH（优先走 443 端口而非易被代理/TUN 拦截的 22 端口）。
3. **在 GitHub 新建仓库**：登录 GitHub 创建一个仓库（个人学习资料建议选 **Private**，公开分享再选 **Public**），**推荐复制 HTTPS 地址**（格式 `https://github.com/<owner>/<repo>.git`），与 `gh` 默认认证协议保持一致。
4. **准备本地文件夹**：确认需要同步的 Windows 本地路径（例如 `D:\StudyNotes`）。

### 4.2 交给 AI 代理完成初始化（支持直接投喂、交互式填参）

1. 在 **Antigravity**（桌面端或 Antigravity CLI）中打开目标本地文件夹。
2. **直接把本文档（或第 5 节的「Agent 执行任务书」）原样发给 AI Agent**——你**不需要提前手动改占位符**。
3. **交互式启动**：Agent 识别到你尚未填写参数后，会先发给你一张 5 行精简填参卡片；你复制卡片、填好本地路径与仓库地址回复过去，Agent 才会正式开始前置门禁检查和初始化。
4. 在 Agent 展示“待上传文件清单”时核对一遍，确认无敏感文件后回复同意执行首次推送。

### 4.3 日常使用方式

- 以后只要文件夹内有新增或修改的文件，直接**双击生成的 `sync.bat`**（或在 PowerShell 运行 `.\sync.ps1`），即可自动完成高危文件与大文件预检、增量提交与推送，全程零 AI 额度消耗。

---

## 5. 交给 Agent 执行的任务书（可直接复制或整篇投喂）

你可以直接把下面整段任务书（或整个仓库文档）原样发给 **Antigravity** 或其他具备 Windows 本地终端执行权限的 AI 编程代理：

```markdown
# 任务书：初始化 Windows 本地 Git 仓库并生成零额度一键同步脚本

## 0. 交互式启动规则（重要，执行前必读）
- 如果用户直接将本文档（或仓库 README）发给你、但下方「输入参数」仍保留 `[...]` 占位符或缺失必填项（本地文件夹路径 / GitHub 仓库地址）：
  1. **不要直接报错，不要自行猜测路径或编造仓库地址，也不要执行任何写入命令**。
  2. 请先向用户**原样输出下方「精简填参卡片」**，引导用户复制并填入信息后回复。
  3. 等用户把填好的参数表回复过来后，再正式进入第 3 节「前置门禁检查」与后续执行步骤。

## 1. 任务目标
请帮我将当前授权的 Windows 本地文件夹关联到我的 GitHub 仓库，完成安全扫描、中文路径与编码适配、首次安全推送，并生成双击可用的本地一键同步脚本，使我后续上传文件时完全不消耗 AI 额度。

## 2. 输入参数（用户填写）

### 精简填参卡片模板（用户未填参时，Agent 请原样输出以下内容引导用户填写）
> 请复制以下 5 行，填入你的信息后回复给我（括号内为默认值/示例）：
> 1. 本地文件夹路径：例如 D:\StudyNotes
> 2. GitHub 仓库地址（推荐 HTTPS）：例如 https://github.com/username/repo.git
> 3. 目标分支名（默认 main）：main
> 4. 仓库可见性（默认 Private）：Private
> 5. Git 提交者（本机已配 Git 可留空）：姓名 / 邮箱

### 完整参数字段说明
- 本地目标文件夹路径：[填写你的本地路径，例如 D:\StudyNotes]
- GitHub 远程仓库地址（推荐 HTTPS，与 gh 默认协议保持一致）：[填写你的仓库 URL，例如 https://github.com/username/repo.git]
- 目标分支名：[填写分支名，默认 main]
- 仓库可见性：[私有 Private / 公开 Public]
- Git 提交者信息（若本机尚未配置时使用）：
  - user.name：[填写你的名字或 GitHub 用户名]
  - user.email：[填写你的 GitHub 邮箱或 noreply 邮箱]

## 3. 前置门禁检查（Pre-flight Gate，不通过则立即暂停并提示用户）
在修改任何文件之前，先依次执行以下只读检查：
1. 检查 `git --version` 是否可用；若未安装，停止执行并给出官方安装地址 `https://git-scm.com/`。
2. 检查目标文件夹是否存在且非系统敏感目录（严禁对 `C:\`、用户主目录根路径或 `Desktop` 整目录执行 `git init`）。
3. 检查 `git config user.name` 与 `git config user.email`；若均为空且上方未填写，暂停并询问我，不要编造。
4. **认证与 Git 凭据关联检查（关键）**：
   - 检查 `gh auth status` 与 `git config --show-origin credential.helper`（或 `git config credential.helper`）。
   - 核对远程仓库地址协议（推荐 HTTPS）是否与当前认证方式匹配；若 `gh` 使用 HTTPS 登录而用户填了 SSH 地址，先提醒协议不一致的风险并确认是否统一为 `https://github.com/<owner>/<repo>.git`。
   - 若 `gh` 已登录但 `credential.helper` 为空或未关联 `gh`，请提示我或经我确认后执行 `gh auth setup-git`，防止日常脚本推送时弹窗要密码或认证失败。
   - 实测执行 `git ls-remote "<远程仓库地址>"` 验证真实连通性与权限，并记录远程仓库是否**为空**或**已存在提交**（用于决定步骤 5 的安全同步策略）。

## 4. 安全预检与 Windows 兼容性配置
1. **敏感文件与内容扫描**：
   - 检查文件名匹配：`.env`、`.env.*`、`auth.json`、`*token*`、`*secret*`、`*credential*`、`*.pem`、`*.key`、`id_rsa*`、`*.pfx`。
   - 对文本文件扫描疑似密钥特征前缀：`ghp_`、`github_pat_`、`AIza`、`sk-`、`AKIA`。
   - 扫描体积超过 **95 MB** 的大文件（接近 GitHub 100 MB 单文件硬限制）。
   - 若发现上述任一命中项，**必须将其加入 `.gitignore` 或暂停并列出清单让我决定如何处理**，严禁强行提交。
2. **创建或补充 `.gitignore`**：
   - 默认忽略：Windows 系统文件（`Thumbs.db`、`desktop.ini`）、Office/编辑器临时文件（`~$*`、`*.tmp`、`*.bak`）、敏感配置（`.env`、`.env.*`、`auth.json`、`*.pem`、`*.key`、`id_rsa*`、`*.pfx`、`*secret*.json`、`*credential*.json`、`*.token`）以及常见缓存目录（`__pycache__/`、`node_modules/`、`.venv/`）。
   - **不要**在 `.gitignore` 里写过于宽泛的 `*secret*` / `*token*` / `*credential*`（否则正常学习笔记如 `llm_token_notes.md` 会被静默跳过）；改由下方 `sync.ps1` 在提交前**显式标红拦截**。
3. **Windows 中文与编码防乱码配置**（仅对当前仓库生效，使用 `--local`）：
   - 执行 `git config --local core.quotepath false`（避免中文文件名在 `git status` 中显示为八进制转义符）。
   - 执行 `git config --local i18n.commitEncoding utf-8` 与 `git config --local i18n.logOutputEncoding utf-8`。

## 5. 仓库初始化、非空仓库处理与首次推送
1. 若当前目录尚未初始化 Git，执行 `git init -b <目标分支名>`。
2. 检查 `git remote -v`：
   - 若无 `origin`，执行 `git remote add origin "<远程仓库地址>"`。
   - 若已存在不同的 `origin` 地址，先向我确认后再决定是否更新，不要擅自覆盖。
   - **可选：仅同步远端仓库的某个子目录（Sparse Checkout）**：Git 不能直接把子目录 URL 当成远程仓库地址。若我只需绑定仓库下的某一个子目录（例如 `inbox/gemini/待交付`），请改用 `git sparse-checkout init --cone` + `git sparse-checkout set "<子目录路径>"` 仅拉取目标子目录。
3. **处理非空远程仓库（防冲突）**：
   - 如果步骤 3 检测到远程仓库**已有提交**（例如勾选了自动生成 README），先执行 `git fetch origin` 并检查差异；向我确认是否执行 `git pull origin <目标分支名> --rebase --allow-unrelated-histories`（或改用新分支推送），严禁使用 `--force`。
4. **人工确认门禁（必须暂停等待确认）**：
   - 执行 `git status` 并列出即将首次提交的文件数量、总大小与完整文件清单（超过 30 个文件则按目录汇总并展示前 30 项）。
   - **等待我回复确认后**，再执行 `git add -A`、`git commit -m "chore: initial sync"` 与 `git push -u origin <目标分支名>`。

## 6. 生成一键零额度同步脚本（兼容 PowerShell 5.1 与 7+）
在目录根目录生成 `sync.ps1` 与 `sync.bat`：
1. **`sync.ps1` 编码与逻辑要求**（可直接复用仓库根目录已验证的 [`sync.ps1`](../../sync.ps1)）：
   - **必须以 UTF-8 with BOM 编码保存**（防止 Windows 自带 PowerShell 5.1 运行中文字符时出现乱码或解析报错）。
   - **路径含 `[ ]` 方括号与中文路径防漏检（极关键）**：
     - 所有 PowerShell 路径命令使用 `-LiteralPath`；**注意 Windows PowerShell 5.1 在 `$PWD` 本身含 `[ ]` 时，相对路径 `Test-Path -LiteralPath $relPath` 仍可能返回 `False`！**
     - 因此检查文件存在与体积时，必须先拼出绝对路径再调用 .NET `[System.IO.File]::Exists($fullPath)` 与 `[System.IO.FileInfo]::new($fullPath)`。
     - 调用 Git 状态与跟踪列表必须使用 `git -c core.quotepath=false status --porcelain -uall`（保留中文原名并展开新建未跟踪子目录）和 `git -c core.quotepath=false ls-files`，并对状态行使用 `.TrimEnd()` 避免裁掉前导空格。
   - **无变更检查**：工作区无变更时提示“当前没有需要同步的更改”并正常退出（避免空提交）。
   - **三层安全二次兜底**（在 `git add -A` 之前执行）：
     1. **Windows 大小写撞名检查**：比对 `git -c core.quotepath=false ls-files`（小写映射），拦截仅大小写不同的路径。
     2. **高危文件名拦截**：命中 `.env`、`.env.*`、`*.pem`、`*.key`、`auth.json`、`id_rsa*`、`*.pfx`、`*secret*`、`*token*`、`*credential*` 时标红中止。
     3. **密钥正文分块扫描（支持 UTF-16，禁止回显原文）**：拦截 `gh[pousr]_` / `github_pat_`、`AIza`、`sk-`、`AKIA`、私钥头、GCP 服务账号 JSON、JWT、Bearer Token、数据库连接串密码段；命中仅报文件名与规则名。
   - **超大文件拦截**：拦截单文件超过 **95 MB** 的新增/修改文件。
   - **删除预警与人工确认门禁（重要）**：因为 `git add -A` 会把本地删除同步删除到远端，若 `$statusLines` 中包含删除项（`$xy -match 'D'`），必须标红/标黄列出所有待删除文件并提示用户**输入 `Y` 才继续**（否则立即中止，避免误删本地文件连带删掉 GitHub 远端文件）。
   - **提交说明**：支持交互输入可选提交说明（直接按回车则默认使用 `sync: yyyy-MM-dd HH:mm:ss`）。
   - **安全拉取与空仓兼容**：先用 `git ls-remote --heads origin <目标分支名>` 判断远端分支是否已存在；存在时先执行 `git pull --rebase --autostash origin <目标分支名>`（冲突则中止并打印 `git rebase --continue` / `git rebase --abort` 恢复指引）；不存在时跳过拉取直接首次推送。
   - **暂存区二次校验（fail-closed，降低工作区与暂存差异风险）**：`git pull --rebase` 并 `git add -A` 后、真正 `git commit` 前，基于 `git -c core.quotepath=false diff -z --cached --name-status` 与 `git cat-file --batch`（UTF-8 `stdin`，无参数拼接转义问题）对**实际暂存区对象**复查撞名、敏感名、>95 MB、9 类密钥正文及未确认删除；任一项违规或读取异常立刻 `git reset --quiet` 并退出 `1`（注：此举关闭工作区扫描与暂存之间的差异风险，不宣称消除外部进程并发修改 Git 索引的理论竞争窗口）。可用 `sync.ps1 -VerifyStagedOnly` 单独验证暂存区。
   - **提交与推送**：执行 `git commit`、`git push -u origin <目标分支名>`，全程检查 `$LASTEXITCODE`，严禁使用 `--force`。
2. **`sync.bat` 要求**：
   - 开头包含 `@echo off` 与 `chcp 65001 >nul`（强制控制台 UTF-8 显示）。
   - 使用 `powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync.ps1"` 调用脚本，结尾加 `pause` 以便查看成功或报错信息。

## 7. 安全红线
- 严禁在任何脚本、配置文件或提交说明中硬编码 GitHub Token、密码或个人隐私信息。
- 严禁使用 `git push --force` 或 `git reset --hard` 破坏已有历史或未保存文件。
- 严禁未经我确认直接执行首次 `git push`。

## 8. 最终验收与结构化回报
全部完成后，请按以下格式向我汇报：
1. **环境与凭据检查结果**：Git 版本、`gh` 登录状态、`credential.helper` 绑定状态、协议一致性及远端初始状态（空/非空）。
2. **安全预检结果**：已排除或拦截的敏感文件/大文件清单（若无则写“无异常”）。
3. **推送验证结果**：提交哈希（Commit SHA）、已推送分支与远程仓库链接。
4. **脚本验收结果**：已对 `sync.ps1` 做语法检查与空变更测试运行，确认无报错，并说明我今后如何双击 `sync.bat` 使用。
```

---

## 6. 常见问题排查

- **日常双击 `sync.bat` 弹窗要密码或认证失败**：运行 `gh auth status` 确认登录有效，再执行一次 `gh auth setup-git` 将 `gh` 凭据绑定到 Git；同时检查 `git remote -v` 是否为 `https://` 地址。
- **路径含 `[ ]` 方括号或中文名漏检**：Windows PowerShell 5.1 默认把 `[ ]` 当成通配符，且在 `$PWD` 含 `[ ]` 时相对路径 `Test-Path -LiteralPath` 仍可能返回 `False`；请改用绝对路径 + `[System.IO.File]::Exists($fullPath)`，并给 `git status` / `git ls-files` 加 `-c core.quotepath=false -uall`。
- **只想把本地文件夹绑定到仓库下的某个子目录**：不要直接填子目录网页 URL；应使用 `git sparse-checkout init --cone` + `git sparse-checkout set "<子目录路径>"`。
- **推送时报网络超时 / 连接被重置**：本地网络直连 GitHub 不稳定时，可为 Git 配置本地代理（`git config --global http.proxy http://127.0.0.1:<端口>`），或仅在 443 HTTPS 不可用时再考虑 SSH 443 端口。
- **PowerShell 5.1 运行 `sync.ps1` 报语法错或中文乱码**：确认 `sync.ps1` 已保存为 **UTF-8 with BOM** 编码，且 `sync.bat` 开头已包含 `chcp 65001 >nul`。
- **误传了密钥或私密文件到公开仓库**：**第一时间去对应平台吊销并重新生成该密钥**，仅删除 Git 提交记录无法消除已暴露风险。
