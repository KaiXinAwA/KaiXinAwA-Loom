# publish-guard.ps1 · 发布前的隐私与凭据扫描
# 用法：pwsh -NoProfile -File .\publish-guard.ps1 -Mode staged
#       pwsh -NoProfile -File .\publish-guard.ps1 -Mode repo -CheckHistory
#       pwsh -NoProfile -File .\publish-guard.ps1 -Install -Root <你的仓库>
# 只判定，不改写。红项非零时退出码为 1。
param(
    [ValidateSet('staged','worktree','repo','paths')] [string]$Mode = 'staged',
    [string[]]$Path = @(),
    [string]$Root = '',
    [string[]]$Skip = @(),
    [string[]]$AllowEmail = @(),
    [string]$Config = '',
    [switch]$Install,
    [switch]$CheckHistory,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

function Resolve-Root {
    param([string]$Given)
    if ($Given -and (Test-Path -LiteralPath $Given)) { return (Resolve-Path -LiteralPath $Given).Path }
    try { $r = & git rev-parse --show-toplevel 2>$null; if ($LASTEXITCODE -eq 0 -and $r) { return $r.Trim() } } catch { }
    return (Get-Location).Path
}

if (-not $Root -and $Mode -eq 'paths') { $root = (Get-Location).Path } else { $root = Resolve-Root $Root }
Push-Location $root
$red = 0; $yellow = 0; $scanned = 0
$textExt = @('.md','.txt','.ps1','.json','.yml','.yaml','.py','.js','.ts','.html','.css','.sh','.toml','.ini','.csv')

function Say($m) { if (-not $Quiet) { Write-Host $m } }
function Hit-Red($file, $line, $why) { $script:red++; Write-Host ("  [红] {0}:{1} {2}" -f $file, $line, $why) -ForegroundColor Red }
function Hit-Yellow($file, $line, $why) { $script:yellow++; if (-not $Quiet) { Write-Host ("  [黄] {0}:{1} {2}" -f $file, $line, $why) -ForegroundColor Yellow } }

if ($Install) {
    $guardDir = Join-Path $root '.guard'
    New-Item -ItemType Directory -Force -Path $guardDir | Out-Null
    Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $guardDir 'publish-guard.ps1') -Force
    $hooks = Join-Path $root '.git/hooks'
    if (-not (Test-Path -LiteralPath $hooks)) { New-Item -ItemType Directory -Force -Path $hooks | Out-Null }
    $hook = @"
#!/bin/sh
ROOT=`$(git rev-parse --show-toplevel)
pwsh -NoProfile -File "`$ROOT/.guard/publish-guard.ps1" -Mode staged -Root "`$ROOT" || {
  echo "publish-guard: 暂存区有红项，先处理。确属误报才用 git commit --no-verify"
  exit 1
}
"@
    $hookPath = Join-Path $hooks 'pre-commit'
    [IO.File]::WriteAllText($hookPath, $hook, (New-Object Text.UTF8Encoding($false)))
    Say "  已安装：$guardDir\publish-guard.ps1 与 $hookPath"
    Pop-Location
    exit 0
}

$cfg = @{ extra_patterns = @(); allow_emails = @(); skip_paths = @(); allow_lines = @() }
$cfgPath = if ($Config) { $Config } else { Join-Path $root '.guard/guard.local.json' }
if (Test-Path -LiteralPath $cfgPath) {
    $loaded = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($k in @('extra_patterns','allow_emails','skip_paths','allow_lines')) {
        if ($loaded.PSObject.Properties.Name -contains $k) { $cfg[$k] = @($loaded.$k) }
    }
}

$skipPatterns = @('.git/','.guard/','node_modules/','.venv/') + $Skip + @($cfg.skip_paths)

$files = @()
switch ($Mode) {
    'staged'   { $files = & git diff --cached --name-only --diff-filter=ACM 2>$null }
    'worktree' { $files = & git status --porcelain 2>$null | ForEach-Object { $_.Substring(3).Trim('"') } }
    'repo'     { $files = & git ls-files 2>$null }
    'paths'    { $files = $Path | ForEach-Object { $_ -split ',' } }
}
$files = @($files | Where-Object { $_ } | ForEach-Object { $_.Trim() } | Select-Object -Unique)

if ($files.Count -eq 0) { Say ("  没有可扫的文件（mode=" + $Mode + "）"); Pop-Location; exit 0 }

$emailOk = @('users.noreply.github.com') + $AllowEmail + @($cfg.allow_emails)
$redRules = @(
    @{ p = 'BEGIN (RSA|OPENSSH|EC|PGP) PRIVATE KEY'; why = '私钥' },
    @{ p = 'ghp_[A-Za-z0-9]{20,}'; why = 'GitHub token' },
    @{ p = 'github_pat_[A-Za-z0-9_]{20,}'; why = 'GitHub PAT' },
    @{ p = 'sk-[A-Za-z0-9]{20,}'; why = 'API key 形态' },
    @{ p = 'AKIA[0-9A-Z]{16}'; why = 'AWS key' },
    @{ p = 'xox[baprs]-[A-Za-z0-9-]{10,}'; why = 'Slack token' },
    @{ p = '(?i)(password|passwd|secret|api[_-]?key|access[_-]?token)\s*[:=]\s*\S{8,}'; why = '密码或密钥赋值' }
)
$yellowRules = @(
    @{ p = '[A-Za-z]:\\Users\\'; why = 'Windows 本机路径' },
    @{ p = '/(home|Users)/[A-Za-z0-9._-]+/'; why = 'Unix 本机路径' },
    @{ p = '\b0\d{1,2}[- ]?\d{3,4}[- ]?\d{3,4}\b'; why = '座机号形态' },
    @{ p = '(?i)\b(10\.\d+\.\d+\.\d+|192\.168\.\d+\.\d+)\b'; why = '内网地址' }
)
$emailRe = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
$idRe = '\b[A-Z]{2,4}\d{7,}\b'
$phoneRe = '(\+?60\s?1\d[- ]?\d{3,4}[- ]?\d{4})|(\b1[3-9]\d{9}\b)'

Say "`n== publish-guard · mode=$Mode root=$root =="

foreach ($f in $files) {
    $full = Join-Path $root $f
    if (-not (Test-Path -LiteralPath $full)) { continue }
    if (($skipPatterns | Where-Object { $f -like "*$_*" }) -and $Mode -ne 'paths') { continue }
    $ext = [IO.Path]::GetExtension($f).ToLower()
    if ($textExt -notcontains $ext) {
        $sz = (Get-Item -LiteralPath $full).Length
        if ($sz -gt 100KB) { Hit-Yellow $f 0 ("非文本文件 {0:N0} KB" -f ($sz/1KB)) }
        continue
    }
    $bytes = [IO.File]::ReadAllBytes($full)
    if ($bytes.Length -gt 400KB) { Hit-Yellow $f 0 ("文本过大 {0:N0} KB，建议外链" -f ($bytes.Length/1KB)) }
    if (($bytes | Select-Object -First 8000 | Where-Object { $_ -eq 0 } | Measure-Object).Count -gt 0) { Hit-Yellow $f 0 '疑似二进制，跳过正文'; continue }

    $scanned++
    $lines = [IO.File]::ReadAllText($full, [Text.Encoding]::UTF8) -split "`r?`n"
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($l.Length -eq 0) { continue }
        $ln = $i + 1
        if ($cfg.allow_lines | Where-Object { $f -like "*$_*" }) { continue }
        foreach ($r in $redRules) { if ($l -match $r.p) { Hit-Red $f $ln $r.why } }
        foreach ($m in [regex]::Matches($l, $emailRe)) {
            $e = $m.Value
            if (-not ($emailOk | Where-Object { $e -like "*$_*" }) -and $cfg.allow_emails -notcontains $e) { Hit-Red $f $ln ("真实邮箱 " + $e) }
        }
        if ($l -match $idRe) { Hit-Red $f $ln '学号形态编号' }
        if ($l -match $phoneRe) { Hit-Red $f $ln '手机号形态' }
        foreach ($r in $yellowRules) { if ($l -match $r.p) { Hit-Yellow $f $ln $r.why } }
        foreach ($xp in $cfg.extra_patterns) {
            if ($l -match $xp.pattern) {
                if ($xp.level -eq 'red') { Hit-Red $f $ln ("自定义：" + $xp.why) } else { Hit-Yellow $f $ln ("自定义：" + $xp.why) }
            }
        }
    }
}

if ($CheckHistory) {
    Say "`n[历史] 提交作者邮箱"
    $authors = & git log --format='%ae' 2>$null | Select-Object -Unique
    foreach ($a in $authors) {
        if ($a -and -not ($a -like '*users.noreply.github.com') -and ($AllowEmail -notcontains $a)) { Hit-Red 'git-history' 0 ("作者邮箱不是 noreply：" + $a) }
    }
    if (-not $authors) { Say '  无提交记录' }
}

Say ("`n== 扫了 {0} 个文本文件：红 {1} / 黄 {2} ==" -f $scanned, $red, $yellow)
Pop-Location
if ($red -gt 0) { exit 1 } else { exit 0 }
