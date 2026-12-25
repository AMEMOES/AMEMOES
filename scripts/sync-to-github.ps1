<#
.SYNOPSIS
    将萌芽の资料库当前目录的源码提交并同步到 GitHub。

.DESCRIPTION
    适用于本仓库根目录已关联 origin/main 的工作副本。
    脚本会检查 GitHub CLI 登录状态，提交全部已修改文件，
    用 rebase 方式同步远端 main，然后推送至 GitHub；
    推送成功后由 .github/workflows/pages.yml 自动部署 GitHub Pages。

.PARAMETER Message
    提交说明（可选）。未提供时使用带本地时间的默认说明。

.PARAMETER DryRun
    只预览检测到的变更和将要使用的提交说明，不写入 Git 或 GitHub。

.EXAMPLE
    .\sync-github.cmd -Message "更新首页文案"

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\sync-to-github.ps1 -DryRun
#>
[CmdletBinding()]
param(
    [string]$Message = '',
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
if (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue) {
    $PSNativeCommandUseErrorActionPreference = $false
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$expectedRepo = 'AMEMOES/AMEMOES'
$expectedBranch = 'main'

function Find-Executable {
    param([string]$Name, [string[]]$Fallbacks)

    $command = Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { return $command.Source }
    foreach ($candidate in $Fallbacks) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
    }
    return $null
}

function Get-OriginMainSha {
    return ((& $git ls-remote origin 'refs/heads/main') -split '\s+')[0]
}

Push-Location -LiteralPath $repoRoot
try {
    $git = Find-Executable 'git' @(
        (Join-Path $env:ProgramFiles 'Git\cmd\git.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Git\cmd\git.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')
    )
    if (-not $git) { throw '未找到 Git。请安装 Git for Windows 并重新打开终端。' }

    if (-not (Test-Path -LiteralPath (Join-Path $repoRoot '.git'))) {
        throw "当前目录不是 Git 工作副本：$repoRoot"
    }

    $remote = (& $git remote get-url origin 2>$null)
    if ($LASTEXITCODE -ne 0) { throw '当前仓库没有名为 origin 的远端。' }
    $branch = ((& $git rev-parse --abbrev-ref HEAD) -join '').Trim()
    if ($branch -ne $expectedBranch) {
        throw "当前分支为 $branch；请切换到 $expectedBranch 后再同步。"
    }

    Write-Host "仓库目录：$repoRoot"
    Write-Host "远端 origin：$remote"
    Write-Host "当前分支：$branch"

    # 任何提交/推送前都先执行隐私检查；未通过时不会执行 git add、commit 或 push。
    $privacyChecker = Join-Path $PSScriptRoot 'check-github-privacy.ps1'
    if (-not (Test-Path -LiteralPath $privacyChecker)) {
        throw '缺少上传前隐私检查脚本 scripts/check-github-privacy.ps1。'
    }
    & $privacyChecker
    if ($LASTEXITCODE -ne 0) {
        throw '上传前隐私检查未通过，已中止同步。'
    }

    # GitHub CLI 的凭据助手（gh auth git-credential）按需读取登录信息；这里只确认登录仍然有效。
    $gh = Find-Executable 'gh' @(
        (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\GitHub.cli_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\gh.exe')
    )
    if ($gh) {
        & $gh auth status *> $null
        if ($LASTEXITCODE -ne 0) {
            throw 'GitHub CLI 登录已失效。请运行：gh auth login --hostname github.com --git-protocol https --web，然后重试。'
        }
        $ghUser = ((& $gh api user --jq .login 2>$null) -join '').Trim()
        if ($LASTEXITCODE -eq 0 -and $ghUser) { Write-Host "GitHub 身份：$ghUser" }
    } else {
        Write-Warning '未找到 GitHub CLI；将直接尝试使用 Git 已保存的凭据推送。'
    }

    $changes = @(& $git status --porcelain)
    if ($LASTEXITCODE -ne 0) { throw '无法读取 Git 工作区状态。' }

    if ($Message.Trim().Length -eq 0) {
        $Message = '更新网站源代码 ' + (Get-Date -Format 'yyyy-MM-dd HH:mm')
    }

    if ($changes.Count -gt 0) {
        Write-Host '检测到以下待提交变更：'
        $changes | ForEach-Object { Write-Host "  $_" }
    } else {
        Write-Host '工作区没有未提交的更改。'
    }

    if ($DryRun) {
        Write-Host "[预览] 提交说明：$Message"
        Write-Host '[预览] 将暂存全部变更、提交（如有），并同步到 GitHub；本次不写入任何内容。'
        return
    }

    if ($changes.Count -gt 0) {
        & $git add -A
        if ($LASTEXITCODE -ne 0) { throw "git add 执行失败（退出码 $LASTEXITCODE）" }
        & $git commit -m $Message
        if ($LASTEXITCODE -ne 0) { throw "git commit 执行失败（退出码 $LASTEXITCODE）" }
    } elseif ((& $git log origin/$branch..HEAD --oneline 2>$null | Measure-Object).Count -eq 0) {
        Write-Host '本地与远端没有差异，无需上传。'
    }

    # 先同步远端，再推送本地提交；--autostash 可防止意外残留的临时编辑阻塞 rebase。
    & $git pull --rebase --autostash origin $expectedBranch
    if ($LASTEXITCODE -ne 0) { throw "git pull --rebase 执行失败（退出码 $LASTEXITCODE）；请解决冲突后再重试。" }
    & $git push -u origin $expectedBranch
    if ($LASTEXITCODE -ne 0) { throw "git push 执行失败（退出码 $LASTEXITCODE）" }

    $localSha = ((& $git rev-parse HEAD) -join '').Trim()
    $remoteSha = Get-OriginMainSha
    if ($localSha -ne $remoteSha) {
        throw "推送后远端 main（$remoteSha）与本地 HEAD（$localSha）仍不一致，请检查。"
    }

    Write-Host ''
    Write-Host '已同步到 GitHub：'
    Write-Host ((& $git log -1 --pretty='format:%h %s') -join '')
    Write-Host "https://github.com/$expectedRepo/commit/$localSha"
    Write-Host "GitHub Actions 将自动部署，可在 Actions 页面查看进度："
    Write-Host "https://github.com/$expectedRepo/actions/workflows/pages.yml"
} catch {
    Write-Host ''
    Write-Host ("同步失败：" + $_.Exception.Message) -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}
