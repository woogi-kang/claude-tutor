# npm CLI Windows test: run the package from PowerShell (no Git Bash shell around it), the way a
# student who types npx in PowerShell or cmd would. node must find Git Bash by itself.
# Usage: pwsh -File tools\test_npm.ps1   (or powershell -File ...)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$w = Join-Path ([IO.Path]::GetTempPath()) ("ct-npm-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Path $w | Out-Null
$pass = 0; $fail = 0
function T([string]$name, [bool]$ok) {
  if ($ok) { $script:pass++; Write-Host "PASS  $name" } else { $script:fail++; Write-Host "FAIL  $name" }
}
# Fake claude command (cmd for where.exe, plain file for Git Bash).
$fb = Join-Path $w "bin"; New-Item -ItemType Directory -Path $fb | Out-Null
Set-Content -Path (Join-Path $fb "claude.cmd") -Value "@echo 0.0.0" -Encoding ascii
[IO.File]::WriteAllText((Join-Path $fb "claude"), "#!/bin/sh`necho 0.0.0`n")
$env:Path = "$fb;$env:Path"

Push-Location $root
try { & npm pack -q --pack-destination $w | Out-Null } finally { Pop-Location }
$tgz = Get-ChildItem $w -Filter "claude-tutor-*.tgz" | Select-Object -First 1
T "npm pack" ($null -ne $tgz)
$pkg = Join-Path $w "pkg"; New-Item -ItemType Directory -Path $pkg | Out-Null
Push-Location $pkg
try { & npm install -q --no-audit --no-fund $tgz.FullName | Out-Null } finally { Pop-Location }
$cli = Join-Path $pkg "node_modules\claude-tutor\cli\claude-tutor.js"
T "package installed" (Test-Path $cli)

$pr = Join-Path $w "practice"; New-Item -ItemType Directory -Path (Join-Path $pr "ch12") | Out-Null
function CT([string]$dir) {
  Push-Location $dir
  try { $o = (& node $cli @args 2>&1 | Out-String) } finally { Pop-Location }
  return $o
}
$o = CT $pr init --yes
Write-Host $o
T "init --yes" (Test-Path (Join-Path $pr ".claude\tutor\VERSION"))
T "subfolder linked" (Test-Path (Join-Path $pr "ch12\.claude\settings.json"))
$o = CT (Join-Path $pr "ch12") status
T "status from subfolder" ($o -match "Level1")
$o = CT $pr level 2 WRONG
T "wrong code keeps Level1" ((Get-Content (Join-Path $pr ".claude\tutor\level")).Trim() -eq "1")
$o = CT $pr doctor
Write-Host $o
T "doctor finds Git Bash" ($o -match "bash\s+.*bash\.exe")
T "doctor passes" ($LASTEXITCODE -eq 0)
$env:CLAUDE_TUTOR_LATEST = ""
$o = CT $pr update
T "update keeps install" (Test-Path (Join-Path $pr ".claude\tutor\VERSION"))
# Short command: npm install -g into a temp prefix, then run claude-tutor from PATH.
$g = Join-Path $w "g"; New-Item -ItemType Directory -Path $g | Out-Null
$env:NPM_CONFIG_PREFIX = $g
$env:CLAUDE_TUTOR_LATEST = ""
& npm install -g -q --no-audit --no-fund $tgz.FullName | Out-Null
$env:Path = "$g;$env:Path"
T "short command on PATH" ([bool](Get-Command claude-tutor -ErrorAction SilentlyContinue))
Push-Location (Join-Path $pr "ch12")
try { $o = (& claude-tutor doctor 2>&1 | Out-String) } finally { Pop-Location }
T "doctor sees the short command" ($o -match "short command added")
Push-Location $pr
try { $o = (& claude-tutor update 2>&1 | Out-String) } finally { Pop-Location }
T "claude-tutor update" ($o -match "run:  claude-tutor update")
$o = CT $pr uninstall --yes
T "uninstall" (-not (Test-Path (Join-Path $pr ".claude")))

Remove-Item -Recurse -Force $w -ErrorAction SilentlyContinue
Write-Host "npm test (PowerShell): pass $pass, fail $fail"
if ($fail -gt 0) { exit 1 }
