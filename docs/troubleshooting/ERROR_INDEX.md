# 报错速查素材库（AI 省 Token 专用索引）

[返回中文总览](../../README.md) | [English Version](./ERROR_INDEX.en.md) | [详细实战避坑](../../SETUP_LESSONS_AND_FAQ.md) | [🤖 AI Agent 导读](../../AGENT_GUIDE.md)

> **AI Agent 使用规则（严禁先通读全仓！）**  
> 收到报错截图或日志后，**先用关键词在本表 `grep`/定位**，命中即直接给出「一步修复」，**无需读取其他长文档**；只有本表未命中时，才按需查 `SETUP_LESSONS_AND_FAQ.md`。  
> 所有示例均为脱敏通用模板，**严禁把真实密钥、私钥或个人邮箱写入本文件**。

---

## 一、方案一：本机 Git / `sync.ps1` / PowerShell 5.1

| 报错关键词 / 现象 | 根因（1 句） | 一步修复 |
| :--- | :--- | :--- |
| `Test-Path -LiteralPath` 返回 `False` / 路径含 `[12]` 报错 | PS 5.1 在 `$PWD` 含 `[ ]` 时，相对路径仍会被通配符展开 | 拼绝对路径并改用 `[System.IO.File]::Exists($fullPath)` + `[System.IO.FileInfo]::new($fullPath)` |
| 中文文件名漏检 >95 MB / 漏检密钥 | Git 默认把中文名八进制转义，且 `status` 默认不展开新建子目录 | 使用 `git -c core.quotepath=false status --porcelain -uall` 与 `git -c core.quotepath=false ls-files` |
| `sync.ps1` 中文乱码 / 中文引号语法报错 | PowerShell 5.1 按系统代码页读取无 BOM 脚本 | 将 `sync.ps1` 保存为 **UTF-8 with BOM**（`EF BB BF`），`sync.bat` 开头加 `chcp 65001 >nul` |
| `gh` 已登录但 `git push` 仍报错/弹窗 | `credential.helper` 未绑定或 SSH/HTTPS 混用 | 运行 `gh auth setup-git`，并将 `origin` 统一为 `https://` 地址 |
| `fatal: couldn't find remote ref main` | 新建空仓库远端尚无 `main` 分支，却强行 `pull` | 升级至新版 `sync.ps1`（先 `git ls-remote --heads origin $Branch` 判定，空仓跳过拉取） |
| `untracked working tree files would be overwritten by merge` | Windows 大小写不敏感引发未跟踪同名/异大小写冲突 | 先备份冲突文件到仓外 → 移走本地副本 → `git pull --rebase --autostash origin main` → 按远端大小写写回（**禁 `--force`**） |
| `[大小写冲突拦截]` / `[体积拦截]` / `[安全拦截]` | `sync.ps1` 护栏正常生效 | 修正大小写、移出 >95 MB 文件，或核查命中规则（脚本不会回显密钥原文） |
| 正常笔记（如 `llm_token_notes.md`）没同步也不报错 | 旧版 `.gitignore` 含宽泛 `*secret*` / `*token*` / `*credential*` | `.gitignore` 仅留 `*secret*.json` / `*credential*.json` / `*.token`，宽泛名交由脚本显式提醒 |
| Git 无法识别 `.../tree/main/<子目录>` | Git 不能把子目录网页 URL 当 `remote` | 改用 `git sparse-checkout init --cone` + `git sparse-checkout set "<子目录>"` |
| PowerShell CI 断言 `[PASS]` 却退出码 `1` | 子进程预期非零退出码残留在 `$global:LASTEXITCODE` | 断言通过后显式执行 `$global:LASTEXITCODE = 0` |
| `File` 路径以空格开头被误裁 | `$line.Substring(3).Trim()` 去掉了前导空格 | 改为 `$line.Substring(3).TrimEnd()` |

---

## 二、方案二：Windows Gemini 桌面端 Task + GitHub OAuth MCP

| 报错关键词 / 现象 | 根因（1 句） | 一步修复 |
| :--- | :--- | :--- |
| 无 PAT/Header 输入框 / 提示“不支持自动注册” | Windows 桌面端弹窗强制走 OAuth App | 点「复制重定向 URI」→ 新建 GitHub OAuth App → 回填 `Client ID` 与 `Client Secret` |
| 关联成功但对话里找不到 46 项工具 | 旧对话窗口不会自动刷新 MCP 工具 | 确认已点「关联」，然后**新开一个 Task 对话窗口** |
| `401` / 授权失败 | `Client ID`、`Client Secret` 或回调 URL 不匹配 | 逐字核对回调 URL 与弹窗重定向 URI（**勿把密钥截图/发进聊天**） |
| `403` 无写权限 | 当前账号对目标仓库无写入权 | 检查仓库所有者/协作者权限；无需把仓库改为公开 |
| `409` / `422` 冲突 | 更新单文件缺少最新 `sha` 或分支有并发提交 | 重新读取目标分支对应文件的最新 `sha` 后再提交 |
| PDF / Word / 图片 / ZIP 传坏或失败 | MCP 文本接口仅适合 ≤100 KB 纯文本 | 改用**方案一（`sync.bat`）**或**方案三（Google Drive + Actions）** |

---

## 三、方案三：Google Drive + GitHub Actions `rclone` / 本机 `robocopy`

| 报错关键词 / 现象 | 根因（1 句） | 一步修复 |
| :--- | :--- | :--- |
| 全绿但 `Staged 0 file(s)` | 共享列表漏加 **Service Account 邮箱**（API 静默返回空数组） | 在共享弹窗添加 `xxx@...iam.gserviceaccount.com` 为**查看者**（不是个人 Gmail） |
| `Error 403: Google Drive API has not been used...` | 下载 JSON 密钥的 GCP 项目未启用 API | 点开日志内 `activationUrl` → 点 **Enable** → 等 10–30s 重开运行 |
| `密钥名称只能包含字母数字字符...` | 浏览器自动翻译或粘贴混入空格/符号 | 关闭自动翻译手敲 Secret 名，或用 `gh secret set` 一行命令写入 |
| `Missing secret GDRIVE_SA_JSON` / `Invalid GDRIVE_FOLDER_ID format` | Secret 名拼错，或填成了父目录/完整 URL | 双击进 `<仓库名>` 子文件夹，只复制 `/folders/` 后的 33 位 ID |
| **改完 Workflow 点「重新运行（Re-run）」还是红** | **Re-run 永远复用旧版 YAML 快照** | 回 Actions → `Sync from Google Drive` 列表页，点顶部 **「运行工作流（Run workflow）」** 新开一次 |
| 勾了「启用调试日志」仍报拦截失败 | 系统 `##[debug]` 和 `debug_listing=true` 都**不跳过护栏** | 先处理日志指出的违规文件/假 Token，再新开一次运行 |
| `[SUSPECTED_SECRET:GITHUB_TOKEN]` 命中测试代码 | 正则命中 `gh[pousr]_` / `github_pat_` 测试假串 | ① 先确认非真密钥（真密钥立刻吊销）；② 查有无 SHA256 清单锁：**无锁**改动态拼接（`"ghp" + "_" + ...`），**有锁**仅在目标仓 Workflow 加精确 SHA256 单文件豁免 |
| `[SENSITIVE_NAME:...]` / `[CASE_COLLISION...]` / `[PROTECTED_DIR]` / `nested zip` / `exceeded ceiling` | 安全/大小写/Zip Bomb 护栏正常拦截 | 按报错路径移出敏感文件、统一大小写、去掉嵌套 `.zip` 后新开运行 |
| `mirror_delete=true is forbidden` / `cannot be combined with max_age` / `staged file count is 0` | 防误删护栏拦截 | 取消 `mirror_delete`，或仅在非根目录、无 `max_age` 且非空时使用 |
| `G:` 盘容量只显示两百多 GB（实际 5 TB） | Windows 取 `min(云端容量, 缓存盘容量)` | 在 Google Drive 桌面端将缓存迁至机械盘/大空间盘 |
| 下载阶段 >60s 变慢 | `GitHub_Outbox` 堆积了过多历史交付包 | 把已交付旧包移到归档目录，或临时填 `max_age`（如 `24h` / `7d`） |
| `Install rclone` 卡死在 `apt-get` | 旧版 Workflow 依赖 Ubuntu apt 源 | 更新为本仓固定 `rclone v1.76.1` + SHA256 校验版模板 |
| 通道 B `robocopy` 原样拷贝了 `.zip` 未解压 | 通道 A 自动解压 `.zip`，通道 B 仅单向拷贝 | 需自动解压请走通道 A，或先在云盘手动解压 |
| 手机触发后显示 `cancelled` | 在运行详情页误点了取消 | 点完「运行工作流」确认后**直接关 App**，勿点 Cancel |
| 担心 `mcp-server-git` `ext::` 令牌泄露漏洞 | 2026-12-18 `v2.9.0` 修复的是本地 `mcp-server-git` | **不受影响**：三方案均不使用本地 `mcp-server-git`（详见 [SECURITY.md](../../SECURITY.md)） |

---

## 四、新增报错入库格式（给 AI 维护用）

遇到本表未收录的新坑时，只追加 **1 行脱敏记录**（保持单文件短小）：

```markdown
| `<精确报错关键词>` | `<1 句根因>` | `<1 步可直接执行的修复>` |
```
