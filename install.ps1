# claude-tutor install: PowerShell entry point. Git Bash runs install.sh for the real work.
#   irm https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.ps1 | iex
#   .\install.ps1 -Project C:\tutor-test     (install into one folder only, not ~\.claude)
# This file is generated from tools/install.ps1.src by tools/build_ps1.py.
# Korean text is stored as UTF-8 Base64 so it shows correctly in Windows PowerShell 5.1
# (which reads BOM-less files as the ANSI code page) and in a legacy console.
param([string]$Project = $env:CLAUDE_TUTOR_PROJECT)
$ErrorActionPreference = "Stop"
function T([string]$b) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b)) }
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$bash = @(
  "$env:ProgramFiles\Git\bin\bash.exe",
  "${env:ProgramFiles(x86)}\Git\bin\bash.exe",
  "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $bash) {
  Write-Host (T 'R2l0IEJhc2jrpbwg7LC+7KeAIOuqu+2WiOyWtOyalC4g66i87KCAIOyVhOuemCDrqoXroLnsnLzroZwgR2l07J2EIOyEpOy5mO2VmOqzoCDsg4gg7LC97JeQ7IScIOuLpOyLnCDtlbQg7KO87IS47JqULg==')
  Write-Host "  winget install --id Git.Git -e"
  return
}
$args2 = @("--yes")
if ($Project) {
  if ($Project -match '\s') { Write-Host ((T '7Y+0642UIOqyveuhnOyXkCDrnYTslrTsk7DquLDqsIAg7JeG7Ja07JW8IO2VtOyalDog') + $Project); return }
  if (-not (Test-Path $Project)) { New-Item -ItemType Directory -Path $Project | Out-Null }
  $full = (Resolve-Path $Project).Path
  if ($full -match '\s') { Write-Host ((T '7Y+0642UIOqyveuhnOyXkCDrnYTslrTsk7DquLDqsIAg7JeG7Ja07JW8IO2VtOyalDog') + $full); return }
  # Git Bash understands C:/tutor-test and turns it into /c/tutor-test.
  $args2 += @("--project", ($full -replace '\\', '/'))
  Write-Host ((T 'Y2xhdWRlLXR1dG9y66W8IOydtCDtj7TrjZTsl5Drp4wg7ISk7LmY7ZW07JqUOiA=') + $full)
  Write-Host (T 'ICDsoITsl60g7ISk7KCVKH5cLmNsYXVkZSnqs7wg7IW4IOyEpOygleydgCDqsbTrk5zrpqzsp4Ag7JWK7JWE7JqULg==')
} else {
  Write-Host ((T 'Y2xhdWRlLXR1dG9y66W8IOyEpOy5mO2VtOyalC4g7JuQ656YIOyEpOygleydgCDri6TsnYwg7Y+0642U7JeQIOuovOyggCDrs7XsgqztlbQg65Gs7JqUOiA=') + "$env:USERPROFILE\.claude\tutor\backup")
}
# Git Bash started from PowerShell cannot read answers, so ask here and pass --yes.
# CLAUDE_TUTOR_YES=1 skips the question (same as install.sh; used by the Windows test).
if ($env:CLAUDE_TUTOR_YES -ne "1") {
  $ans = Read-Host (T '7KeE7ZaJ7ZWg6rmM7JqUPyBbeS9OXQ==')
  if ($ans -notmatch '^[yY]$') { Write-Host (T '7ISk7LmY66W8IOy3qOyGjO2WiOyWtOyalC4='); return }
}
# Use install.sh next to this file when run from an unpacked kit or a clone; otherwise download it.
$local = if ($PSScriptRoot) { Join-Path $PSScriptRoot "install.sh" } else { "" }
if ($local -and (Test-Path $local) -and (Test-Path (Join-Path $PSScriptRoot "kit"))) {
  & $bash $local @args2
} else {
  $base = "https://github.com/woogi-kang/claude-tutor/releases/latest/download"
  $tmp = Join-Path $env:TEMP "claude-tutor-install.sh"
  Invoke-WebRequest -UseBasicParsing "$base/install.sh" -OutFile $tmp
  & $bash $tmp @args2
}
