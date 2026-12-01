# claude-tutor 설치: PowerShell 진입점. 실제 설치는 Git Bash가 install.sh 로 해요.
#   irm https://github.com/woogi-kang/claude-tutor/releases/latest/download/install.ps1 | iex
$ErrorActionPreference = "Stop"
$bash = @(
  "$env:ProgramFiles\Git\bin\bash.exe",
  "${env:ProgramFiles(x86)}\Git\bin\bash.exe",
  "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $bash) {
  Write-Host "Git Bash를 찾지 못했어요. 먼저 아래 명령으로 Git을 설치하고 새 창에서 다시 해 주세요."
  Write-Host "  winget install --id Git.Git -e"
  return
}
Write-Host "claude-tutor를 설치해요. 원래 설정은 $env:USERPROFILE\.claude\tutor\backup 에 먼저 복사해 둬요."
# PowerShell에서 띄운 Git Bash는 질문에 답을 못 받아서, 여기서 묻고 --yes 로 넘겨요.
$ans = Read-Host "진행할까요? [y/N]"
if ($ans -notmatch '^[yY]$') { Write-Host "설치를 취소했어요."; return }
$base = "https://github.com/woogi-kang/claude-tutor/releases/latest/download"
$tmp = Join-Path $env:TEMP "claude-tutor-install.sh"
Invoke-WebRequest -UseBasicParsing "$base/install.sh" -OutFile $tmp
& $bash $tmp --yes
