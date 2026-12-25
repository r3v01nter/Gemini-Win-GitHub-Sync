# 案例库 03：Google Drive 与 GitHub Actions 报错（脱敏通用）

[返回报错总索引](../ERROR_INDEX.md) | [返回中文总览](../../../README.md)

---

## E-GD-01：Workflow 全绿但显示 `Staged 0 file(s)`

- **真实报错**：运行成功却提示 `Staged 0 file(s), 0 B, 0 violations.`
- **根因**：Google Drive 文件夹共享列表里**只有个人 `@gmail.com`，漏加了 Service Account 邮箱**（此时 API 不报 403，而是静默返回 HTTP 200 空列表）。
- **修复**：右键 `GitHub_Outbox/<仓库名>`（或父级 `GitHub_Outbox`）→ **共享** → 添加 `xxx@your-project.iam.gserviceaccount.com` 为 **查看者（Viewer）**，取消勾选通知后点共享。

## E-GD-02：`Error 403: Google Drive API has not been used in project ...`

- **真实报错**：`SERVICE_DISABLED` / `Google Drive API has not been used in project <ID> or it is disabled`
- **根因**：生成 `.json` 密钥的那个 Google Cloud 项目尚未启用 Google Drive API。
- **修复**：点开报错日志中的 `activationUrl` → 点击 **启用（Enable）** → 等待 10–30 秒 → 点顶部 **Run workflow** 新开一次运行。

## E-GD-03：误将父目录 `GitHub_Outbox` ID 或完整 URL 填进 `GDRIVE_FOLDER_ID`

- **真实报错**：`Invalid GDRIVE_FOLDER_ID format` 或拉取到错误/空目录
- **根因**：在父级目录单击选中子文件夹时，浏览器地址栏仍是父级 ID；或复制时带上了 `?usp=...` 等参数。
- **修复**：**双击点进** `<仓库名>` 子文件夹内部，只复制地址栏 `/folders/` 后的 33 位 ID。

## E-GD-04：网页填写 Secret 报 `密钥名称只能包含字母数字字符...`

- **真实报错**：GitHub 网页拒绝保存 `GDRIVE_SA_JSON` / `GDRIVE_FOLDER_ID`
- **根因**：浏览器自动翻译或粘贴时在 Name 框混入了空格、冒号或中文符号。
- **修复**：关闭自动翻译手敲名称，或直接用 PowerShell 一行命令绕开网页输入（密钥不经聊天框）：
  ```powershell
  gh secret set GDRIVE_FOLDER_ID --repo <用户名>/<仓库名> --body "<子文件夹ID>"
  Get-Content -Raw -LiteralPath "<本地json文件路径>" | gh secret set GDRIVE_SA_JSON --repo <用户名>/<仓库名>
  ```

## E-GD-05：Windows `G:` 盘容量只显示 ~249 GB（实际 5 TB）

- **真实报错**：资源管理器里 `G:` 盘显示可用空间远小于云端配额，且 `C:` 盘暴涨
- **根因**：Google Drive 桌面版默认将缓存放在 `C:` 盘，Windows 显示 `min(云端总容量, 缓存所在盘容量)`。
- **修复**：在 Google Drive 桌面版偏好设置中将本地缓存目录迁到机械盘/大空间盘（如 `X:\GoogleDriveLocalCache`），并手动清理旧缓存。

## E-GD-06：在 Google Drive 搜索栏搜 `GitHub_Outbox/<仓库名>` 搜不到

- **真实报错**：返回无关文件或空结果
- **根因**：Google Drive 网页搜索框不支持 `/` 路径语法。
- **修复**：直接打开左侧「我的云端硬盘」逐级点进 `GitHub_Outbox` → `<仓库名>`。

## E-GD-07：未启动 Google Drive 桌面版导致 `sync_gdrive_bridge_example.ps1` 阻断本机推送

- **真实报错**：旧版桥接脚本在未检测到 `G:` 盘时直接 `exit 0` 退出整个 `sync.ps1`
- **根因**：跳过标志与脚本中止逻辑混用。
- **修复**：使用最新版 [sync_gdrive_bridge_example.ps1](../../../scripts/sync_gdrive_bridge_example.ps1)（`$SkipGDriveBridge = $true`，仅打印黄色提示并继续本机 Git 推送）。

## E-GD-08：通道 B `robocopy` 原样拷贝了 `.zip` 未自动解压

- **真实报错**：仓库里出现了原始 `.zip` 文件而非解压后的文档
- **根因**：通道 A（GitHub Actions）默认启用 `unzip_archives=true` 自动安全解压；通道 B（本机 `robocopy`）仅做单向文件拷贝。
- **修复**：需自动解压请走通道 A，或先在云盘手动解压再跑通道 B。

## E-GD-09：下载阶段 >60s 变慢 / `.git` 放进 `G:` 盘导致锁死

- **现象**：Actions 运行从 ~10s 涨到 `1m15s+`；或本地 Git 索引损坏
- **修复**：
  - 定期将已交付的旧包移出 `GitHub_Outbox/<仓库名>`，或临时填写输入项 `max_age`（如 `24h` / `7d`）；
  - **严禁把 `.git` 放进 `G:` 盘**，本机必须通过 `robocopy` 拷到独立磁盘仓库。

## E-GA-01：【极高频】修复 Workflow 后点旧红标「重新运行（Re-run）」还是红

- **真实报错**：明明刚提交了修复版 YAML，点完「Re-run failed jobs」还是报一模一样的旧错
- **根因**：GitHub Actions 的「Re-run」**永远复用那次旧运行当时的 Workflow 快照**，不会读取后续新提交。
- **修复**：回到 **Actions → `Sync from Google Drive`** 列表页，点顶部的 **「运行工作流（Run workflow）」** 新开一次。

## E-GA-02：勾选「启用调试日志（Enable debug logging）」仍被拦截失败

- **真实报错**：多了 `##[debug]` 行，但依然报 `Sync blocked by security/size/case guardrails`
- **根因**：GitHub 系统级调试日志和 Workflow 的 `debug_listing=true` 都**不会跳过任何安全拦截**。
- **修复**：按报错提示先处理命中的文件/假 Token，再点顶部「Run workflow」新开运行。

## E-GA-03：GitHub Actions 布尔表达 `!= '' && val || 'true'` 把 `false` 变回 `'true'`

- **真实报错**：手动取消勾选 `unzip_archives` 后依然执行了解压
- **根因**：GitHub Actions 表达式中 `false` 会被 `||` 当作假值触发回退。
- **修复**：通过 `env` 透传原始字符串 `RAW_UNZIP_ARCHIVES: ${{ inputs.unzip_archives }}`，再在 bash 里用 `${RAW_UNZIP_ARCHIVES:-true}` 归一化。

## E-GA-04：`Install rclone` 卡死在 `apt-get`（10 分钟超时）

- **真实报错**：`apt-get update` 长时间无响应被取消
- **根因**：部分 Ubuntu 镜像源抖动。
- **修复**：使用本仓最新版 `sync-from-gdrive.yml`（已改为直接下载固定版本 `rclone v1.76.1` 静态包并校验 SHA256，耗时降到几秒）。

## E-GA-05：`mirror_delete` / `max_age` 护栏报错

- **真实报错**：
  - `Invalid max_age format` → 必须形如 `24h`、`7d`、`30m`；
  - `mirror_delete=true is strictly forbidden when target directory is repository root` → 根目录禁止镜像删；
  - `mirror_delete=true cannot be combined with max_age` → 防止按时间过滤后把旧文件全删光；
  - `mirror_delete=true refused because staged file count is 0` → 防止云盘空读误清空整个目标子目录。

## E-GA-06：手机点完运行显示 `cancelled` / Actions 提示 Node.js 20 弃用警告

- **`cancelled`**：在运行详情页切屏时误触了 Cancel → 点完「运行工作流」确认后**直接关 App**。
- **Node.js 20 弃用警告**：升级 `actions/checkout` 至固定完整 SHA（如本仓使用的 `3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1`）。
- **对话中途误触发**：必须等 AI 确认**全部文件已存入中转目录**后再点「运行工作流」。
