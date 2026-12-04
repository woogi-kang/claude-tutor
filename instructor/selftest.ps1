# claude-tutor instructor self-test for Windows.
#   irm https://raw.githubusercontent.com/woogi-kang/claude-tutor/main/instructor/selftest.ps1 | iex
# Or from a downloaded kit folder:
#   powershell -NoProfile -ExecutionPolicy Bypass -File instructor\selftest.ps1 [-Yes] [-Screen] [-NoLive]
# What it does:
#   1. Gets the kit (this folder if run from a kit folder, otherwise the main branch zip).
#   2. Tests install.ps1 in Windows PowerShell 5.1 and PowerShell 7 inside an isolated home.
#   3. Runs instructor/selftest.sh in Git Bash: backup, automatic tests, real install into a temp class folder,
#      real Claude Code checks (Haiku), then removes the folder and checks ~/.claude is unchanged.
#   4. Deletes everything it downloaded.
# ASCII only on purpose: PowerShell 5.1 reads BOM-less files as the ANSI code page.
# The report (in Korean) is written by selftest.sh to %USERPROFILE%\claude-tutor-selftest-*.txt
param([switch]$Yes, [switch]$Screen, [switch]$NoLive)
$ErrorActionPreference = "Continue"
# The short command claude-tutor is tested by tools/test_command.sh; here shell files and PATH must stay as they were.
$env:CLAUDE_TUTOR_NO_COMMAND = "1"
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$repo = if ($env:CLAUDE_TUTOR_REPO) { $env:CLAUDE_TUTOR_REPO } else { "woogi-kang/claude-tutor" }
$ref = if ($env:CLAUDE_TUTOR_REF) { $env:CLAUDE_TUTOR_REF } else { "main" }

$gb = @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe") |
  Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $gb) {
  Write-Host "Git Bash not found. Install Git first:  winget install --id Git.Git -e"
  exit 1
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("claude-tutor-selftest-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $tmp | Out-Null
try {
  # 1. Kit source
  $local = $null
  if ($PSScriptRoot) {
    $cand = Split-Path -Parent $PSScriptRoot
    if (Test-Path (Join-Path $cand "install.sh")) { $local = $cand }
  }
  if ($local) {
    $src = $local
  } else {
    Write-Host "Downloading the kit ($repo $ref) ..."
    $zip = Join-Path $tmp "src.zip"
    try {
      [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
      Invoke-WebRequest -UseBasicParsing "https://codeload.github.com/$repo/zip/refs/heads/$ref" -OutFile $zip
    } catch { Write-Host "Download failed. Check the internet connection."; exit 1 }
    Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp "x") -Force
    $src = (Get-ChildItem (Join-Path $tmp "x") -Directory | Select-Object -First 1).FullName
  }

  # 2. install.ps1 tests in an isolated home (tools/test_ps1.ps1 never touches the real profile)
  $extra = Join-Path $tmp "ps1.txt"
  $lines = New-Object System.Collections.Generic.List[string]
  $hosts = @("powershell")
  if (Get-Command pwsh -ErrorAction SilentlyContinue) { $hosts += "pwsh" } else { $lines.Add("skip|pwsh|") }
  Write-Host "Testing install.ps1 in: $($hosts -join ', ') (1-2 min) ..."
  foreach ($h in $hosts) {
    $log = Join-Path $tmp "$h.log"
    $env:RUNNER_TEMP = $tmp
    & $h -NoProfile -ExecutionPolicy Bypass -File (Join-Path $src "tools\test_ps1.ps1") *> $log
    $ok = ($LASTEXITCODE -eq 0)
    $sum = (Select-String -Path $log -Pattern '^PASS \d+, FAIL \d+' | Select-Object -Last 1).Line
    $ver = (Select-String -Path $log -Pattern '^PowerShell (\S+)' | Select-Object -First 1).Matches.Groups[1].Value
    $name = "$h $ver"
    if ($ok) { $lines.Add("ok|$name|$sum") } else {
      $lines.Add("fail|$name|$sum")
      Select-String -Path $log -Pattern '^FAIL ' | Select-Object -First 20 | ForEach-Object { $lines.Add("detail|" + $_.Line) }
    }
  }
  Remove-Item Env:RUNNER_TEMP -ErrorAction SilentlyContinue
  [IO.File]::WriteAllLines($extra, $lines, (New-Object Text.UTF8Encoding($false)))

  # 3. Git Bash self-test with rollback. Paths go in single quotes with forward slashes.
  $a = @()
  if ($Yes) { $a += "--yes" }
  if ($Screen) { $a += "--screen" }
  if ($NoLive) { $a += "--no-live" }
  $s = ($src -replace '\\', '/'); $e = ($extra -replace '\\', '/')
  $cmd = "bash '$s/instructor/selftest.sh' --src '$s' --extra '$e' " + ($a -join " ")
  & $gb -lc $cmd
  $code = $LASTEXITCODE
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
exit $code
