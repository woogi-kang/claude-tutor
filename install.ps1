# claude-tutor install: PowerShell entry point. Git Bash runs install.sh for the real work.
# Go into the class folder first; the kit goes into THAT folder only (not ~\.claude):
#   cd ~\practice
#   irm https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.ps1 | iex
# Running the same line again in the same folder updates the kit (level and study notes are kept).
#   .\install.ps1 -Project C:\tutor-test     (install into another folder)
# This file is generated from tools/install.ps1.src by tools/build_ps1.py.
# Messages are English and the file is ASCII only: Windows PowerShell 5.1 reads BOM-less files
# as the ANSI code page and a legacy console may not show Korean.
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
  Write-Host "Git is not installed. claude-tutor is installed by Git Bash."
  Write-Host "  winget install --id Git.Git -e"
  if (Ask-Yes "Install it now? [Y/n]") {
    & winget install --id Git.Git @wingetFlags
    Update-PathEnv
    $bash = Find-Bash
  }
}
if (-not $bash) {
  Write-Host "Git Bash not found. Install Git with the command below, then try again in a new window."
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
    Write-Host "Claude Code is not installed. It can be installed now with:"
    Write-Host "  winget install --id Anthropic.ClaudeCode -e"
    if (Ask-Yes "Install it now? [Y/n]") {
      & winget install --id Anthropic.ClaudeCode @wingetFlags
      Update-PathEnv
    }
  }
  if (-not (Find-Claude)) {
    Write-Host "claude command not found. Install Claude Code, then try again in a new window."
    Write-Host "  winget install --id Anthropic.ClaudeCode -e"
    Write-Host "  Without winget: irm https://claude.ai/install.ps1 | iex"
    return
  }
  Write-Host "Claude Code is ready. Log in when you first run claude."
}
$args2 = @("--yes")
# Default: the folder PowerShell is in now.
if (-not $Project) { $Project = (Get-Location -PSProvider FileSystem).Path }
$full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Project)
if ($full.TrimEnd('\') -eq $env:USERPROFILE.TrimEnd('\')) {
  Write-Host "You are in your home folder. Go into your class folder first, then run the same line again:"
  Write-Host "  mkdir ~\practice -Force; cd ~\practice"
  return
}
# Git Bash understands C:/Users/... and turns it into /c/Users/...
$args2 += @("--project", ($full -replace '\\', '/'))
if (Test-Path (Join-Path $full ".claude\tutor\VERSION")) {
  Write-Host ("Updating claude-tutor in this folder: " + $full)
  Write-Host "  Your level and study notes are kept."
} else {
  Write-Host ("Installing claude-tutor into this folder: " + $full)
  Write-Host "  The tutor is on only when you run claude in this folder. ~\.claude is not touched; the short command claude-tutor goes in ~\.local\bin."
}
# Git Bash started from PowerShell cannot read answers, so ask here and pass --yes.
# CLAUDE_TUTOR_YES=1 skips the question (same as install.sh; used by the Windows test).
if ($env:CLAUDE_TUTOR_YES -ne "1") {
  $ans = Read-Host "Continue? [y/N]"
  if ($ans -notmatch '^[yY]$') { Write-Host "Install cancelled."; return }
}
# Use install.sh next to this file when run from an unpacked kit or a clone; otherwise download it.
$local = if ($PSScriptRoot) { Join-Path $PSScriptRoot "install.sh" } else { "" }
if ($local -and (Test-Path $local) -and (Test-Path (Join-Path $PSScriptRoot "kit"))) {
  & $bash $local @args2
} else {
  $base = "https://github.com/woogi-kang/claude-tutor/releases/latest/download"
  # Save install.sh in TEMP; if TEMP cannot be written, use the class folder. Try the download up to 3 times.
  $tmp = $null
  foreach ($dir in @($env:TEMP, $env:USERPROFILE, $full)) {
    if (-not $dir) { continue }
    try { $t = Join-Path $dir "claude-tutor-install.sh"; [IO.File]::WriteAllText($t, "test"); $tmp = $t; break } catch {}
  }
  if (-not $tmp) { Write-Host "Cannot write a temporary file (tried TEMP, home, this folder). Check free disk space."; return }
  $ok = $false
  for ($i = 1; $i -le 3 -and -not $ok; $i++) {
    try { Invoke-WebRequest -UseBasicParsing "$base/install.sh" -OutFile $tmp; $ok = $true }
    catch { Write-Host ("  Download failed (" + $_.Exception.Message + "). Trying again..."); Start-Sleep -Seconds (3 * $i) }
  }
  if (-not $ok) { Write-Host "Download failed. Check the internet connection and run the same line again."; return }
  & $bash $tmp @args2
  Remove-Item $tmp -ErrorAction SilentlyContinue
}
