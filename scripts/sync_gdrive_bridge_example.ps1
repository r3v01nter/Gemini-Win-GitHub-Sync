# ==============================================================================
# Google Drive 中转目录 -> 本地独立 Git 仓库 单向增量桥接示例（PowerShell 5.1 兼容）
# 编码要求：必须保存为 UTF-8 with BOM，确保 Windows PowerShell 5.1 正确解析中文路径
# 铁律：严禁将 .git 目录放入 G: 盘；本脚本仅从 G: 盘单向增量拷贝到本地仓库
# 说明：本桥接片段仅做 >95 MB 体积检查与 /XF 文件名排除；密钥正文扫描与 Windows 大小写撞名检查由后续 sync.ps1 统一执行（请务必搭配新版 sync.ps1 使用）
# 用法：将本段代码粘贴到现有 sync.ps1 的 git add / commit / push 逻辑之前
# ==============================================================================

# 1. 基础路径配置（按需修改为你的实际项目名称与目标子目录）
$ProjectFolderName = "<项目名>"                    # 例如: Gemini-Win-GitHub-Sync
$LocalRepoRoot     = "D:\Projects\<项目路径>"       # 支持含 [12] 方括号路径
$TargetSubdir      = ""                            # 可选，如 "inbox\gemini\待交付"；留空则同步至仓库根目录

# 自动兼容 Google Drive 中文界面与英文界面根目录
$CandidateOutboxRoots = @(
    "G:\我的云端硬盘\GitHub_Outbox",
    "G:\My Drive\GitHub_Outbox"
)
$GDriveOutboxRoot = $CandidateOutboxRoots | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1

# 安全防呆：严禁目标仓库位于 G: 盘
$LocalRepoRootClean = $LocalRepoRoot.TrimEnd('\')
if ($LocalRepoRootClean -match '^[Gg]:$') {
    Write-Host "[阻断] 严禁将本地 Git 仓库放在 G: 盘根目录，请修改 `$LocalRepoRoot 后重试。" -ForegroundColor Red
    exit 1
}
if ($LocalRepoRootClean -match '^[Gg]:\\') {
    Write-Host "[阻断] 严禁将本地 Git 仓库放在 G: 盘，请修改 `$LocalRepoRoot 后重试。" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path -LiteralPath (Join-Path -Path $LocalRepoRootClean -ChildPath ".git"))) {
    Write-Host "[错误] 目标路径不是有效的本地 Git 仓库：$LocalRepoRootClean" -ForegroundColor Red
    exit 1
}

# 2. 检查 G: 盘挂载与中转目录可用性（离线时仅跳过桥接，不阻断后续本机 Git 推送）
$SkipGDriveBridge = $false
if (-not (Test-Path -LiteralPath "G:\")) {
    Write-Host "[提示] 未检测到 G: 盘（Google Drive 桌面版可能未启动或处于离线状态）。" -ForegroundColor Yellow
    Write-Host "       已跳过云端硬盘桥接，将继续执行本机已有改动的同步。" -ForegroundColor Yellow
    $SkipGDriveBridge = $true
} elseif ([string]::IsNullOrWhiteSpace($GDriveOutboxRoot)) {
    Write-Host "[提示] 未找到 GitHub_Outbox 目录（已检查 G:\我的云端硬盘 与 G:\My Drive）。" -ForegroundColor Yellow
    Write-Host "       已跳过云端硬盘桥接，将继续执行本机已有改动的同步。" -ForegroundColor Yellow
    $SkipGDriveBridge = $true
}

if (-not $SkipGDriveBridge) {
    $SourceDir = (Join-Path -Path $GDriveOutboxRoot -ChildPath $ProjectFolderName).TrimEnd('\')
    if ([string]::IsNullOrWhiteSpace($TargetSubdir)) {
        $DestDir = $LocalRepoRootClean
    } else {
        $DestDir = (Join-Path -Path $LocalRepoRootClean -ChildPath $TargetSubdir).TrimEnd('\')
    }

    if (-not (Test-Path -LiteralPath $SourceDir)) {
        Write-Host "[提示] 未找到中转子目录：$SourceDir" -ForegroundColor Yellow
        Write-Host "       已跳过云端硬盘桥接，将继续执行本机已有改动的同步。" -ForegroundColor Yellow
    } else {
        if (-not (Test-Path -LiteralPath $DestDir)) {
            New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
        }

        # 3. 推送前本地体积检查（跳过将被排除的目录/快捷方式，拦截 >95 MB 的真实待同步文件）
        $MaxBytes = 95MB
        $ExcludedDirRegex = '(\\|/)(\.git|\.github|\.vs|\.vscode|node_modules|__pycache__)(\\|/|$)'
        $ExcludedExt = @('.gdoc', '.gsheet', '.gslides', '.tmp')
        $OversizedFiles = @(Get-ChildItem -LiteralPath $SourceDir -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
            $_.FullName -notmatch $ExcludedDirRegex -and
            ($ExcludedExt -notcontains $_.Extension.ToLowerInvariant()) -and
            $_.Length -gt $MaxBytes
        })

        if ($OversizedFiles.Count -gt 0) {
            Write-Host "[阻断] 中转目录中存在超过 95 MB 的待同步文件，已中止同步：" -ForegroundColor Red
            foreach ($f in $OversizedFiles) {
                Write-Host ("  - {0} ({1:N2} MB)" -f $f.FullName, ($f.Length / 1MB)) -ForegroundColor Red
            }
            exit 1
        }

        # 4. 使用 robocopy 执行单向增量同步（严禁使用 /MIR 或 /PURGE，避免误删本地仓库文件）
        #    注意：路径末尾已去除了反斜杠，防止 Windows 命令行把 \" 解析为转义引号
        $RobocopyArgs = @(
            $SourceDir,
            $DestDir,
            "/E",
            "/XO",
            "/FFT",
            "/R:2",
            "/W:2",
            "/NP",
            "/XD", ".git", ".github", ".vs", ".vscode", "node_modules", "__pycache__",
            "/XF", ".gitignore", "sync.bat", "sync.ps1",
                   ".env", ".env.*", "*.pem", "*.key", "id_rsa*", "*.pfx",
                   "auth.json", "*secret*", "*token*", "*credential*",
                   "desktop.ini", "Thumbs.db", ".DS_Store", "*.tmp",
                   "*.gdoc", "*.gsheet", "*.gslides"
        )

        Write-Host "[同步] 正在从 Google Drive 中转目录增量拷贝到本地仓库..." -ForegroundColor Cyan
        Write-Host "  源目录: $SourceDir"
        Write-Host "  目标目录: $DestDir"

        & robocopy @RobocopyArgs
        $RoboExit = $LASTEXITCODE

        # robocopy 退出码规则：0~7 均为正常（0=无变更，1=有文件复制），>=8 才表示发生错误
        if ($RoboExit -ge 8) {
            Write-Host "[错误] robocopy 执行失败，退出码：$RoboExit。请检查网络或文件占用情况。" -ForegroundColor Red
            exit $RoboExit
        }

        # 重置退出码，防止后续脚本误判 robocopy 的 1~7 为失败
        $global:LASTEXITCODE = 0
        Write-Host "[完成] Google Drive -> 本地仓库单向增量同步成功（robocopy 退出码：$RoboExit）。" -ForegroundColor Green
    }
}

# 后续衔接你现有的 git add -A / commit / pull --rebase / push 逻辑...