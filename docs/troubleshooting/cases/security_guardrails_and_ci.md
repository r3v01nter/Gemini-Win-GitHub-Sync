# 案例库 04：安全护栏、CI 自检与工具链报错（脱敏通用）

[返回报错总索引](../ERROR_INDEX.md) | [返回中文总览](../../../README.md)

---

## E-SEC-01：测试代码里的“假 Token”触发 `[SUSPECTED_SECRET:GITHUB_TOKEN]`

- **真实报错**：`Sync blocked by security/size/case guardrails: [SUSPECTED_SECRET:GITHUB_TOKEN] .../tests/xxx.py`
- **排查流程**：
  1. **先辨真假**（严禁把原文发给 AI）：若是真实 Token，**立即去 GitHub 吊销**；若确认是测试假串（如 `ghp_TestOnly...`），进入第 2 步。
  2. **先查是否有 SHA256 清单锁**：
     - **无清单锁**：将测试串改成动态拼接（如 `"ghp" + "_" + "Z" * 24`）。
     - **有清单锁（不能改原包字节）**：只在**该目标仓库自己**的 Workflow 中加入精确匹配完整 SHA256 的单文件豁免（文件改 1 个字节豁免即自动失效），**不要**放宽开源模板仓通用规则。
  3. 修复 Workflow 后，务必点顶部 **「Run workflow」** 新开运行（不要点旧红标里的 Re-run）。

## E-SEC-02：护栏报错 `[SENSITIVE_NAME]` / `[CASE_COLLISION]` / `[PROTECTED_DIR]` / `nested zip` / `exceeded ceiling`

- **根因**：安全护栏正常拦截（敏感文件名、Windows 大小写撞名、ZIP 内含 `.git`/`.github`、嵌套 `.zip`、或真实流式解压超 500 MB Zip Bomb 上限 / 路径穿越 `../` / `..\` / `C:`）。
- **修复**：按报错提示的**相对路径**在中转目录清理对应条目或解压重打包，然后新开运行。

## E-SEC-03：安全疑问：`mcp-server-git` `ext::` 令牌泄露漏洞是否影响本仓库？

- **结论**：**不受影响**。2026-12-18 发布的 MCP 参考服务器 `v2.9.0` 修复的是**本地 `mcp-server-git`** 的 `git_remote` 脱敏漏洞（影响 2026.11.4–2026.12.11）。本仓库三方案分别使用 `git.exe` + `gh`、GitHub 官方托管远程 MCP、GitHub Actions + `rclone`，均不使用本地 `mcp-server-git`。详见 [SECURITY.md](../../../SECURITY.md)。

## E-SEC-04：公开 Actions 日志泄露文件名清单

- **现象**：未开启排障时日志里打印了 `rclone lsf -R` 或 `git commit` 的 `create mode <文件名>`
- **修复**：默认删除 `rclone lsf -R`（改用 `rclone size`），并使用 `git commit -q` / `git push -q`；仅在显式勾选 `debug_listing=true` 时才列出文件名。

## E-CI-01：`[FAIL] secret-cross-chunk`（正则 `\b` 单词边界夹具 Bug）

- **真实报错**：测试跨分块密钥扫描时断言失败
- **根因**：测试夹具里 `"p" * N` 直接紧贴 `ghp_`，字母 `p` 紧接 `g` 破坏了正则 `\b` 单词边界。
- **修复**：在填充字符串与假 Token 之间插入空白分隔符（`"p" * (1024 * 1024 - 9) + " " + fake_gh`）。

## E-CI-02：PowerShell CI 回归测试打印 `[PASS]` 却仍退出码 `1`

- **真实报错**：`[PASS] sync.ps1 blocked fake secret ...` 后紧跟 `Process completed with exit code 1.`
- **根因**：预期返回 `1` 的测试子进程残留了 `$global:LASTEXITCODE = 1`，PowerShell 步骤把它当成自身退出码。
- **修复**：断言通过后显式执行 `$global:LASTEXITCODE = 0`。

## E-CI-03：`[BROKEN_LINK]` / `[MISSING_BOM]` / `[PYEOF_PARSE]`

- **`[BROKEN_LINK]`**：文件移动（如 `git mv` 进 `docs/plans/`）后相对链接层级变了 → 更新为 `../../...`，并注意大小写与 GitHub Linux 完全一致。
- **`[MISSING_BOM]`**：编辑器重存 `.ps1` 时丢掉了 `EF BB BF` 文件头 → 重新以 UTF-8 with BOM 保存。
- **`[PYEOF_PARSE]`**：`repo-check.yml` 扫描时匹配到了自身脚本里的 `"PYEOF"` 字符串 → 校验 YAML 结构后跳过 `repo-check.yml` 自身的 `PYEOF` 正则提取。

## E-CI-04：`ModuleNotFoundError: No module named 'yaml'`（本机 Python 缺 `PyYAML`）

- **真实报错**：在本机运行 YAML 校验脚本时报错
- **根因**：本机 Python 未安装 `PyYAML`（GitHub Ubuntu Runner 默认已装）。
- **修复**：本机可运行 `pip install pyyaml`，或直接以 pushed 后 `Repository Self-Check` CI 结果为准。

## E-CI-05：SVG 示意图底部文字被边框切掉 / `gh api` Base64 解码比对错位

- **SVG 裁切**：中文字体与等宽字母下行部（`g`/`p`）在不同系统行高略大 → 用 Edge/Chrome 无头截图渲染成 PNG 实看，留足框高与上下边距（例如 `50px → 68px`）。
- **Base64 比对错位**：`gh api .../contents/...` 返回的 `content` 带换行符 → 解码前先执行 `-replace '\s', ''` 再 `FromBase64String`。

## E-CI-06：GitHub Actions `windows-latest` 的 `shell: powershell` 内联中文乱码报语法错

- **真实报错**：`The string is missing the terminator: "`（英文 Windows Runner 上指向含中文字面量的行）
- **根因**：GitHub Actions 生成的临时 `.ps1` 脚本（`D:\a\_temp\*.ps1`）不带 UTF-8 BOM，英文系统 PowerShell 5.1 按 CP1252 解析导致中文损坏吞掉引号。
- **修复**：内联 YAML 测试脚本保持纯 ASCII，用 `[regex]::Unescape('\u65b0\u76ee\u5f55')` 等转义构造中文测试路径（仓库里真正提交的 `.ps1` 文件保持 UTF-8 with BOM 即可正常执行）。
