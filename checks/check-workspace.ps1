# check-workspace.ps1 · 通用结构自检
# 用法：pwsh -NoProfile -File .\check-workspace.ps1 -Root D:\your-workspace
param([string]$Root = "")

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($Root)) {
    $Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
}
if (-not (Test-Path -LiteralPath $Root)) { Write-Host "根目录不存在：$Root" -ForegroundColor Red; exit 1 }

$fail = 0
$warn = 0
function OK($m)   { Write-Host "  [绿]   $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  [黄]   $m" -ForegroundColor Yellow; $script:warn++ }
function Fail($m) { Write-Host "  [红]   $m" -ForegroundColor Red; $script:fail++ }

Write-Host "`n[1] 根入口"
foreach ($f in @('AGENTS.md','HANDOFF.md')) {
    if (Test-Path -LiteralPath (Join-Path $Root $f)) { OK "$f 在位" } else { Fail "缺 $f" }
}

Write-Host "`n[2] 交接单五节与新鲜度"
$hp = Join-Path $Root '00-meta\handoff.md'
if (-not (Test-Path -LiteralPath $hp)) { Fail "缺 00-meta\handoff.md" }
else {
    $t = [IO.File]::ReadAllText($hp, [Text.Encoding]::UTF8)
    $miss = @()
    foreach ($s in @('现在的状态','待拍板','下一步','关键事实与坑','不要重做的事')) {
        if ($t.IndexOf($s) -lt 0) { $miss += $s }
    }
    $age = ((Get-Date) - (Get-Item -LiteralPath $hp).LastWriteTime).TotalDays
    if ($miss.Count -gt 0) { Fail ("缺节：" + ($miss -join '、')) }
    elseif ($age -gt 3) { Warn ("已 {0:N1} 天未更新" -f $age) }
    else { OK ("五节齐，{0:N1} 天前更新" -f $age) }
}

Write-Host "`n[3] 一级目录三件套与协作基线"
$domains = Get-ChildItem -LiteralPath $Root -Directory | Where-Object { $_.Name -match '^\d\d-' -or $_.Name -in @('99-cold','skill') }
if ($domains.Count -eq 0) { Warn "没有识别到一级目录（命名需带两位数字前缀）" }
$bad = @()
foreach ($d in $domains) {
    $a = Join-Path $d.FullName 'AGENTS.md'
    if (-not (Test-Path -LiteralPath $a)) { $bad += ($d.Name + ':缺AGENTS'); continue }
    $txt = [IO.File]::ReadAllText($a, [Text.Encoding]::UTF8)
    if ($txt.IndexOf('第一站') -lt 0) { $bad += ($d.Name + ':缺第一站') }
    if ($txt.IndexOf('协作基线') -lt 0) { $bad += ($d.Name + ':缺协作基线') }
    foreach ($f in @('TODO.md')) {
        if (-not (Test-Path -LiteralPath (Join-Path $d.FullName $f))) { $bad += ($d.Name + ':缺' + $f) }
    }
}
if ($bad.Count -eq 0) { OK ("$($domains.Count) 个目录合规") } else { Fail ("不合规：" + ($bad -join '、')) }

Write-Host "`n[4] 模板在位"
$tplDirs = @((Join-Path $Root 'templates'), (Join-Path $Root '00-meta\templates'))
foreach ($f in @('AGENTS.domain.md','HANDOFF.md','decision.md','review.md','subagent-brief.md')) {
    $hit = $tplDirs | Where-Object { Test-Path -LiteralPath (Join-Path $_ $f) } | Select-Object -First 1
    if ($hit) { OK "templates\$f 在位" } else { Fail "缺 templates\$f（找过 templates\ 与 00-meta\templates\）" }
}

Write-Host ("`n== 结果：红灯 $fail / 黄灯 $warn ==") -ForegroundColor Cyan
if ($fail -gt 0) { exit 1 } else { exit 0 }
