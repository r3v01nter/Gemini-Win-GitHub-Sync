# 报错速查素材库总索引（AI 省 Token 专用 · 全量 47 条）

[返回中文总览](../../README.md) | [English Version](./ERROR_INDEX.en.md) | [详细实战避坑](../../SETUP_LESSONS_AND_FAQ.md) | [🤖 AI Agent 导读](../../AGENT_GUIDE.md)

> **AI Agent 使用规则（严禁通读全仓！）**  
> 1. 收到报错截图或红字后，**先在本表 `grep`/匹配关键词**，大多数情况直接看第 3 列「一步修复」即可结束；  
> 2. 只有需要完整命令/排查上下文时，才按分类打开**对应的 1 个独立素材文件**（每个仅 40–90 行）：
>    - [01 · PowerShell 5.1 与本地 Git（16 条）](./cases/powershell_and_git_windows.md)
>    - [02 · Gemini 桌面端 Task + GitHub OAuth MCP（6 条）](./cases/gemini_mcp_oauth.md)
>    - [03 · Google Drive 与 GitHub Actions（15 条）](./cases/gdrive_and_github_actions.md)
>    - [04 · 安全护栏、CI 自检与工具链（10 条）](./cases/security_guardrails_and_ci.md)
> 3. 所有案例均为脱敏通用模板，**严禁写入真实密钥、私钥、个人邮箱或私有仓库路径**。

---

## 一、Windows PowerShell 5.1 与本地 Git（详卡：[powershell_and_git_windows.md](./cases/powershell_and_git_windows.md)）

| 编号 | 报错关键词 / 现象 | 一步修复 |
| :--- | :--- | :--- |
| `E-PS-01` | `Test-Path` / `Get-Content -LiteralPath` 在 `[12]` 目录报错或返回 `False` | 拼绝对路径并改用 `[System.IO.File]::Exists($fullPath)` / `ReadAllText` |
| `E-PS-02` | `fatal: not a git repository` / `Permission denied`（误进 `System32`） | `Set-Location -LiteralPath "<真实目录>"` 并核对 `$PWD.ProviderPath` |
| `E-PS-03` | 中文文件名或新建子目录漏检 >95 MB / 密钥 | `git -c core.quotepath=false status --porcelain -uall` 与 `ls-files` |
| `E-PS-04` | `sync.ps1` 中文乱码 / 引号报语法错 | `.ps1` 保存为 **UTF-8 with BOM**，`sync.bat` 加 `chcp 65001 >nul` |
| `E-PS-05` | `NativeCommandError` / `RemoteException`（Git `LF/CRLF` 警告） | 外部 `git` / `gh` 调用时保持 `$ErrorActionPreference = 'Continue'`，检查 `$LASTEXITCODE` |
| `E-PS-06` | PowerShell 里写 `<< 'PYEOF'` 报 `MissingFileSpecification` | 改用单引号 here-string `@' ... '@ \| python -` |
| `E-PS-07` | 空格开头的未加引号文件名被裁掉 | `$line.Substring(3).TrimEnd()`（勿用 `.Trim()`） |
| `E-PS-08` | 非交互测试跑 `sync.ps1` 卡死无输出 | 管道喂入输入：`"" \| powershell.exe ... -File sync.ps1` |
| `E-PS-09` | `robocopy` 末尾 `\"` 转义引号 / 退出码 `1–7` 被误判失败 | 非盘符根目录 `.TrimEnd('\')`；`< 8` 均正常并重置 `$global:LASTEXITCODE = 0` |
| `E-PS-10` | `vssadmin` 报 `correct permissions` 权限不足 | 打开「终端（管理员）」再运行 |
| `E-GIT-01` | `gh` 已登录但 `git push` 仍弹窗/失败 | 运行 `gh auth setup-git`，`origin` 统一用 `https://` |
| `E-GIT-02` | `fatal: couldn't find remote ref main` | 用新版 `sync.ps1`（先 `git ls-remote --heads` 判定空仓跳过拉取） |
| `E-GIT-03` | `failed to push ... (fetch first)` / `non-fast-forward` | 先 `git pull --rebase origin main`，再推送（禁 `--force`） |
| `E-GIT-04` | `untracked working tree files would be overwritten by merge` | 备份 → 移走未跟踪副本 → `git pull --rebase --autostash origin main` → 按远端大小写写回 |
| `E-GIT-05` | 正常笔记（如 `llm_token_notes.md`）被静默忽略 | `.gitignore` 收敛为 `*secret*.json` / `*credential*.json` / `*.token` |
| `E-GIT-06` | 把 `.../tree/main/<subdir>` 当 `git remote` 报错 | 改用 `git sparse-checkout init --cone` + `set "<子目录>"` |

---

## 二、Windows Gemini 桌面端 Task + GitHub OAuth MCP（详卡：[gemini_mcp_oauth.md](./cases/gemini_mcp_oauth.md)）

| 编号 | 报错关键词 / 现象 | 一步修复 |
| :--- | :--- | :--- |
| `E-MCP-01` | 无 PAT/Header 框 / 提示“不支持自动注册” | 点「复制重定向 URI」→ 建 GitHub OAuth App → 回填 `Client ID` 与 `Client Secret` |
| `E-MCP-02` | 关联成功但聊天找不到 46 项工具 | 确认已点「关联」，再**新开一个 Task 对话窗口** |
| `E-MCP-03` | 网页版/手机版 Gemini 无法写本地或推 GitHub | 电脑端换桌面端 Task/方案一；手机端或关机换方案三 |
| `E-MCP-04` | `401` / `403` / `409` / `422` | 核对回调 URL (`401`)、写权限 (`403`)、重读最新 `sha` (`409/422`) |
| `E-MCP-05` | PDF/Word/图片/ZIP 或 >100 KB 传坏 | 改用方案一（`sync.bat`）或方案三（Google Drive + Actions） |
| `E-MCP-06` | AI 喷长文或假装能替你跑命令/要密钥 | 附带 README 顶部「一键复制开场白」强制走选择题向导 |

---

## 三、Google Drive 与 GitHub Actions（详卡：[gdrive_and_github_actions.md](./cases/gdrive_and_github_actions.md)）

| 编号 | 报错关键词 / 现象 | 一步修复 |
| :--- | :--- | :--- |
| `E-GD-01` | 全绿但 `Staged 0 file(s)` | 共享弹窗漏加 `xxx@...iam.gserviceaccount.com`（**查看者**，不是个人 Gmail） |
| `E-GD-02` | `Error 403: Google Drive API has not been used...` | 点日志里的 `activationUrl` → **Enable** → 等 10–30s 新开运行 |
| `E-GD-03` | `Invalid GDRIVE_FOLDER_ID format` 或拉错目录 | **双击进** `<仓库名>` 子文件夹，只复制 `/folders/` 后的 33 位 ID |
| `E-GD-04` | `密钥名称只能包含字母数字字符...` | 关浏览器自动翻译手敲，或用 `gh secret set` 一行命令 |
| `E-GD-05` | `G:` 盘容量只显示 ~249 GB（实际 5 TB） | 把 Google Drive 桌面版缓存迁至机械盘/大空间盘 |
| `E-GD-06` | Drive 搜索栏搜 `GitHub_Outbox/<仓库名>` 搜不到 | Drive 搜索不支持 `/` 路径，直接点进「我的云端硬盘」浏览 |
| `E-GD-07` | `G:` 盘离线导致桥接脚本阻断本机推送 | 升级至新版 `sync_gdrive_bridge_example.ps1`（`$SkipGDriveBridge = $true`） |
| `E-GD-08` | 通道 B `robocopy` 原样拷贝了 `.zip` 未解压 | 需自动解压请走通道 A，或先在云盘手动解压 |
| `E-GD-09` | 下载 >60s 变慢 / `.git` 放进 `G:` 锁死 | 归档旧包或填 `max_age`（如 `24h`）；严禁将 `.git` 放 `G:` 盘 |
| `E-GA-01` | **改完 Workflow 点旧红标「Re-run」还是红** | **Re-run 永远跑旧快照**！回列表页点顶部「运行工作流（Run workflow）」 |
| `E-GA-02` | 勾「启用调试日志」仍报安全拦截 | `##[debug]` 和 `debug_listing=true` 都不跳过拦截，先修命中文件 |
| `E-GA-03` | `unzip_archives` 取消勾选仍执行解压 | 改用 `env` 透传 `RAW_*` 并在 bash 里 `${RAW_*:-true}` 归一化 |
| `E-GA-04` | `Install rclone` 卡死在 `apt-get` | 升级为固定 `rclone v1.76.1` + SHA256 校验版模板 |
| `E-GA-05` | `Invalid max_age` / `mirror_delete` / `Snapshot mismatch` | 格式用 `24h`/`7d`；两阶段先 `PREVIEW` 看 Summary 清单与摘要，再填 `DELETE:<数量>:<16位SHA256>` |
| `E-GA-06` | 手机触发变 `cancelled` / Node.js 20 警告 | 点完确认直接关 App 勿点取消；`checkout` 固定完整 SHA（v7.0.1） |

---

## 四、安全护栏、CI 自检与工具链（详卡：[security_guardrails_and_ci.md](./cases/security_guardrails_and_ci.md)）

| 编号 | 报错关键词 / 现象 | 一步修复 |
| :--- | :--- | :--- |
| `E-SEC-01` | 测试假 Token 触发 `[SUSPECTED_SECRET:GITHUB_TOKEN]` | 先辨真假 → 无哈希锁改动态拼接，有锁仅在目标仓加精确 SHA256 豁免 |
| `E-SEC-02` | `[SENSITIVE_NAME]` / `[CASE_COLLISION]` / `[PROTECTED_DIR]` / `nested zip` / `exceeded ceiling` | 按报错相对路径清理违规文件/嵌套压缩包后新开运行 |
| `E-SEC-03` | 担心 `mcp-server-git` `ext::` 令牌泄露 | **不受影响**（三方案均不使用本地 `mcp-server-git`，见 [SECURITY.md](../../SECURITY.md)） |
| `E-SEC-04` | 公开 Actions 日志泄露文件名 | 移除默认 `rclone lsf -R`，改用 `git commit -q` / `git push -q` |
| `E-CI-01` | `[FAIL] secret-cross-chunk` | 填充串与假 Token 之间插空格分隔，避免破坏正则 `\b` 边界 |
| `E-CI-02` | PS 回归测试 `[PASS]` 却退出码 `1` | 断言通过后显式置 `$global:LASTEXITCODE = 0` |
| `E-CI-03` | `[BROKEN_LINK]` / `[MISSING_BOM]` / `[PYEOF_PARSE]` | 修正相对层级与大小写、重存 UTF-8 BOM、跳过 `repo-check.yml` 自扫描 |
| `E-CI-04` | `ModuleNotFoundError: No module named 'yaml'` | 本机 `pip install pyyaml` 或以 GitHub CI 自检结果为准 |
| `E-CI-05` | SVG 文字被边框裁切 / `gh api` base64 换行错位 | 无头浏览器截图实检留足框高；解码前 `-replace '\s', ''` |
| `E-CI-06` | `windows-latest` 的 `shell: powershell` 内联中文引号解析报错 | Actions 临时 `.ps1` 无 UTF-8 BOM；改用 `[regex]::Unescape('\u...')` 纯 ASCII 构造中文路径 |

---

## 五、新增报错入库格式

遇到未收录的新坑时，在本表补 **1 行** 并在对应 `cases/*.md` 追加 **1 张脱敏卡片**：

```markdown
| `<编号>` | `<精确报错关键词>` | `<1 步修复>` |
```
