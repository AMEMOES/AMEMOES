<#
.SYNOPSIS
    上传 GitHub 前的隐私与敏感信息检查。

.DESCRIPTION
    扫描当前工作区中会被提交的文本文件（已跟踪 + 未跟踪且未被忽略），
    查找私钥、访问令牌、服务器 IP、常见生产绝对路径、本机私有路径等。
    若本机存在 ~/.ssh/amemoes-privacy-denylist.txt，还会逐行按字面值检查
    该私有黑名单（不要把黑名单放进仓库）。

    检查通过返回退出码 0，发现疑似敏感内容返回 1。同步脚本会自动调用。

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check-github-privacy.ps1
#>

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$selfRel = 'scripts/check-github-privacy.ps1'
$checks = @(
    @{ Kind = '私钥或密钥文件内容'; Regex = '-----BEGIN (?:OPENSSH |RSA |EC |DSA )?PRIVATE KEY-----' },
    @{ Kind = '访问令牌'; Regex = '\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16})\b' },
    @{ Kind = 'IPv4 地址'; Regex = '(?<![A-Za-z0-9.-])(?:(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)(?:\.(?:25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)){3})(?![A-Za-z0-9.-])'; Allow = @('127.0.0.1', '0.0.0.0', '255.255.255.255') },
    @{ Kind = '服务器绝对路径'; Regex = '(?<![\w.-])/(?:root|opt|srv|home|var/www|www/wwwroot|data/www)(?:/[A-Za-z0-9._-]+)+' },
    @{ Kind = 'Windows 用户目录'; Regex = '[A-Za-z]:\\Users\\[^\\\s<>]+|/(?:c|mnt/c)/Users/[^/\s<>]+' },
    @{ Kind = 'SSH Host 配置值'; Regex = '^\s*(?:HostName|IdentityFile)\s+\S+' }
)

$privateDenyList = Join-Path $env:USERPROFILE '.ssh\amemoes-privacy-denylist.txt'
if ($env:AMEMOES_PRIVACY_DENYLIST) { $privateDenyList = $env:AMEMOES_PRIVACY_DENYLIST }
$denyValues = @()
if (Test-Path -LiteralPath $privateDenyList) {
    $denyValues = @(Get-Content -LiteralPath $privateDenyList -Encoding UTF8 |
        Where-Object { $_.Trim().Length -ge 4 -and -not $_.TrimStart().StartsWith('#') })
}

Push-Location -LiteralPath $repoRoot
try {
    $files = @(& git ls-files --cached --others --exclude-standard 2>$null)
    if ($LASTEXITCODE -ne 0) { throw '无法列出 Git 工作区文件。' }
    $checked = 0
    $findings = New-Object System.Collections.Generic.List[string]

    foreach ($relative in $files) {
        $relative = $relative.Trim()
        if (-not $relative -or $relative -eq $selfRel) { continue }
        $full = Join-Path $repoRoot $relative
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
        $bytes = [IO.File]::ReadAllBytes($full)
        if ([Array]::IndexOf($bytes, [byte]0) -ge 0) { continue }
        $text = [Text.Encoding]::UTF8.GetString($bytes)
        $lines = $text -split "`r?`n"
        $checked++

        for ($i = 0; $i -lt $lines.Count; $i++) {
            $line = $lines[$i]
            foreach ($check in $checks) {
                if ($check.Kind -eq 'IPv4 地址' -and $line -match '<path\b') { continue }
                foreach ($match in [regex]::Matches($line, $check.Regex)) {
                    if ($check.Allow -and ($check.Allow -contains $match.Value)) { continue }
                    $findings.Add("${relative}:$($i + 1)  [$($check.Kind)]") | Out-Null
                }
            }
            foreach ($value in $denyValues) {
                if ($line.IndexOf($value, [StringComparison]::Ordinal) -ge 0) {
                    $findings.Add("${relative}:$($i + 1)  [私有基础设施信息]") | Out-Null
                }
            }
        }
    }

    if ($findings.Count -gt 0) {
        Write-Host ''
        Write-Host ("隐私检查未通过：发现 {0} 处疑似敏感内容，已阻止上传。" -f $findings.Count) -ForegroundColor Red
        $findings | Select-Object -Unique | Select-Object -First 80 | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
        if ($findings.Count -gt 80) { Write-Host '  ……其余结果已省略' }
        Write-Host '请移除真实的服务器地址、端口、用户名、根目录、路径、令牌或私钥，只把运行所需的坐标保存在 GitHub Actions Secrets 或本机私有文件中。' -ForegroundColor Yellow
        exit 1
    }

    if (-not $env:AMEMOES_PRIVACY_QUIET) {
        Write-Host ("隐私检查通过：已扫描 {0} 个文本文件。" -f $checked)
        if ($denyValues.Count -gt 0) { Write-Host ("已同时检查本机私有黑名单（{0} 项）。" -f $denyValues.Count) }
    }
    exit 0
}
finally {
    Pop-Location
}
