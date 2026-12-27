param(
    [switch]$VerifyStagedOnly,
    [switch]$DryRun,
    [string]$Branch = ''
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
[Console]::InputEncoding = [System.Text.UTF8Encoding]::new($false)

$MaxFileSizeBytes = 95MB
$ChunkChars = 524288
$ChunkOverlap = 1024
$InMemoryBlobLimit = 4MB

# 与方案三完全对齐的高精度敏感文件名规则（避免误伤 token_budget.md / tokenizer.py / Secret_Realm.md 等正常文档与代码）
$SensitivePatterns = @(
    '^\.env$',
    '^\.env\.(?!(?:example|sample|template)$).+$',
    '^auth\.json$',
    '\.pem$',
    '\.key$',
    '^id_rsa',
    '^id_ed25519',
    '^id_ecdsa',
    '^id_dsa',
    '\.pfx$',
    '\.p12$',
    '\.jks$',
    '\.keystore$',
    '\.kdbx$',
    '^\.npmrc$',
    '^\.pypirc$',
    '^\.netrc$',
    '^\.htpasswd$',
    '^kubeconfig',
    '^client_secret.*\.json$',
    '^service[-_]?account.*\.json$',
    '(?:^|[-_.])sa[-_]?key.*\.json$',
    '^(?:credentials|secrets?|tokens?)\.(?:json|ya?ml|toml|ini|txt|env|xml|cfg)$'
)

# 与方案三一致的高置信度密钥正文正则（跳过 <PAT> 等占位符，绝不回显密钥原文）
$SecretRules = @(
    @{ Name = 'GITHUB_TOKEN';    Regex = '\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})' },
    @{ Name = 'GOOGLE_API_KEY';  Regex = '\bAIza[0-9A-Za-z_-]{20,}' },
    @{ Name = 'API_KEY_SK';      Regex = '\bsk-[A-Za-z0-9_-]{20,}' },
    @{ Name = 'AWS_ACCESS_KEY';  Regex = '\bAKIA[0-9A-Z]{16}\b' },
    @{ Name = 'PRIVATE_KEY';     Regex = '-----BEGIN (?:[A-Z0-9 ]+ )?PRIVATE KEY-----' },
    @{ Name = 'GCP_SA_JSON';     Regex = '"type"\s*:\s*"service_account"[\s\S]{0,600}"private_key"\s*:\s*"-----BEGIN' },
    @{ Name = 'JWT';             Regex = '\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b' },
    @{ Name = 'BEARER_TOKEN';    Regex = '\bBearer\s+[A-Za-z0-9\-._~+/]{20,}=*' },
    @{ Name = 'DB_URL_PASSWORD'; Regex = '\b(?:postgres|postgresql|mysql|mariadb|mongodb(?:\+srv)?|redis|rediss)://[^:\s/]+:[^@\s<>{}]{4,}@' }
)

function Format-WindowsArgument {
    param([string]$Arg)
    if ($null -eq $Arg -or $Arg.Length -eq 0) { return '""' }
    if ($Arg -notmatch '[\s"]') { return $Arg }
    $sb = New-Object System.Text.StringBuilder
    $null = $sb.Append('"')
    $backslashes = 0
    for ($i = 0; $i -lt $Arg.Length; $i++) {
        $ch = $Arg[$i]
        if ($ch -eq '\') {
            $backslashes++
        } elseif ($ch -eq '"') {
            $null = $sb.Append('\', ($backslashes * 2) + 1)
            $null = $sb.Append('"')
            $backslashes = 0
        } else {
            if ($backslashes -gt 0) {
                $null = $sb.Append('\', $backslashes)
                $backslashes = 0
            }
            $null = $sb.Append($ch)
        }
    }
    if ($backslashes -gt 0) {
        $null = $sb.Append('\', $backslashes * 2)
    }
    $null = $sb.Append('"')
    return $sb.ToString()
}

function Invoke-GitBytesStdout {
    param([string[]]$ArgList)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'git'
    $psi.Arguments = ($ArgList | ForEach-Object { Format-WindowsArgument -Arg $_ }) -join ' '
    $psi.WorkingDirectory = $PSScriptRoot
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $proc = [System.Diagnostics.Process]::Start($psi)
    $ms = New-Object System.IO.MemoryStream
    try {
        $proc.StandardOutput.BaseStream.CopyTo($ms)
        $errText = $proc.StandardError.ReadToEnd()
        $proc.WaitForExit()
        if ($proc.ExitCode -ne 0) {
            throw "git command failed (exit $($proc.ExitCode)): $errText"
        }
        return $ms.ToArray()
    } finally {
        $ms.Dispose()
    }
}

function Read-NullDelimitedGitStrings {
    param([string[]]$ArgList)
    $bytes = Invoke-GitBytesStdout -ArgList $ArgList
    if ($bytes.Length -eq 0) { return @() }
    $utf8 = [System.Text.UTF8Encoding]::new($false)
    $text = $utf8.GetString($bytes)
    return @($text.Split([char]0) | Where-Object { $_.Length -gt 0 })
}

function Resolve-TargetBranch {
    param([string]$Requested)
    if (-not [string]::IsNullOrWhiteSpace($Requested)) {
        return $Requested.Trim()
    }
    $head = (git symbolic-ref --quiet --short HEAD 2>$null | Out-String).Trim()
    $global:LASTEXITCODE = 0
    if (-not [string]::IsNullOrWhiteSpace($head)) {
        return $head
    }
    $cfgDefault = (git config --get init.defaultBranch 2>$null | Out-String).Trim()
    $global:LASTEXITCODE = 0
    if (-not [string]::IsNullOrWhiteSpace($cfgDefault)) {
        return $cfgDefault
    }
    return 'main'
}

function Test-SensitiveFileName {
    param([string]$FileName)
    foreach ($pattern in $SensitivePatterns) {
        if ($FileName -imatch $pattern) {
            return $pattern
        }
    }
    return $null
}

function Test-KnownBinaryHeader {
    param([byte[]]$Head)
    if ($Head.Length -lt 4) { return $false }
    # PNG, JPEG, GIF, PDF, ZIP/Office(PK), GZIP, 7z, RAR, SQLite, ELF, PE/MZ, WASM, RIFF(WEBP/WAV), OGG, MP3(ID3)
    if ($Head.Length -ge 8 -and $Head[0] -eq 0x89 -and $Head[1] -eq 0x50 -and $Head[2] -eq 0x4E -and $Head[3] -eq 0x47 -and $Head[4] -eq 0x0D -and $Head[5] -eq 0x0A -and $Head[6] -eq 0x1A -and $Head[7] -eq 0x0A) { return $true }
    if ($Head[0] -eq 0xFF -and $Head[1] -eq 0xD8 -and $Head[2] -eq 0xFF) { return $true }
    if ($Head[0] -eq 0x47 -and $Head[1] -eq 0x49 -and $Head[2] -eq 0x46 -and $Head[3] -eq 0x38) { return $true }
    if ($Head.Length -ge 5 -and $Head[0] -eq 0x25 -and $Head[1] -eq 0x50 -and $Head[2] -eq 0x44 -and $Head[3] -eq 0x46 -and $Head[4] -eq 0x2D) { return $true }
    if ($Head[0] -eq 0x50 -and $Head[1] -eq 0x4B -and ($Head[2] -eq 0x03 -or $Head[2] -eq 0x05 -or $Head[2] -eq 0x07)) { return $true }
    if ($Head[0] -eq 0x1F -and $Head[1] -eq 0x8B) { return $true }
    if ($Head.Length -ge 6 -and $Head[0] -eq 0x37 -and $Head[1] -eq 0x7A -and $Head[2] -eq 0xBC -and $Head[3] -eq 0xAF -and $Head[4] -eq 0x27 -and $Head[5] -eq 0x1C) { return $true }
    if ($Head.Length -ge 6 -and $Head[0] -eq 0x52 -and $Head[1] -eq 0x61 -and $Head[2] -eq 0x72 -and $Head[3] -eq 0x21 -and $Head[4] -eq 0x1A -and $Head[5] -eq 0x07) { return $true }
    if ($Head[0] -eq 0x7F -and $Head[1] -eq 0x45 -and $Head[2] -eq 0x4C -and $Head[3] -eq 0x46) { return $true }
    if ($Head[0] -eq 0x4D -and $Head[1] -eq 0x5A) { return $true }
    if ($Head[0] -eq 0x00 -and $Head[1] -eq 0x61 -and $Head[2] -eq 0x73 -and $Head[3] -eq 0x6D) { return $true }
    if ($Head[0] -eq 0x52 -and $Head[1] -eq 0x49 -and $Head[2] -eq 0x46 -and $Head[3] -eq 0x46) { return $true }
    if ($Head[0] -eq 0x4F -and $Head[1] -eq 0x67 -and $Head[2] -eq 0x67 -and $Head[3] -eq 0x53) { return $true }
    if ($Head[0] -eq 0x49 -and $Head[1] -eq 0x44 -and $Head[2] -eq 0x33) { return $true }
    if ($Head.Length -ge 16 -and [System.Text.Encoding]::ASCII.GetString($Head, 0, 15) -eq 'SQLite format 3') { return $true }
    if ($Head.Length -ge 8 -and [System.Text.Encoding]::ASCII.GetString($Head, 4, 4) -eq 'ftyp') { return $true }
    return $false
}

function Get-FileTextEncoding {
    param([byte[]]$Head)
    if ($Head.Length -ge 2 -and $Head[0] -eq 0xFF -and $Head[1] -eq 0xFE) { return [System.Text.Encoding]::Unicode }
    if ($Head.Length -ge 2 -and $Head[0] -eq 0xFE -and $Head[1] -eq 0xFF) { return [System.Text.Encoding]::BigEndianUnicode }
    if ($Head.Length -ge 3 -and $Head[0] -eq 0xEF -and $Head[1] -eq 0xBB -and $Head[2] -eq 0xBF) { return [System.Text.UTF8Encoding]::new($false) }
    if ($Head.Length -ge 4 -and ($Head.Length % 2 -eq 0)) {
        $evenZero = 0; $oddZero = 0
        for ($i = 0; $i -lt $Head.Length; $i += 2) {
            if ($Head[$i] -eq 0) { $evenZero++ }
            if ($Head[$i + 1] -eq 0) { $oddZero++ }
        }
        $half = $Head.Length / 2.0
        if ($oddZero -gt ($half * 0.6) -and $evenZero -lt ($half * 0.1)) { return [System.Text.Encoding]::Unicode }
        if ($evenZero -gt ($half * 0.6) -and $oddZero -lt ($half * 0.1)) { return [System.Text.Encoding]::BigEndianUnicode }
    }
    # 仅跳过已知二进制容器魔数，或 NUL 占比 > 10% 的真二进制文件（防止在文本开头掺单个 \x00 绕过扫描）
    if (Test-KnownBinaryHeader -Head $Head) { return $null }
    $zeroCount = 0
    foreach ($b in $Head) {
        if ($b -eq 0) { $zeroCount++ }
    }
    if ($Head.Length -gt 0 -and $zeroCount -gt ($Head.Length * 0.10)) { return $null }
    return [System.Text.UTF8Encoding]::new($false)
}

function Find-SecretRulesInStream {
    param([System.IO.Stream]$Stream)
    $hits = New-Object System.Collections.Generic.List[string]
    $headBuf = New-Object byte[] 8192
    $headRead = $Stream.Read($headBuf, 0, $headBuf.Length)
    if ($headRead -le 0) { return @() }
    $headSlice = New-Object byte[] $headRead
    [Array]::Copy($headBuf, $headSlice, $headRead)
    $enc = Get-FileTextEncoding -Head $headSlice
    if ($null -eq $enc) { return @() }

    $Stream.Position = 0
    $sr = New-Object System.IO.StreamReader($Stream, $enc, $true, 65536, $true)
    $charBuf = New-Object char[] $ChunkChars
    $tail = ''
    try {
        while ($true) {
            $readCount = $sr.Read($charBuf, 0, $charBuf.Length)
            if ($readCount -le 0) { break }
            # 直接构造托管字符串，避免 PS 5.1 下 $charBuf[0..N] 装箱 52 万个 char 导致卡顿与暴涨内存
            $chunkStr = [System.String]::new($charBuf, 0, $readCount)
            $text = $tail + $chunkStr
            foreach ($rule in $SecretRules) {
                if (-not $hits.Contains($rule.Name) -and [regex]::IsMatch($text, $rule.Regex)) {
                    $hits.Add($rule.Name)
                }
            }
            if ($text.Length -gt $ChunkOverlap) {
                $tail = $text.Substring($text.Length - $ChunkOverlap)
            } else {
                $tail = $text
            }
        }
    } finally {
        $sr.Dispose()
    }
    return $hits.ToArray()
}

function Find-SecretRulesInFile {
    param([string]$LiteralFilePath)
    $fs = [System.IO.File]::Open($LiteralFilePath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        return @(Find-SecretRulesInStream -Stream $fs)
    } finally {
        $fs.Dispose()
    }
}

function Open-GitCatFileBatch {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'git'
    $psi.Arguments = 'cat-file --batch'
    $psi.WorkingDirectory = $PSScriptRoot
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    return [System.Diagnostics.Process]::Start($psi)
}

function Close-GitCatFileBatch {
    param([System.Diagnostics.Process]$Proc)
    if ($null -eq $Proc) { return }
    try {
        if (-not $Proc.HasExited) {
            try { $Proc.StandardInput.BaseStream.Close() } catch {}
            if (-not $Proc.WaitForExit(3000)) {
                $Proc.Kill()
            }
        }
    } finally {
        $Proc.Dispose()
    }
}

function Read-StagedBlobFromBatch {
    param(
        [System.Diagnostics.Process]$Proc,
        [string]$RepoPath
    )
    if ($RepoPath.IndexOf([char]10) -ge 0 -or $RepoPath.IndexOf([char]13) -ge 0) {
        throw "Unsupported newline character in staged path (fail-closed): $RepoPath"
    }
    $utf8 = [System.Text.UTF8Encoding]::new($false)
    $specBytes = $utf8.GetBytes(":$RepoPath`n")
    $stdin = $Proc.StandardInput.BaseStream
    $stdin.Write($specBytes, 0, $specBytes.Length)
    $stdin.Flush()

    $stdout = $Proc.StandardOutput.BaseStream
    $hdrBytes = New-Object System.Collections.Generic.List[byte]
    while ($true) {
        $b = $stdout.ReadByte()
        if ($b -lt 0) { throw "Unexpected EOF reading git cat-file header for: $RepoPath" }
        if ($b -eq 10) { break }
        $hdrBytes.Add([byte]$b)
    }
    $header = $utf8.GetString($hdrBytes.ToArray()).TrimEnd([char]13)
    if ($header -match '\smissing$' -or $header -match '\sambiguous$') {
        throw "Staged object unavailable ($header) for: $RepoPath"
    }
    $hdrParts = $header -split ' '
    if ($hdrParts.Count -lt 3 -or $hdrParts[1] -ne 'blob') {
        throw "Unexpected staged object header '$header' for: $RepoPath"
    }
    $blobSize = 0L
    if (-not [long]::TryParse($hdrParts[2], [ref]$blobSize) -or $blobSize -lt 0) {
        throw "Invalid staged blob size '$($hdrParts[2])' for: $RepoPath"
    }

    $buf = New-Object byte[] 65536
    if ($blobSize -gt $MaxFileSizeBytes) {
        # 丢弃超大 blob 流与末尾 LF，保持常驻批处理协议同步
        $remaining = $blobSize
        while ($remaining -gt 0) {
            $toRead = [int][Math]::Min([long]$buf.Length, $remaining)
            $got = $stdout.Read($buf, 0, $toRead)
            if ($got -le 0) { throw "Short read draining oversized blob for: $RepoPath" }
            $remaining -= $got
        }
        $null = $stdout.ReadByte()
        return @{ Size = $blobSize; Hits = @(); TooLarge = $true }
    }

    # 小于等于 4 MB 直接在内存中扫描，避免数百个临时文件触发 Windows Defender 反复查杀
    if ($blobSize -le $InMemoryBlobLimit) {
        $ms = New-Object System.IO.MemoryStream([int]$blobSize)
        try {
            $remaining = $blobSize
            while ($remaining -gt 0) {
                $toRead = [int][Math]::Min([long]$buf.Length, $remaining)
                $got = $stdout.Read($buf, 0, $toRead)
                if ($got -le 0) { throw "Short read on staged blob ($remaining bytes missing) for: $RepoPath" }
                $ms.Write($buf, 0, $got)
                $remaining -= $got
            }
            $lf = $stdout.ReadByte()
            if ($lf -lt 0) { throw "Unexpected EOF after staged blob payload for: $RepoPath" }
            $ms.Position = 0
            $hits = @(Find-SecretRulesInStream -Stream $ms)
            return @{ Size = $blobSize; Hits = $hits; TooLarge = $false }
        } finally {
            $ms.Dispose()
        }
    }

    # 超过 4 MB 才落盘到临时文件做流式分块扫描
    $tmpPath = [System.IO.Path]::GetTempFileName()
    try {
        $outFs = [System.IO.File]::Open($tmpPath, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        try {
            $remaining = $blobSize
            while ($remaining -gt 0) {
                $toRead = [int][Math]::Min([long]$buf.Length, $remaining)
                $got = $stdout.Read($buf, 0, $toRead)
                if ($got -le 0) { throw "Short read on staged blob ($remaining bytes missing) for: $RepoPath" }
                $outFs.Write($buf, 0, $got)
                $remaining -= $got
            }
        } finally {
            $outFs.Dispose()
        }
        $lf = $stdout.ReadByte()
        if ($lf -lt 0) { throw "Unexpected EOF after staged blob payload for: $RepoPath" }
        $hits = @(Find-SecretRulesInFile -LiteralFilePath $tmpPath)
        return @{ Size = $blobSize; Hits = $hits; TooLarge = $false }
    } finally {
        if ([System.IO.File]::Exists($tmpPath)) {
            [System.IO.File]::Delete($tmpPath)
        }
    }
}

function Parse-PorcelainZStatus {
    $tokens = Read-NullDelimitedGitStrings -ArgList @('-c', 'core.quotepath=false', 'status', '--porcelain', '-z', '-uall')
    $entries = New-Object System.Collections.Generic.List[hashtable]
    $idx = 0
    while ($idx -lt $tokens.Count) {
        $entry = $tokens[$idx]; $idx++
        if ($entry.Length -lt 4) { continue }
        $xy = $entry.Substring(0, 2)
        $path = $entry.Substring(3)
        if ($xy[0] -eq 'R' -or $xy[0] -eq 'C' -or $xy[1] -eq 'R' -or $xy[1] -eq 'C') {
            if ($idx -lt $tokens.Count) {
                $origPath = $tokens[$idx]; $idx++
                $entries.Add(@{ XY = $xy; Path = $path.Replace('\', '/'); OrigPath = $origPath.Replace('\', '/') })
                continue
            }
        }
        $entries.Add(@{ XY = $xy; Path = $path.Replace('\', '/'); OrigPath = $null })
    }
    return $entries
}

function Test-StagedIndexGuard {
    param([hashtable]$ApprovedDeleted = @{})
    $stagedSensitive = @()
    $stagedSecrets = @()
    $stagedLarge = @()
    $stagedCase = @()
    $stagedUnapprovedDeleted = @()
    $stagedLower = @{}
    $indexTrackedLower = @{}
    $batchProc = $null

    try {
        $tokens = Read-NullDelimitedGitStrings -ArgList @('-c', 'core.quotepath=false', 'diff', '-z', '--cached', '--name-status')
        if ($tokens.Count -eq 0) {
            return @{ Status = 'EMPTY'; UnapprovedDeleted = @() }
        }
        $trackedList = Read-NullDelimitedGitStrings -ArgList @('-c', 'core.quotepath=false', 'ls-files', '-z')
        foreach ($tf in $trackedList) {
            $indexTrackedLower[$tf.ToLowerInvariant()] = $tf
        }

        $batchProc = Open-GitCatFileBatch
        $idx = 0
        while ($idx -lt $tokens.Count) {
            $code = $tokens[$idx]; $idx++
            if (($code.StartsWith('R') -or $code.StartsWith('C')) -and ($idx + 1) -lt $tokens.Count) {
                $null = $tokens[$idx]
                $stPath = $tokens[$idx + 1]
                $idx += 2
            } elseif ($idx -lt $tokens.Count) {
                $stPath = $tokens[$idx]; $idx++
            } else {
                throw "Malformed NUL-delimited diff output near status '$code'"
            }
            $stNorm = $stPath.Replace('\', '/')

            if ($code -eq 'D') {
                if (-not $ApprovedDeleted.ContainsKey($stNorm)) {
                    $stagedUnapprovedDeleted += $stNorm
                }
                continue
            }

            $stKey = $stNorm.ToLowerInvariant()
            if (($stagedLower.ContainsKey($stKey) -and $stagedLower[$stKey] -cne $stNorm) -or ($indexTrackedLower.ContainsKey($stKey) -and $indexTrackedLower[$stKey] -cne $stNorm)) {
                $stagedCase += $stNorm
            }
            $stagedLower[$stKey] = $stNorm

            $stName = [System.IO.Path]::GetFileName($stNorm)
            $hitPat = Test-SensitiveFileName -FileName $stName
            if ($null -ne $hitPat) {
                $stagedSensitive += "$stNorm [$hitPat]"
            }

            $info = Read-StagedBlobFromBatch -Proc $batchProc -RepoPath $stNorm
            if ($info.TooLarge) {
                $sizeMB = [Math]::Round($info.Size / 1MB, 2)
                $stagedLarge += "$stNorm ($sizeMB MB)"
            } elseif ($info.Hits.Count -gt 0) {
                $stagedSecrets += "$stNorm [$($info.Hits -join ', ')]"
            }
        }

        $batchProc.StandardInput.BaseStream.Close()
        $batchErr = $batchProc.StandardError.ReadToEnd()
        $batchProc.WaitForExit()
        if ($batchProc.ExitCode -ne 0) {
            throw "git cat-file --batch failed (exit $($batchProc.ExitCode)): $batchErr"
        }
    } catch {
        git reset --quiet
        Write-Host "[暂存区校验失败（fail-closed）] 已撤回暂存并中止提交：$($_.Exception.Message)" -ForegroundColor Red
        exit 1
    } finally {
        Close-GitCatFileBatch -Proc $batchProc
    }

    if ($stagedCase.Count -gt 0 -or $stagedSensitive.Count -gt 0 -or $stagedSecrets.Count -gt 0 -or $stagedLarge.Count -gt 0) {
        git reset --quiet
        if ($stagedCase.Count -gt 0) {
            Write-Host '[暂存区大小写冲突拦截] 已撤回暂存：' -ForegroundColor Red
            $stagedCase | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
        }
        if ($stagedSensitive.Count -gt 0) {
            Write-Host '[暂存区安全拦截] 检测到敏感文件名，已撤回暂存：' -ForegroundColor Red
            $stagedSensitive | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
        }
        if ($stagedSecrets.Count -gt 0) {
            Write-Host '[暂存区安全拦截] 检测到疑似密钥正文（已脱敏，不显示原文），已撤回暂存：' -ForegroundColor Red
            $stagedSecrets | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
        }
        if ($stagedLarge.Count -gt 0) {
            Write-Host '[暂存区体积拦截] 检测到超过 95 MB 的文件，已撤回暂存：' -ForegroundColor Red
            $stagedLarge | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
        }
        exit 1
    }

    return @{ Status = 'OK'; UnapprovedDeleted = $stagedUnapprovedDeleted }
}

Set-Location -LiteralPath $PSScriptRoot

if ($VerifyStagedOnly) {
    $res = Test-StagedIndexGuard -ApprovedDeleted @{}
    if ($res.Status -eq 'EMPTY') {
        Write-Host '暂存区没有需要检查的更改。' -ForegroundColor Green
        exit 0
    }
    if ($res.UnapprovedDeleted.Count -gt 0) {
        git reset --quiet
        Write-Host ("[暂存区删除拦截] 检测到 {0} 个未确认删除，已撤回暂存：" -f $res.UnapprovedDeleted.Count) -ForegroundColor Yellow
        $res.UnapprovedDeleted | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
        exit 1
    }
    Write-Host '[暂存区校验通过] 0 违规。' -ForegroundColor Green
    exit 0
}

$targetBranch = Resolve-TargetBranch -Requested $Branch
$statusEntries = Parse-PorcelainZStatus
if ($statusEntries.Count -eq 0) {
    Write-Host '当前没有需要同步的更改。' -ForegroundColor Green
    exit 0
}

$preExistingStaged = @(Read-NullDelimitedGitStrings -ArgList @('-c', 'core.quotepath=false', 'diff', '-z', '--cached', '--name-only'))
if ($preExistingStaged.Count -gt 0 -and -not $DryRun) {
    Write-Host ("[提示] 检测到暂存区已有 {0} 个手动暂存文件；若后续被安全规则拦截，暂存区将被撤回。" -f $preExistingStaged.Count) -ForegroundColor Yellow
}

$blockedSensitive = @()
$blockedSecretContent = @()
$blockedLarge = @()
$blockedCase = @()
$addedFiles = @()
$modifiedFiles = @()
$renamedFiles = @()
$deletedFiles = @()

$trackedLower = @{}
foreach ($tf in @(Read-NullDelimitedGitStrings -ArgList @('-c', 'core.quotepath=false', 'ls-files', '-z'))) {
    $normTf = $tf.Replace('\', '/')
    $trackedLower[$normTf.ToLowerInvariant()] = $normTf
}

$seenWorkingLower = @{}
foreach ($entry in $statusEntries) {
    $xy = $entry.XY
    $relPath = $entry.Path
    $fileName = [System.IO.Path]::GetFileName($relPath)

    if ($xy -eq '??' -or $xy[0] -eq 'A') {
        $addedFiles += $relPath
    } elseif ($xy[0] -eq 'R' -or $xy[1] -eq 'R') {
        $renamedFiles += "$($entry.OrigPath) -> $relPath"
    } elseif ($xy[0] -eq 'D' -or $xy[1] -eq 'D') {
        $deletedFiles += $relPath
        continue
    } else {
        $modifiedFiles += $relPath
    }

    $relKey = $relPath.ToLowerInvariant()
    if (($seenWorkingLower.ContainsKey($relKey) -and $seenWorkingLower[$relKey] -cne $relPath) -or ($trackedLower.ContainsKey($relKey) -and $trackedLower[$relKey] -cne $relPath)) {
        $conflictTarget = if ($seenWorkingLower.ContainsKey($relKey)) { $seenWorkingLower[$relKey] } else { $trackedLower[$relKey] }
        $blockedCase += "$relPath <-> $conflictTarget"
    }
    $seenWorkingLower[$relKey] = $relPath

    $hitPat = Test-SensitiveFileName -FileName $fileName
    if ($null -ne $hitPat) {
        $blockedSensitive += "$relPath [$hitPat]"
    }

    $fullPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($PSScriptRoot, $relPath.Replace('/', [System.IO.Path]::DirectorySeparatorChar)))
    if ([System.IO.File]::Exists($fullPath)) {
        $item = [System.IO.FileInfo]::new($fullPath)
        if ($item.Length -gt $MaxFileSizeBytes) {
            $sizeMB = [Math]::Round($item.Length / 1MB, 2)
            $blockedLarge += "$relPath ($sizeMB MB)"
        } else {
            $secretHits = @(Find-SecretRulesInFile -LiteralFilePath $item.FullName)
            if ($secretHits.Count -gt 0) {
                $blockedSecretContent += "$relPath [$($secretHits -join ', ')]"
            }
        }
    }
}

Write-Host ("[本次变更摘要] 分支: {0} | 新增: {1} | 修改: {2} | 重命名: {3} | 删除: {4}" -f $targetBranch, $addedFiles.Count, $modifiedFiles.Count, $renamedFiles.Count, $deletedFiles.Count) -ForegroundColor Cyan
$previewLimit = 30
$previewList = @()
$addedFiles | ForEach-Object { $previewList += "  [+] $_" }
$modifiedFiles | ForEach-Object { $previewList += "  [~] $_" }
$renamedFiles | ForEach-Object { $previewList += "  [R] $_" }
$deletedFiles | ForEach-Object { $previewList += "  [-] $_" }
$previewList | Select-Object -First $previewLimit | ForEach-Object { Write-Host $_ -ForegroundColor Gray }
if ($previewList.Count -gt $previewLimit) {
    Write-Host ("  ... 其余 {0} 项已省略（完整列表请用 git status 查看）" -f ($previewList.Count - $previewLimit)) -ForegroundColor Gray
}

if ($blockedCase.Count -gt 0) {
    Write-Host '[大小写冲突拦截] 检测到仅大小写不同的路径：' -ForegroundColor Red
    $blockedCase | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}

if ($blockedSensitive.Count -gt 0) {
    Write-Host '[安全拦截] 检测到疑似敏感文件名，已中止提交：' -ForegroundColor Red
    $blockedSensitive | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host '请将其移出目录或加入 .gitignore 后再试。' -ForegroundColor Yellow
    exit 1
}

if ($blockedSecretContent.Count -gt 0) {
    Write-Host '[安全拦截] 检测到疑似密钥正文（已脱敏，不显示原文），已中止提交：' -ForegroundColor Red
    $blockedSecretContent | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}

if ($blockedLarge.Count -gt 0) {
    Write-Host '[体积拦截] 检测到超过 95 MB 的大文件（接近 GitHub 100 MB 限制），已中止提交：' -ForegroundColor Red
    $blockedLarge | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host '请将其移出目录、加入 .gitignore 或改用 Git LFS 后再试。' -ForegroundColor Yellow
    exit 1
}

if ($DryRun) {
    Write-Host '[DryRun 完成] 全部本地预检通过（0 违规），未执行拉取、暂存、提交或推送。' -ForegroundColor Green
    exit 0
}

$approvedDeleted = @{}
if ($deletedFiles.Count -gt 0) {
    Write-Host ("[删除预警] 检测到 {0} 个本地已删除文件；本次同步将同步删除远端 GitHub 上的对应文件：" -f $deletedFiles.Count) -ForegroundColor Yellow
    $deletedFiles | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    $confirmDelete = Read-Host '确认将上述删除同步到远端？输入 Y 继续，其他任意输入取消'
    if ($confirmDelete -ine 'Y') {
        Write-Host '[已取消] 未执行提交或推送；如需恢复误删文件，请检查回收站或运行 git checkout -- <文件路径>。' -ForegroundColor Cyan
        exit 1
    }
    foreach ($df in $deletedFiles) { $approvedDeleted[$df] = $true }
}

$commitMsg = Read-Host '请输入提交说明（直接按回车使用默认时间）'
if ([string]::IsNullOrWhiteSpace($commitMsg)) {
    $commitMsg = "sync: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
}

$remoteBranchRef = @(git ls-remote --heads origin $targetBranch 2>$null)
$lsRemoteExit = $LASTEXITCODE
$global:LASTEXITCODE = 0
if ($lsRemoteExit -eq 0 -and $remoteBranchRef.Count -gt 0) {
    Write-Host "正在从 origin/$targetBranch 拉取最新更新..." -ForegroundColor Cyan
    git pull --rebase --autostash origin $targetBranch
    if ($LASTEXITCODE -ne 0) {
        Write-Host '[冲突/拉取失败] 无法自动变基，已中止后续提交与推送。' -ForegroundColor Red
        Write-Host '请按以下步骤手动处理：' -ForegroundColor Yellow
        Write-Host '  - 解决冲突并 git add 后继续同步：git rebase --continue' -ForegroundColor Yellow
        Write-Host '  - 放弃本次同步、退回安全状态：git rebase --abort' -ForegroundColor Yellow
        exit 1
    }
} elseif ($lsRemoteExit -eq 0) {
    Write-Host "[提示] 远端分支 origin/$targetBranch 尚不存在（首次空仓推送），已跳过拉取。" -ForegroundColor Yellow
} else {
    Write-Host "[错误] 无法访问远端 origin/$targetBranch，请检查网络或运行 gh auth status / gh auth setup-git。" -ForegroundColor Red
    exit 1
}

git add -A
if ($LASTEXITCODE -ne 0) {
    Write-Host '[错误] git add -A 执行失败。' -ForegroundColor Red
    exit 1
}

# 暂存区二次校验（常驻 git cat-file --batch 管道，关闭工作区与暂存差异风险，fail-closed）
$guardRes = Test-StagedIndexGuard -ApprovedDeleted $approvedDeleted
if ($guardRes.Status -eq 'EMPTY') {
    Write-Host '暂存区没有需要提交的更改。' -ForegroundColor Green
    exit 0
}
if ($guardRes.UnapprovedDeleted.Count -gt 0) {
    Write-Host ("[暂存区删除预警] 暂存区出现 {0} 个未确认的删除文件：" -f $guardRes.UnapprovedDeleted.Count) -ForegroundColor Yellow
    $guardRes.UnapprovedDeleted | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    $confirmStagedDel = Read-Host '确认将上述删除同步到远端？输入 Y 继续，其他任意输入取消'
    if ($confirmStagedDel -ine 'Y') {
        git reset --quiet
        Write-Host '[已取消] 已撤回暂存，未执行提交或推送。' -ForegroundColor Cyan
        exit 1
    }
}

git commit -m $commitMsg
if ($LASTEXITCODE -ne 0) {
    Write-Host '[错误] git commit 执行失败。' -ForegroundColor Red
    exit 1
}

Write-Host "正在推送到 origin/$targetBranch..." -ForegroundColor Cyan
git push -u origin $targetBranch
if ($LASTEXITCODE -ne 0) {
    Write-Host '[错误] git push 失败，请检查网络连接或运行 gh auth status / gh auth setup-git。' -ForegroundColor Red
    exit 1
}

Write-Host '同步完成！' -ForegroundColor Green
exit 0
