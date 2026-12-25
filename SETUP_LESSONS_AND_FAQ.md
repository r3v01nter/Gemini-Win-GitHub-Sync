# Windows + Git + Gemini 桌面端 MCP + Google Drive 三方案实战避坑指南（SETUP_LESSONS_AND_FAQ）

[返回中文总览](./README.md) | [English Version](./SETUP_LESSONS_AND_FAQ.en.md) | [🤖 AI Agent 导读](./AGENT_GUIDE.md)

本文沉淀自真实环境从零跑通 **方案一（本机 Git 一键同步）**、**方案二（Windows 版 Gemini 桌面端 Task + GitHub 官方远程 MCP）** 与 **方案三（Google Drive 中转 + GitHub Actions / 本机 `robocopy` 双通道）** 的全过程，重点记录新手最容易踩的坑、界面实测差异（如 **OAuth vs PAT**、**Service Account 邮箱 vs 个人 Gmail**）以及多方案共存防冲突要点。

---

## 1. 三套方案的分工与共存关系

三套方案**完全免费（在官方免费额度内）、均支持私有仓库，且可以共存于同一个 GitHub 仓库**：

| 维度 | 方案一：本机 Git + 一键脚本 | 方案二：Gemini 桌面端 Task + GitHub MCP | 方案三：Google Drive + GitHub Actions / `robocopy` |
| :--- | :--- | :--- | :--- |
| **核心能力** | 本地与 GitHub 全量/增量同步 | 对话窗直接上传、读库、建分支、提 PR、管 Issue | **电脑关机也能用手机一键触发**，自动解压 `.zip` 并大批量推送 |
| **最适合的文件** | 全类型文件（含 PDF/图片/300+ 文件） | **≤ 100 KB 的纯文本 / Markdown / 代码** | 散文件、文件夹、`.zip` 压缩包（单文件 ≤ 95 MB） |
| **日常操作方式** | 双击 `sync.bat` → 回车 | 新建桌面端 Task 窗口发自然语言指令 | 存入 `GitHub_Outbox/<仓库名>` → 手机点「运行工作流」（点完即关 App） |
| **日常 AI 额度** | **0 AI 额度** | 消耗 **Gemini App 额度**（0 Antigravity） | **0 Antigravity 额度** |

> **推荐搭配**：电脑前大批量/二进制用**方案一**；聊天整理小文本/管 PR 与 Issue 用**方案二**；出门用手机或电脑关机时用**方案三**。

---

## 2. 方案一实战踩坑与解决方案

### 2.1 PowerShell 5.1 中文编码乱码或语法报错
- **现象**：Windows 10/11 自带的 PowerShell 5.1 默认按系统本地代码页读取无 BOM 的脚本文件，导致含中文提示语的 `sync.ps1` 出现乱码，甚至中文引号被误解析引发语法报错。
- **解决**：
  1. `sync.ps1` 必须保存为 **UTF-8 with BOM** 编码。
  2. `sync.bat` 开头必须加上 `chcp 65001 >nul`，并将 PowerShell 输出编码设为 UTF-8（`[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)`）。

### 2.2 本地路径包含 `[ ]` 方括号被当成通配符
- **现象**：如果本地文件夹路径包含方括号（例如 `D:\[01]DevTools\MyRepo`），PowerShell 的 `Set-Location`、`Test-Path`、`Get-Item`、`Copy-Item` 默认会把 `[01]` 当成通配符正则区间，导致切换目录失败或误判“找不到文件/不是 Git 仓库”。
- **解决**：脚本与命令中所有涉及路径的参数，必须统一显式使用 **`-LiteralPath`**；**更隐蔽的坑**：在 Windows PowerShell 5.1 里，如果**当前工作目录本身**含 `[12]`，对**相对路径**调用 `Test-Path -LiteralPath $relPath` 仍可能返回 `False`！检查文件存在与体积时优先拼出绝对路径并改用 .NET `[System.IO.File]::Exists($fullPath)` + `[System.IO.FileInfo]::new($fullPath)`（并给 `git status`/`ls-files` 加 `-c core.quotepath=false -uall` 防止中文名与新建子目录绕过检查）：
  ```powershell
  Set-Location -LiteralPath $PSScriptRoot
  $fullPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($PSScriptRoot, $relPath))
  [System.IO.File]::Exists($fullPath)
  ```

### 2.3 Git 凭据关联（`gh` 已登录但 `git push` 仍报错）
- **现象**：运行 `gh auth status` 显示 GitHub CLI 已登录，但直接执行 `git push` 或双击 `sync.bat` 时仍提示鉴权失败或反复弹窗。
- **解决**：
  1. 检查 `git config credential.helper` 是否已正确绑定凭据管理器。
  2. 若未绑定或失效，在终端执行一次：
     ```powershell
     gh auth setup-git
     ```
  3. 确认远程仓库地址 `origin` 统一使用 **`https://`** 协议（例如 `https://github.com/<owner>/<repo>.git`），避免 SSH 与 HTTPS 混用导致凭据不匹配。

### 2.4 本地文件夹只同步远端仓库下的某个子目录（Sparse Checkout）
- **常见误区**：Git **不能**直接把仓库某个子目录的网页 URL（如 `https://github.com/owner/repo/tree/main/inbox/gemini/待交付`）当作 `git remote` 地址。
- **正确做法（稀疏检出）**：使用 `git sparse-checkout` 只拉取并绑定目标子目录，既不用把整个仓库的其他无关目录全部拉到本地，又可以照常使用 `sync.bat` 增量推送：
  ```powershell
  git clone --no-checkout https://github.com/<owner>/<repo>.git
  cd <repo>
  git sparse-checkout init --cone
  git sparse-checkout set "inbox/gemini/待交付"
  git checkout main
  ```
  后续只需在该子目录内增改文件，双击 `sync.bat` 即可安全增量推送。

---

## 3. 方案二（Gemini 桌面端接入 GitHub MCP）真实配置路径与重大修正

### 3.1 为什么网页版 / 手机版 Gemini 不能直接上传本地文件？
- 网页版与手机版 Gemini **无法直接挂载本地文件夹**，且官方内置的 GitHub 集成目前仅支持**只读导入与分析**，无法写入或推送。
- 必须在 **Windows 版 Gemini 桌面端**的 **Task（任务）模式**下，接入 GitHub 官方远程 MCP 才能实现「读取本地授权文件夹 + 直接写入 GitHub」。

### 3.2 真实设置入口与关键实测修正（OAuth vs PAT）
- **真实设置入口**：打开 Windows 版 Gemini 桌面端 → 点击**左下角设置** → 进入 **关联应用（Connected Apps）** → 点击右上角 **`+ 自定义`** → 填入 GitHub 官方远程 MCP 地址：
  ```text
  https://api.githubcopilot.com/mcp/
  ```
  （该官方远程 MCP 对所有 GitHub 免费及付费账号开放，**无需购买 GitHub Copilot 订阅**。）
- **关键实测坑（重大修正）**：
  - 早期通用 MCP 文档常提到直接填 Fine-grained PAT 或自定义 HTTP Header，但实测 **Windows 版 Gemini 桌面端的「连接到 MCP 服务器」弹窗不支持直填 PAT 或自定义 Header**。
  - 填入上述地址后，弹窗会提示：**「此服务器不支持自动注册，请输入你的 OAuth 客户端 ID 和客户端密钥」**。

### 3.3 实测跑通的正确配置 4 步（GitHub OAuth App 方式）
1. **复制回调地址**：先在 Gemini 桌面端的「连接到 MCP 服务器」弹窗里，点击 **「复制重定向 URI」**。
2. **新建 GitHub OAuth App**：浏览器打开 GitHub OAuth Apps 创建页 [`https://github.com/settings/applications/new`](https://github.com/settings/applications/new)：
   - `Application name`：自定义易识别名称（如 `Gemini-Desktop-MCP`）。
   - `Homepage URL`：可填你的 GitHub 主页或仓库地址。
   - `Authorization callback URL`：**完整粘贴**刚才从 Gemini 弹窗复制的重定向 URI。
   - 点击 **Register application** 创建。
3. **生成并回填凭据**：在新建好的 OAuth App 页面点击 **Generate a new client secret**，分别复制 `Client ID` 和 `Client Secret`，填回 Gemini 弹窗的「客户端 ID」和「客户端密钥」，点击 **「下一步」** 并在浏览器中完成 GitHub 授权确认。
4. **关联工具并新开窗口**：看到 `GitHub MCP Server` 及 `create_or_update_file`、`push_files` 等 **46 项工具**列表后，点击 **「关联」**。完成后务必**新建一个对话窗口（Task 模式）**，在输入框下方连接本地文件夹，即可直接用自然语言读库、上传、建分支、提 PR 或管理 Issue。

### 3.4 凭据安全红线（务必遵守）
- **绝不要**把任何 `Client Secret`、Fine-grained PAT、账号密码或私钥发在聊天窗口中，也不要写入项目文档。
- 如果不慎在聊天框或文件中暴露了密钥，请**立即**前往 GitHub 设置页将其 **吊销（Revoke / Delete）** 并重新生成一份新的凭据。

---

## 4. 方案三（Google Drive + GitHub Actions / `robocopy`）实战踩坑大全

1. **误把「父文件夹 ID」填进 `GDRIVE_FOLDER_ID`**：
   - 在 `GitHub_Outbox` 目录下右键选中子文件夹时，浏览器地址栏显示的仍是**父目录** `GitHub_Outbox` 的 ID。务必**双击点进 `<仓库名>` 内部**再复制 `/folders/` 后的 33 位 ID。
2. **「运行全绿但显示 `Staged 0 file(s)`」最常见原因**：
   - 共享弹窗里默认只看到你自己的 `@gmail.com` 邮箱，**忘了把 Service Account 邮箱（`xxx@project-id.iam.gserviceaccount.com`）加为「查看者」**！此时 Google Drive API 不会报 403，而是静默返回空列表。
3. **报错 `Error 403: Google Drive API has not been used in project ...`**：
   - 下载 JSON 密钥的那个 Google Cloud 项目尚未启用 `Google Drive API`；点开报错日志里的 `activationUrl`，点击 **Enable**，等 10–30 秒重跑即可。
4. **网页添加 Secret 报错 `密钥名称只能包含字母数字字符...`**：
   - 浏览器自动翻译或复制粘贴时往 Name 框混入了空格/冒号；关闭翻译后手敲名称，或直接用 `gh secret set` 一行命令绕开网页输入（密钥文件走管道不经过聊天框）。
5. **Windows「此电脑」里的 `G:` 盘只显示两百多 GB（实际买了 5 TB）**：
   - 因为 Google Drive 桌面版默认把本地缓存放在 C 盘，Windows 取 `min(云端总容量, 缓存所在盘容量)` 显示；把缓存目录迁到机械盘/大空间盘（如 `X:\GoogleDriveLocalCache`）后就会恢复正常显示 `5.00 TB` 且不再挤占 C 盘。
6. **交互时序与取消误触**：
   - **必须等 AI 全部写完并确认已存入 `GitHub_Outbox/<仓库名>/` 后**再去点手机 GitHub App 的「运行工作流」；点了确认即可直接关闭 App，**不要点任务页里的「取消 / Cancel」**。
7. **多仓库复用 & `.git` 隔离铁律**：
   - 新增仓库无需新建 Google Cloud 项目或服务账号——把父级 `GitHub_Outbox` 共享给同一个服务账号一次即可；**严禁把 `.git` 隐藏目录直接放进 `G:` 盘**（会导致索引锁死或损坏），本机必须用 `robocopy` 单向拷贝到独立本地磁盘仓库。
8. **手机端原生编辑 `.md`（2026-12-17 起可用）**：
   - Google Drive / Docs 移动端（Android / iOS，个人账号可用）支持直接预览和编辑 `.md` / `.markdown` 并保持原格式。外出只需在手机 Google Drive 中改完保存（无需开 `export_google_docs`），再去 GitHub App 点「运行工作流」即可推送。
9. **安全说明：不受 `mcp-server-git` `ext::` 令牌泄露漏洞影响**：
   - 2026-12-18 发布的 MCP 参考服务器 `v2.9.0` 修复了本地 `mcp-server-git` 在 `git_remote` 中泄露 `ext::` 令牌的问题（受影响范围：2026.11.4–2026.12.11）。本仓库三套方案均**不使用**本地 `mcp-server-git`（分别使用 `git.exe` + `gh`、GitHub 官方远程 MCP、GitHub Actions + `rclone`），因此不受影响；若在其他工具里装过本地 `mcp-server-git`，请升至 `2026.12.18`（`v2.9.0`）以上。
10. **版本动态备注（`GitHub MCP Server 2.4.2`）**：
    - 2026-12-22 发布的 `GitHub MCP Server 2.4.2` 让 `get_file_blame` 无需 Insiders 模式即可使用，且支持单独开启把 Issue 指派给 Copilot 前的批准提示。
11. **架构边界与定期维护提醒（必知）**：
    - **单向搬运，非双向镜像**：云盘改名/删文件默认不会同步删除 GitHub 旧文件；GitHub 网页改动也不会反向写回 Google Drive。
    - **旧 `.zip` 定期归档**：工作流检测到 ≥ 5 个压缩包或总大小 > 50 MB 时会自动发出黄色提示，建议定期将已交付的旧压缩包移到归档文件夹。
    - **Service Account 密钥轮换**：服务账号 JSON 密钥不会自动过期，建议每 6 个月手动轮换一次并删除旧密钥。
    - **开启 GitHub 失败邮件通知**：手机点完「运行工作流」关闭 App 后，若遇到拦截报错，靠 GitHub 邮件/App 通知第一时间发现。
    - **OAuth App 权限范围**：方案二（GitHub OAuth App）授权覆盖账号下有写权限的仓库（含私有），务必在写入前坚持人工确认清单。
12. **【极易踩坑】修复 Workflow 后点旧记录里的「重新运行（Re-run）」还是红**：
    - **原因**：GitHub Actions 的「重新运行 / Re-run failed jobs」**永远使用那次旧运行当时的 Workflow 快照**，不会拉取你后来提交的新版 YAML。
    - **正确做法**：修改或修复 `sync-from-gdrive.yml` 后，必须回到 **Actions → `Sync from Google Drive`** 列表页，点顶部的 **「运行工作流（Run workflow）」** 新开一次运行（旧的红标记录只是历史，不用管）。
13. **「启用调试日志」不会跳过安全拦截**：
    - GitHub Actions 的「Enable debug logging」只输出系统级 `##[debug]` 诊断信息；Workflow 自带的 `debug_listing=true` 也只多打印可见文件名。**两者都不会关闭密钥/体积/大小写拦截**。若被 `[SUSPECTED_SECRET:...]` 拦下，重跑再多次也还是红，必须先处理命中的文件。
14. **测试代码里的“假 Token”触发 `[SUSPECTED_SECRET]` 误报怎么办？**：
    - **第一步**：先确认命中行是测试假串而非真实密钥（若为真实密钥，**立刻吊销**）。
    - **第二步**：先检查该测试包里有没有 **SHA256 清单文件**（如 `manifest.json`）：
      - 无清单锁定：把测试假串改成非真实前缀或动态拼接（如 `"ghp" + "_" + ...`）。
      - 有清单锁定（不想改原包）：只在**该目标仓库自己**的 Workflow 里加一条**精确匹配完整 SHA256** 的单文件豁免（文件改 1 个字节豁免立即失效），**不要**放宽开源模板仓的通用规则。

---

## 5. 多方案混用防冲突与 Windows 大小写避坑

当你同时使用 **方案一（本机 `sync.bat`）**、**方案二（Gemini 桌面端 MCP）** 与 **方案三（Google Drive 云端直推）** 操作同一个 GitHub 仓库时，注意以下两条即可避免 99% 的同步冲突：

1. **先拉后推是常态**：通过 Gemini MCP 推送成功后，远端 `main` 分支已经产生新的 Commit。下次你在本机双击 `sync.bat` 时，脚本会先自动执行：
   ```powershell
   git pull --rebase --autostash origin main
   ```
   把远端新提交拉回本地再推送你的本机修改，属于正常流程。
2. **避免 Windows 大小写同名冲突**：
   - GitHub（Linux）严格区分大小写，而 Windows 文件系统不区分大小写。
   - 切勿在远端已有 `AGENT_GUIDE.md` / `README.en.md` 的情况下，在本地又放一份未跟踪的小写 `agent_guide.md` / `readme_en.md`，否则 `sync.bat` 拉取时会触发保护性报错：`error: The following untracked working tree files would be overwritten by merge`。
   - **安全自救 3 步**：这不是仓库损坏——先将冲突的本地未跟踪文件备份到仓库外 → 移走本地冲突文件 → 执行 `git pull --rebase --autostash origin main` 拉齐远端 → 若需保留本地修改，将备份内容写回对应已跟踪文件（保持与远端一致的大小写），再双击 `sync.bat` 推送。**全程严禁使用 `git push --force`。**
