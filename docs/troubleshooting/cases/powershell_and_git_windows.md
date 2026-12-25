# 案例库 01：Windows PowerShell 5.1 与本地 Git 报错（脱敏通用）

[返回报错总索引](../ERROR_INDEX.md) | [返回中文总览](../../../README.md)

> 本文件按单条「报错 → 根因 → 修复命令 → 预防」拆解，AI 仅在总索引不够用时读取对应小节。

---

## E-PS-01：`Test-Path -LiteralPath` / `Get-Content -LiteralPath` 在含 `[ ]` 目录返回 `False` 或找不到路径

- **真实报错**：`ObjectNotFound`（路径显示带 `` `[12`] `` 转义），或 `Test-Path -LiteralPath $relPath` 返回 `False`
- **根因**：Windows PowerShell 5.1 在**当前工作目录 `$PWD` 本身含 `[ ]` 方括号**时，对**相对路径**使用 `-LiteralPath` 仍可能触发通配符展开，导致 `sync.ps1` 静默跳过体积与密钥扫描。
- **修复**：
  ```powershell
  $fullPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($PSScriptRoot, $relPath.Replace('/', [System.IO.Path]::DirectorySeparatorChar)))
  if ([System.IO.File]::Exists($fullPath)) {
      $item = [System.IO.FileInfo]::new($fullPath)
  }
  ```
- **预防**：脚本内检查文件存在/读写文本优先用 `.NET [System.IO.File]`；切换目录仍用 `Set-Location -LiteralPath`。

## E-PS-02：未用 `-LiteralPath` 切换目录，导致 `git init` 误跑进 `System32`

- **真实报错**：`fatal: not a git repository`、`fatal: --local can only be used inside a git repository`、`Permission denied`（路径落在 `C:/Windows/System32/WindowsPowerShell/v1.0`）
- **根因**：`Set-Location` 不加 `-LiteralPath` 遇到 `[12]` 目录失败后，后续命令仍在默认系统目录执行。
- **修复**：先用 `Set-Location -LiteralPath "<你的真实目录>"` 并核对 `$PWD.ProviderPath`，再运行 `git` 命令。

## E-PS-03：中文文件名 / 新建子目录绕过 `sync.ps1` 扫描

- **真实报错**：含中文名的文件或新文件夹里的敏感文件未被拦截（无报错直接放行）
- **根因**：Git 默认将非 ASCII 路径输出为八进制转义符（`"\344\270..."`），且 `git status --porcelain` 默认把未跟踪新目录折叠为 `?? 新目录/`。
- **修复**：
  ```powershell
  $statusLines = @(git -c core.quotepath=false status --porcelain -uall)
  $tracked     = @(git -c core.quotepath=false ls-files)
  ```

## E-PS-04：`sync.ps1` 中文乱码或中文引号报语法错误

- **真实报错**：控制台乱码，或 `ParserError` 指向中文提示行
- **根因**：Windows PowerShell 5.1 对**无 BOM** 的 UTF-8 脚本按系统本地代码页解析。
- **修复**：用 **UTF-8 with BOM**（字节头 `EF BB BF`）保存 `.ps1`；`sync.bat` 开头保留 `chcp 65001 >nul`；脚本开头设置 `[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)`。

## E-PS-05：`NativeCommandError` / `RemoteException`（Git `LF/CRLF` 警告被当成报错）

- **真实报错**：`NotSpecified: (warning: in the working copy of '...', LF will be replaced by CRLF...) [], RemoteException`
- **根因**：`$ErrorActionPreference = 'Stop'` 搭配 `2>&1` 重定向时，PowerShell 会把 `git.exe` 写到 `stderr` 的正常警告升级为终止异常。
- **修复**：调用外部 `git` / `gh` 命令时保持 `$ErrorActionPreference = 'Continue'`，改为显式检查 `$LASTEXITCODE`。

## E-PS-06：PowerShell 中使用 Bash `<< 'PYEOF'` 报错

- **真实报错**：`MissingFileSpecification` / 语法解析失败
- **根因**：Windows PowerShell 不支持 Bash heredoc（`<<`）。
- **修复**：改用单引号 here-string 管道传给 Python：
  ```powershell
  @'
  print("hello")
  '@ | python -
  ```

## E-PS-07：以空格开头的未加引号文件名被裁掉

- **真实报错**：`status` 扫描时找不到 `" leading.md"`
- **根因**：`$line.Substring(3).Trim()` 会连前导空格一起去掉。
- **修复**：改为 `$line.Substring(3).TrimEnd()`。

## E-PS-08：自动化测试运行 `sync.ps1` 卡死在 `Read-Host`

- **真实报错**：后台命令长期无输出、不退出
- **根因**：工作区存在未跟踪文件，安全扫描通过后脚本停在 `Read-Host '请输入提交说明'` 等待标准输入。
- **修复**：非交互测试时通过管道喂入输入：`"" | powershell.exe -NoProfile -ExecutionPolicy Bypass -File sync.ps1`（或传入 `"test commit`n" | ...`）。

## E-PS-09：`robocopy` 末尾反斜杠转义引号 / 退出码 `1–7` 被误判失败

- **真实报错**：`robocopy` 参数错乱，或明明拷贝成功却中止后续 `git push`
- **根因**：Windows 命令行把 `"D:\path\"` 解析成转义引号；且 `robocopy` 返回 `0–7` 都属于正常（如 `1`/`3` 代表有文件复制），`>= 8` 才算错误。
- **修复**：对非盘符根目录执行 `.TrimEnd('\')`；判定 `if ($RoboExit -ge 8) { exit $RoboExit }` 并在之后重置 `$global:LASTEXITCODE = 0`。

## E-PS-10：`vssadmin list shadowstorage` 报权限不足

- **真实报错**：`You don't have the correct permissions to run this command.`
- **根因**：查询系统卷影副本空间需要管理员权限。
- **修复**：右键开始菜单 → 打开「终端（管理员）」再运行 `vssadmin list shadowstorage`。

## E-GIT-01：`gh` 已登录但 `git push` 仍弹窗或失败

- **真实报错**：反复提示登录或鉴权失败
- **根因**：`git config credential.helper` 未绑定 `gh`，或 SSH 与 HTTPS 混用。
- **修复**：运行 `gh auth setup-git`，并确保 `git remote -v` 使用 `https://github.com/<owner>/<repo>.git`。

## E-GIT-02：`fatal: couldn't find remote ref main`（空仓首次推送）

- **真实报错**：`git pull --rebase origin main` 直接失败
- **根因**：新建空仓库远端尚未创建 `main` 分支。
- **修复**：升级至新版 `sync.ps1`——拉取前先用 `git ls-remote --heads origin $Branch` 判定，无远端分支时跳过拉取并直接 `git push -u origin $Branch`。

## E-GIT-03：`error: failed to push some refs ... (fetch first)` / `non-fast-forward`

- **真实报错**：推送被拒，提示远端已有本地没有的新提交
- **根因**：另一端（如手机 GitHub Actions、MCP 或网页端）先产生了新提交。
- **修复**：先 `git pull --rebase origin main`，再 `git push origin main`（**严禁 `git push --force`**）。

## E-GIT-04：`untracked working tree files would be overwritten by merge`

- **真实报错**：`git pull` 报错拒绝合并
- **根因**：GitHub 区分大小写而 Windows 不区分，远端文件（如 `AGENT_GUIDE.md`）与本地未跟踪异大小写副本（如 `agent_guide.md`）冲突。
- **修复**：① 备份冲突文件到仓库外；② 移走本地未跟踪冲突文件；③ `git pull --rebase --autostash origin main`；④ 如需保留修改，按远端一致的大小写写回再推送。

## E-GIT-05：`.gitignore` 过于宽泛导致正常笔记被“静默跳过”

- **真实报错**：无任何报错，但 `llm_token_notes.md` / `secret_chapter.md` 始终没进仓库
- **根因**：`.gitignore` 写了 `*secret*` / `*token*` / `*credential*`。
- **修复**：`.gitignore` 仅精准忽略 `*secret*.json`、`*credential*.json`、`*.token` 及 `.env*`/`*.pem`/`*.key`；宽泛关键词交给 `sync.ps1` 显式标红提醒。

## E-GIT-06：把仓库子目录网页 URL（`/tree/main/<subdir>`）当 `git remote`

- **真实报错**：`repository not found` 或协议/路径错误
- **根因**：Git 不支持直接把子目录网页 URL 作为远程仓库地址。
- **修复**：使用稀疏检出：
  ```powershell
  git clone --no-checkout https://github.com/<owner>/<repo>.git
  Set-Location -LiteralPath "<repo>"
  git sparse-checkout init --cone
  git sparse-checkout set "<目标子目录>"
  git checkout main
  ```
