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
# Without Git or Claude Code, offer to install them with winget (only when we may ask questions).
$canAsk = ($env:CLAUDE_TUTOR_YES -ne "1")
$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)
$wingetFlags = @("-e", "--accept-source-agreements", "--accept-package-agreements")
function Update-PathEnv {
  $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User") + ";" + $env:Path
}
function Ask-Yes([string]$q) { $a = Read-Host $q; return ($a -eq "" -or $a -match '^[yY]$') }
function Find-Bash {
  @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe") |
    Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}
if (-not $bash -and $canAsk -and $hasWinget) {
  Write-Host (T 'R2l07J20IOyEpOy5mOuPvCDsnojsp4Ag7JWK7JWE7JqULiBjbGF1ZGUtdHV0b3Ig7ISk7LmY64qUIEdpdCBCYXNo6rCAIO2VtOyalC4=')
  Write-Host "  winget install --id Git.Git -e"
  if (Ask-Yes (T '7KeA6riIIOyEpOy5mO2VoOq5jOyalD8gW1kvbl0=')) {
    & winget install --id Git.Git @wingetFlags
    Update-PathEnv
    $bash = Find-Bash
  }
}
if (-not $bash) {
  Write-Host (T 'R2l0IEJhc2jrpbwg7LC+7KeAIOuqu+2WiOyWtOyalC4g66i87KCAIOyVhOuemCDrqoXroLnsnLzroZwgR2l07J2EIOyEpOy5mO2VmOqzoCDsg4gg7LC97JeQ7IScIOuLpOyLnCDtlbQg7KO87IS47JqULg==')
  Write-Host "  winget install --id Git.Git -e"
  return
}
function Find-Claude {
  if (Get-Command claude -ErrorAction SilentlyContinue) { return $true }
  foreach ($d in @("$env:USERPROFILE\.local\bin", "$env:LOCALAPPDATA\Microsoft\WinGet\Links")) {
    if (Test-Path (Join-Path $d "claude.exe")) { $env:Path = "$d;$env:Path"; return $true }
  }
  return $false
}
if ($canAsk -and -not (Find-Claude)) {
  if ($hasWinget) {
    Write-Host (T 'Q2xhdWRlIENvZGXqsIAg7ISk7LmY64+8IOyeiOyngCDslYrslYTsmpQuIOyVhOuemCDrqoXroLnsnLzroZwg7KeA6riIIOyEpOy5mO2VoCDsiJgg7J6I7Ja07JqULg==')
    Write-Host "  winget install --id Anthropic.ClaudeCode -e"
    if (Ask-Yes (T '7KeA6riIIOyEpOy5mO2VoOq5jOyalD8gW1kvbl0=')) {
      & winget install --id Anthropic.ClaudeCode @wingetFlags
      Update-PathEnv
    }
  }
  if (-not (Find-Claude)) {
    Write-Host (T 'Y2xhdWRlIOuqheugueydhCDrqrsg7LC+7JWY7Ja07JqULiBDbGF1ZGUgQ29kZeulvCDshKTsuZjtlZwg65KkIOyDiCDssL3sl5DshJwg64uk7IucIO2VtCDso7zshLjsmpQu')
    Write-Host "  winget install --id Anthropic.ClaudeCode -e"
    Write-Host (T 'ICB3aW5nZXTsnbQg7JeG7Jy866m0OiBpcm0gaHR0cHM6Ly9jbGF1ZGUuYWkvaW5zdGFsbC5wczEgfCBpZXg=')
    return
  }
  Write-Host (T 'Q2xhdWRlIENvZGXqsIAg7KSA67mE65CQ7Ja07JqULg==')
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
