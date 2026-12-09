# Windows test for install.ps1. Runs in Windows PowerShell 5.1 and PowerShell 7.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\test_ps1.ps1
#   pwsh -NoProfile -File tools\test_ps1.ps1
# ASCII only on purpose: PowerShell 5.1 reads BOM-less files as the ANSI code page.
# Korean names are built from code points.
$ErrorActionPreference = "Continue"
# The short command claude-tutor (user PATH, ~/.local/bin) is tested by tools/test_command.sh.
$env:CLAUDE_TUTOR_NO_COMMAND = "1"
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$root = Split-Path -Parent $PSScriptRoot
$script:P = 0; $script:F = 0
function T([string]$name, [bool]$ok) {
  if ($ok) { $script:P++; Write-Host "PASS  $name" } else { $script:F++; Write-Host "FAIL  $name" }
}
function K([int[]]$cps) { -join ($cps | ForEach-Object { [char]$_ }) }
$hong = K 0xD64D,0xAE38,0xB3D9          # a Korean user name
$test = K 0xD14C,0xC2A4,0xD2B8          # a Korean folder name
$gb = "$env:ProgramFiles\Git\bin\bash.exe"
Write-Host "PowerShell $($PSVersionTable.PSVersion) / $gb"
T "Git Bash found" (Test-Path $gb)

# Isolated home with a space and Korean letters, like C:\Users\Kim Minsu or C:\Users\<Korean name>.
$work = Join-Path $env:RUNNER_TEMP ("ps1-" + $PSVersionTable.PSVersion.Major)
if (-not $env:RUNNER_TEMP) { $work = Join-Path $env:TEMP ("ps1-" + $PSVersionTable.PSVersion.Major) }
Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
$home2 = Join-Path $work ("Kim " + $hong)
New-Item -ItemType Directory -Force (Join-Path $home2 ".claude") | Out-Null
Set-Content -Path (Join-Path $home2 ".claude\settings.json") -Value '{"theme":"dark"}' -NoNewline
# Fake claude command so install.sh's check passes.
$fake = Join-Path $work "fakebin"
New-Item -ItemType Directory -Force $fake | Out-Null
[IO.File]::WriteAllText((Join-Path $fake "claude"), "#!/bin/sh`necho 0.0.0`n")
$env:PATH = "$fake;$env:PATH"
$env:HOME = $home2
$env:USERPROFILE = $home2
$env:CLAUDE_TUTOR_YES = "1"
$env:SHELL = "/usr/bin/bash"

# 1. In the home folder: refused, nothing is created.
# Run install.ps1 with the same PowerShell that runs this test (5.1 or 7).
$self = (Get-Process -Id $PID).Path
$ps1 = Join-Path $root "install.ps1"
Push-Location $home2
$out = & $self -NoProfile -ExecutionPolicy Bypass -File $ps1 2>&1 | Out-String
Pop-Location
T "home folder: refused" (-not (Test-Path (Join-Path $home2 ".claude\tutor")))
T "home folder: tells to go into the class folder" ($out -match 'practice')

# 2. Default install into the current folder (home has a space and Korean letters)
$prac = Join-Path $home2 "practice"
New-Item -ItemType Directory -Force $prac | Out-Null
Push-Location $prac
$out = & $self -NoProfile -ExecutionPolicy Bypass -File $ps1 2>&1 | Out-String
Pop-Location
$tutor = Join-Path $prac ".claude\tutor"
T "folder install: level file" ((Test-Path (Join-Path $tutor "level")) -and ((Get-Content (Join-Path $tutor "level")) -eq "1"))
if (-not (Test-Path (Join-Path $tutor "level"))) { Write-Host $out }
$praw = Get-Content -Raw -Encoding UTF8 (Join-Path $prac ".claude\settings.json")
T "folder install: settings has hooks" ($praw -match 'prompt_gate')
T "folder install: model is sonnet" ($praw -match '"model": "sonnet"')
T "folder install: paths use ~/practice" ($praw -match '~/practice/\.claude/tutor/bin/statusline\.sh')
T "folder install: global settings untouched" ((Get-Content -Raw (Join-Path $home2 ".claude\settings.json")) -eq '{"theme":"dark"}')
T "folder install: no global tutor folder" (-not (Test-Path (Join-Path $home2 ".claude\tutor")))
T "installer messages are English" ($out -match "Installing claude-tutor into this folder")
$chk = & $gb -lc 'cd ~/practice && bash .claude/tutor/bin/claude-tutor check' 2>&1 | Out-String
T "claude-tutor check passes in Git Bash" ($LASTEXITCODE -eq 0)
if ($LASTEXITCODE -ne 0) { Write-Host $chk }
# Running the same line again in the same folder is the update.
Push-Location $prac
$out = & $self -NoProfile -ExecutionPolicy Bypass -File $ps1 2>&1 | Out-String
Pop-Location
T "same line again: update message" ($out -match "Updating claude-tutor")
T "same line again: still Level1" ((Get-Content (Join-Path $tutor "level")) -eq "1")

# (PowerShell 5.1 drops double quotes inside native arguments, so the lines above avoid them.)
# Run the hook exactly as Claude Code does on Windows: the command string from settings.json through Git Bash.
$settings = $praw | ConvertFrom-Json
$ups = $settings.hooks.UserPromptSubmit[0].hooks[0].command
$ptu = $settings.hooks.PreToolUse[0].hooks[0].command
$slc = $settings.statusLine.command
function RunHook([string]$cmd, [string]$json) {
  $tmp = Join-Path $work "in.json"
  [IO.File]::WriteAllText($tmp, $json, (New-Object Text.UTF8Encoding($false)))
  $p = Start-Process -FilePath $gb -ArgumentList @("-c", "`"$($cmd.Replace('"','\"'))`"") -RedirectStandardInput $tmp -NoNewWindow -Wait -PassThru `
       -RedirectStandardOutput (Join-Path $work "o.txt") -RedirectStandardError (Join-Path $work "e.txt")
  return $p.ExitCode
}
$make = '{"prompt":"' + (K 0xB85C,0xADF8,0xC778) + ' ' + (K 0xB9CC,0xB4E4,0xC5B4,0xC918) + '"}'   # "login make-it-for-me"
$explain = '{"prompt":"margin ' + (K 0xC124,0xBA85,0xD574,0xC918) + '"}'                     # "explain"
T "settings hook from PowerShell: make-it request blocked" ((RunHook $ups $make) -eq 2)
T "settings hook from PowerShell: explain request passes" ((RunHook $ups $explain) -eq 0)
T "settings hook from PowerShell: git push blocked" ((RunHook $ptu '{"tool_input":{"command":"git push origin main"}}') -eq 2)
T "settings hook from PowerShell: ls passes" ((RunHook $ptu '{"tool_input":{"command":"ls -la"}}') -eq 0)
$null = RunHook $slc '{"model":{"display_name":"Opus"},"context_window":{"used_percentage":42}}'
$sl = [IO.File]::ReadAllText((Join-Path $work "o.txt"), [Text.Encoding]::UTF8)
T "status line: Level1 and 42%" (($sl -match 'Level1') -and ($sl -match '42%'))
T "status line: no broken bytes" (-not ($sl -match [char]0xFFFD))

# 3. uninstall from the folder removes the kit and leaves global settings alone
& $gb -lc 'cd ~/practice && bash .claude/tutor/uninstall.sh --yes' 2>&1 | Out-Null
T "uninstall: tutor folder gone" (-not (Test-Path $tutor))
T "uninstall: folder .claude gone" (-not (Test-Path (Join-Path $prac ".claude")))
T "uninstall: global settings untouched" ((Get-Content -Raw (Join-Path $home2 ".claude\settings.json")) -eq '{"theme":"dark"}')

# 4. -Project with a Korean folder name outside home
$proj = Join-Path $work ("tutor-" + $test)
& $self -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "install.ps1") -Project $proj 2>&1 | Out-Null
T "-Project: Korean folder" (Test-Path (Join-Path $proj ".claude\tutor\level"))
T "-Project: global .claude untouched" (-not (Test-Path (Join-Path $home2 ".claude\tutor")))
if (Test-Path (Join-Path $proj ".claude\settings.json")) {
  $ps = Get-Content -Raw -Encoding UTF8 (Join-Path $proj ".claude\settings.json") | ConvertFrom-Json
  T "-Project: hook blocks make-it request" ((RunHook $ps.hooks.UserPromptSubmit[0].hooks[0].command $make) -eq 2)
}

# 5. folder outside home with a space is refused and nothing is created
$sp = Join-Path $work "tutor test"
& $self -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root "install.ps1") -Project $sp 2>&1 | Out-Null
T "folder with a space: refused, folder not created" (-not (Test-Path $sp))

Write-Host ""
Write-Host "PASS $script:P, FAIL $script:F"
if ($script:F -gt 0) { exit 1 }
