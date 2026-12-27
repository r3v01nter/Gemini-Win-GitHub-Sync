[返回中文总览](../../README.md) | [English README](../../README.en.md) | [新手操作手册](../../STEP_BY_STEP_GUIDE.md) | [🤖 AI Agent 导读](../../AGENT_GUIDE.md)

# Google Drive 中转 + GitHub Actions / 本机双通道同步配置指南

## 架构总览

Gemini 生成的所有成品不再直写易断线的本机连接目录，也不再受限于 GitHub MCP 单批 100 文件/小文件上限，而是统一存入 Google Drive 中转目录：

```text
Gemini 产出 ──▶ Google Drive: GitHub_Outbox/<仓库名>/
                    │
                    ├── 通道一（电脑关机可用）：手机 GitHub App / 浏览器点 Run workflow
                    │       └── GitHub Actions + rclone ──▶ git push ──▶ GitHub 仓库
                    │
                    └── 通道二（电脑开机可用）：本机运行 sync.bat / sync.ps1
                            └── robocopy 单向增量拷贝 ──▶ 本地独立 Git 仓库 ──▶ git push ──▶ GitHub 仓库
```

> **铁律**：**严禁将 `.git` 目录直接放进 `G:` 盘**（Google Drive 文件流会导致 `.git/index` 锁死或对象损坏）。本机同步必须通过 `robocopy` 单向拷贝到独立本地磁盘仓库。
> **非破坏性原则**：两条通道默认都不启用 `--delete` / `/MIR` / `/PURGE`，不会误删仓库已有文件，也不会自动清空你的 Google Drive 云端备份。

---

## 第一步：在 Google Drive 建立中转目录并获取 Folder ID

1. 打开网页版 [Google Drive](https://drive.google.com/)。
2. 在「我的云端硬盘」根目录下新建文件夹：`GitHub_Outbox`。
3. 进入 `GitHub_Outbox`，按你的 GitHub 仓库名新建子文件夹，例如：`GitHub_Outbox/<仓库名>`。
4. 点进这个子文件夹，看浏览器地址栏：
   ```text
   https://drive.google.com/drive/folders/1AbCdEfGhIjKlMnOpQrStUvWxYz123456
   ```
5. 复制 `/folders/` 后面的那一串字符（不要带 `?` 后面的参数），这就是你的 **`GDRIVE_FOLDER_ID`**。

---

## 第二步：在 Google Cloud 创建只读 Service Account 并下载密钥

使用 **Service Account（服务账号）** 的好处是：**长期有效（不会像测试态个人 OAuth 那样 7 天过期）**，且**只能访问你显式共享给它的那一个文件夹**。

> **账号提示**：个人 Gmail 账号可正常创建 JSON 密钥；部分公司/学校 Workspace 组织账号可能默认禁用了服务账号密钥创建策略。

1. 打开 [Google Cloud Console](https://console.cloud.google.com/)，登录你的 Google 账号。
2. **新建项目**：左上角项目下拉框 → **新建项目（New Project）** → 命名为 `gdrive-github-sync` → 创建并切换到该项目。
3. **启用 Google Drive API**：左侧菜单 **API 和服务（APIs & Services） → 库（Library）** → 搜索 `Google Drive API` → 点击 **启用（Enable）**。
4. **创建 Service Account**：左侧菜单 **IAM 和管理（IAM & Admin） → 服务账号（Service Accounts）** → **+ 创建服务账号（Create Service Account）** → 名称填 `github-actions-reader` → 点击 **创建并继续** → 权限步骤直接点 **完成（Done）**（不需要授予项目级角色）。
5. **记录邮箱并下载 JSON 密钥**：
   - 复制刚生成的服务账号邮箱（形如 `github-actions-reader@gdrive-github-sync.iam.gserviceaccount.com`）。
   - 点进该服务账号 → **密钥（Keys）** → **添加密钥（Add Key）** → **创建新密钥（Create new key）** → 选择 **JSON** → **创建**。
   - **安全提醒**：切勿把下载的 `.json` 文件放进任何 Git 仓库、中转目录或发到聊天窗口。

---

## 第三步：只把目标中转目录共享给服务账号

1. 回到 Google Drive，右键点击 **`GitHub_Outbox/<仓库名>`** → **共享（Share）**。
2. 粘贴第二步复制的服务账号邮箱。
3. 权限务必选择 **查看者（Viewer）**（只读，最小权限）。
4. 取消勾选「通知用户」，点击 **共享**。

此时该服务账号**只能读取这一个文件夹**，完全看不到你云端硬盘里的其他任何文件。

---

## 第四步：在 GitHub 仓库启用 Workflow 并填写 Secrets

1. 将 [`.github/workflows/sync-from-gdrive.yml`](../../.github/workflows/sync-from-gdrive.yml) 薄调用壳提交到目标 GitHub 仓库，并在 `uses:` 中锁定本仓 [`.github/workflows/sync-from-gdrive-reusable.yml`](../../.github/workflows/sync-from-gdrive-reusable.yml) 的**完整 commit SHA**（例如 `r3v01nter/Gemini-Win-GitHub-Sync/.github/workflows/sync-from-gdrive-reusable.yml@<FULL_SHA> # v1.0.0`），避免把 600+ 行 YAML 复制到每个仓库后发生版本漂移。
2. 进入该仓库的 **Settings → Secrets and variables → Actions**。
3. 在 **Secrets** 标签页点击 **New repository secret**，依次添加：
   - `GDRIVE_SA_JSON`：用记事本打开第二步下载的 `.json` 文件，**`Ctrl + A` 全选复制（必须包含最外层 `{` 和 `}`）**粘贴进去。
   - `GDRIVE_FOLDER_ID`：粘贴第一步获取的**子文件夹 ID**（务必双击点进 `<仓库名>` 文件夹内部再复制地址栏 `/folders/` 后的 ID，不要误复制上一级 `GitHub_Outbox` 的 ID）。
   - **免网页报错快捷写法（推荐）**：如果浏览器开了自动翻译，复制 Secret 名称容易混入空格/符号导致报错。可直接在 PowerShell 用 `gh` CLI 一键写入（密钥不经过聊天框）：
     ```powershell
     gh secret set GDRIVE_FOLDER_ID --repo <你的用户名>/<仓库名> --body "<子文件夹ID>"
     Get-Content -Raw -LiteralPath "<本地json密钥文件路径>" | gh secret set GDRIVE_SA_JSON --repo <你的用户名>/<仓库名>
     ```
4. （可选）在 **Variables** 标签页点击 **New repository variable**：
   - `TARGET_SUBDIR`：若希望默认落盘到仓库指定子目录（例如 `inbox/gemini/待交付`），填在这里；落盘到根目录则留空。
5. 配好后，建议将本机下载目录里的 `.json` 密钥文件移入加密保险箱或删除。

> **费用参考**：公开仓库标准运行器**免费不计额**；私有仓库按 GitHub 月度金额池计费（截至 2026 年底 Free 为 \$12/月、Pro 为 \$18/月，标准 2 核 Linux \$0.006/分钟折合约 2,000 / 3,000 分钟；Windows/macOS 费率更高）。

---

## 第五步：电脑关机时，用手机一键触发同步（通道一）

> **⚠️ 日常交互时序铁律（非常重要，先产出后运行！）**
> 1. **不要边对话边运行**：等 AI 把所有成品**全部**写完并确认已存入 `GitHub_Outbox/<仓库名>/` 之后，**再去点运行**。
> 2. **点完确认直接退出 App**：点击「运行工作流」确认后，**切勿误点任务页里的「取消 / Cancel」**；可直接关闭或切走手机 App，GitHub 云端会在 20–30 秒内自动跑完变绿勾 `✓`。
> 3. **给 Gemini 的收尾提示词（可固定放进指令里）**：
>    > “每次你把全部文件存进 Google 云端硬盘的 `GitHub_Outbox/<仓库名>/` 后，请在回复末尾明确提醒我：现在可以打开手机 GitHub App → Actions → `Sync from Google Drive` → 点「运行工作流」完成推送，并提醒我点完确认即可关闭 App。”

1. **手机 GitHub App**：进入对应仓库 → **Actions** → **Sync from Google Drive** → **Run workflow** → 按需修改选项（如取消勾选 `unzip_archives` 可保留 `.zip` 原包）→ 确认运行。
2. **手机直接改 `.md` 小技巧（2026-12-17 更新）**：Google Drive / Docs 移动端（Android / iOS，个人账号可用）已支持**原生预览与编辑 `.md` / `.markdown` 并保持原格式**（不会转成 Google Docs）。临时微调中转目录 `GitHub_Outbox/<仓库名>/` 里的几句 Markdown 后保存，无需开启 `export_google_docs`，直接去 GitHub App 点「运行工作流」即可原格式推送！
3. **手机浏览器备用路径**：访问 `https://github.com/<你的用户名>/<仓库名>/actions` → 点进 **Sync from Google Drive** → **Run workflow**。

> **小提示**：
> - 启用 `unzip_archives` 时，工作流会自动解码 Windows 中文压缩包文件名，并拦截路径穿越、`.git`/`.github`、> 95 MB 文件、总解压超 500 MB 的压缩炸弹、常见敏感文件名、疑似真实密钥以及 Windows 大小写同名冲突。
> - 旧 `.zip` 留在中国/海外云盘中转目录里不会造成重复提交（文件内容未变时 Git 无差异），但每次运行会多花几秒下载与校验时间；确认推送成功后可按需归档旧压缩包。

---

## 第六步：电脑开机时，使用本机 `sync.ps1` 同步（通道二）

1. 将 [scripts/sync_gdrive_bridge_example.ps1](../../scripts/sync_gdrive_bridge_example.ps1) 中的桥接片段粘贴到你本机 `sync.ps1` 的 `git add / commit / push` 之前（注意 **`sync.ps1` 必须保持 UTF-8 with BOM 编码**）。
2. 脚本已自动兼容中文界面（`G:\我的云端硬盘\GitHub_Outbox`）与英文界面（`G:\My Drive\GitHub_Outbox`），以及路径中的 `[12]` 方括号（统一使用 `-LiteralPath`）。
3. **离线容错**：如果某天没启动 Google Drive 桌面版（`G:` 盘未挂载），脚本会打印黄色提示并**跳过云盘桥接，继续正常推送你本机已有的 Git 修改**，不会中断日常本机同步。
4. **两条通道对 `.zip` 的行为差异（重要）**：**通道一（GitHub Actions）**默认会自动安全解压 `.zip` 并跳过原压缩包；**通道二（本机 `robocopy` 桥接）**会**原样拷贝 `.zip`** 到本地仓库（不会自动解压）。如需避免把大压缩包误提交进 Git，请先在云盘手动解压或只对通道二走普通散文件。
5. 建议在 Google Drive 桌面端偏好设置中将**本地缓存目录迁到机械盘/大空间盘**（如 `X:\GoogleDriveLocalCache`），既避免占用 C 盘空间，也能让 Windows「此电脑」里的 `G:` 盘正确显示你的云端总容量（例如 `5.00 TB` 而非被 C 盘容量截断）。

---

## 工作流参数、变量与 Secrets 总表

| 类别 | 名称 | 默认值 / 必填 | 说明 |
| :--- | :--- | :--- | :--- |
| **Input** | `target_subdir` | `""`（空） | 覆盖本次落盘子目录；均为空时默认 `inbox/gdrive`；**仅显式填 `.` 或 `ROOT` 才允许根目录** |
| **Input** | `unzip_archives` | `true` | 自动安全解压 `.zip` 并跳过原压缩包（支持中文文件名、防路径穿越/炸弹） |
| **Input** | `export_google_docs` | `false` | 是否导出原生 Google 文档/表格/幻灯片（`docx/xlsx/pptx/pdf`） |
| **Input** | `commit_message` | `""`（空） | 自定义 Commit 说明；留空则生成带 UTC 时间戳的默认信息 |
| **Input** | `push_mode` | `direct` | 推送模式：`direct`（默认直推当前分支）或 `pr`（创建新分支并自动开 PR，兼容分支保护） |
| **Input** | `skip_nested_zips` | `false` | 嵌套 `.zip` 处理：`false`（默认硬拦截）或 `true`（跳过嵌套包并告警） |
| **Input** | `debug_listing` | `false` | 仅排障用：是否打印中转目录完整文件名（默认只打印数量与总大小，保护公开仓库隐私） |
| **Input** | `mirror_delete` | `false` | **【高危】** 默认不带 `--delete`；仅非根目录、未设 `max_age`、`STAGED_COUNT > 0` 时可用，配合快照确认 |
| **Input** | `confirm_mirror_delete` | `""`（空） | 两阶段快照确认：留空/`PREVIEW` 仅 dry-run（**公开仓默认脱敏不列出待删文件名**，私有仓或 `debug_listing=true` 才展示完整清单）；再填 `DELETE:<数量>:<16位SHA256>` 核验完全一致才删除 |
| **Input** | `max_age` | `""`（空） | 可选：仅拉取最近一段时间修改的文件（如 `24h`、`7d`、`30m`），用于给文件越攒越多的中转目录提速；**不可与 `mirror_delete` 同时开启** |
| **Caller Input** | `exempt_github_token_sha256` | `""`（空） | **仅调用方 YAML 可传**（不暴露在手动运行界面）：逗号分隔的 64 位小写 SHA256，仅对已核验合成夹具精确豁免 `GITHUB_TOKEN` 命中 |
| **Variable** | `TARGET_SUBDIR` | 可选 | 仓库级默认落盘子目录（如 `inbox/gemini/待交付`）；未设则兜底 `inbox/gdrive` |
| **Secret** | `GDRIVE_SA_JSON` | 必填 | 只读 Google Cloud Service Account 密钥 JSON 全文 |
| **Secret** | `GDRIVE_FOLDER_ID` | 必填 | Google Drive 目标子文件夹 ID（33 位字符） |

> **默认非破坏性语义与归档提醒**：默认 `mirror_delete = false`（仅新增/覆盖，不删除远端已有文件）；日志与公开 Summary 默认不输出文件名清单与任何凭据。中转目录拉取前与拉取后双重校验 `5,000` 文件 / `1 GiB` 上限，达 `3,000` / `600 MiB` 主动告警；如需在不赋予 Actions 写权限的前提下自动归档旧文件，可将 [`scripts/gdrive_outbox_archive_helper.gs`](../../scripts/gdrive_outbox_archive_helper.gs) 粘贴到 Google Apps Script 定时运行。

---

## 常见问题排查

- **Workflow 提示 `Error 403: Google Drive API has not been used in project ... or it is disabled`**：下载密钥的那个 Google Cloud 项目尚未启用 `Google Drive API`；直接点开报错日志里给出的 `activationUrl`，点击 **启用（Enable）**，等 10–30 秒重跑即可。
- **网页填写 Secret 报错 `密钥名称只能包含字母数字字符...`**：浏览器自动翻译或复制粘贴时混入了空格/冒号；关闭翻译后手动输入 `GDRIVE_FOLDER_ID` / `GDRIVE_SA_JSON`，或改用第四步的 `gh secret set` 命令一键写入。
- **Workflow 提示 `Missing secret`**：检查 Secret 名称拼写是否严格为 `GDRIVE_SA_JSON` 和 `GDRIVE_FOLDER_ID`。
- **Workflow 运行全绿但显示 `Staged 0 file(s)`**：
  1. **最常见原因**：在「共享 → 有访问权限的人」里**漏加了服务账号邮箱**（形如 `xxx@project-id.iam.gserviceaccount.com`，注意不是你自己的 `@gmail.com` 邮箱！），导致 Google Drive API 静默返回空列表；
  2. 确认共享给服务账号的是 `GitHub_Outbox/<仓库名>` 本身（或父级 `GitHub_Outbox`），且 `GDRIVE_FOLDER_ID` 对应的是子文件夹而非父级；
  3. 确认文件已在**网页版** Google Drive 看到（若刚从本机 `G:` 盘写入，桌面端可能尚未上传完成）；
  4. 默认日志仅打印数量与总大小（保护公开仓库隐私）；如需排查可见文件名，请临时把输入项 `debug_listing` 勾选为 `true` 再重跑。
- **多个仓库想复用云端直推**：不用新建 Google Cloud 项目或服务账号——直接把父级 `GitHub_Outbox` 文件夹共享给同一个服务账号邮箱一次（查看者），之后给新仓库放同一份 `.github/workflows/sync-from-gdrive.yml` 并写入 `GDRIVE_FOLDER_ID` / `GDRIVE_SA_JSON`（可选 `TARGET_SUBDIR`）即可。
- **Workflow 报 `[SENSITIVE_NAME:...]` / `[SUSPECTED_SECRET]` / `[CASE_COLLISION...]` / `[SIZE>95MB]`**：安全或 Windows 大小写防撞拦截已生效，按报错路径回 Google Drive 中转目录排查后重新触发。
- **运行变慢（下载阶段超过 60 秒）**：说明 `GitHub_Outbox/<仓库名>/` 里堆积的历史文件或压缩包较多；建议把已交付确认的旧包移到归档文件夹，或触发工作流时临时填写 `max_age`（如 `24h` / `7d`）只拉取近期更新。
- **开启 `export_google_docs` 导出 Google 文档为 `.md`**：当前 Workflow 已固定使用支持 Markdown 导出的 `rclone v1.76.1`（并做 SHA256 校验，不再走 `apt-get`）；默认导出格式为兼容性最好的 `docx,xlsx,pptx,pdf`，如需导出 `.md`，直接把 Workflow 中的 `--drive-export-formats` 改为 `md,csv,pptx,pdf` 即可。
- **本机提示未检测到 `G:` 盘**：启动 Google Drive 桌面版待 `G:` 盘挂载后再跑一次即可；期间本机仓库未被修改。

---

## 实测验证记录

- **云端通道（GitHub Actions + `rclone v1.76.1`）**：已完成端到端实测——从 Google Drive 中转目录拉取文件（含 `.zip` 安全解压）、通过全部安全/体积/大小写护栏，并在 ~9–25 秒内自动提交推送到 GitHub；同时验证了 `TARGET_SUBDIR` 子目录精准落盘。
- **本机桥接通道（`sync_gdrive_bridge_example.ps1`）**：已在 Windows PowerShell 5.1 沙盒完成实测（含 `[12]` 方括号路径与中文文件名拷贝、`.env`/`*secret*`/`sync.ps1`/`.gdoc` 严格排除、`robocopy` 返回码 `3` 正确归零为 `0`、以及缺失目录时友好提示并正常退出）。
