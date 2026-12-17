# Read 도구가 연 파일이 이미지면 뷰어로 보낸다.
$ErrorActionPreference = 'SilentlyContinue'
$payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
$path = $payload.tool_input.file_path
if (-not $path) { exit 0 }
# Windows 에서 Git Bash 형식(/c/...) 경로가 오면 드라이브 경로로 바꾼다
if ($IsWindows -and $path -match '^/([a-zA-Z])/(.*)$') { $path = "$($Matches[1]):/$($Matches[2])" }
if ($path -notmatch '\.(png|jpe?g|gif|bmp|webp)$') { exit 0 }
if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { exit 0 }
& (Join-Path $PSScriptRoot 'show.ps1') $path | Out-Null
exit 0
