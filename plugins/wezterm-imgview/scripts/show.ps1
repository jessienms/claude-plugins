# 이미지 경로를 뷰어 목록에 덧붙이고, 뷰어 창이 없으면 Claude 창 위쪽에 하나 연다.
# 사용: pwsh -NoProfile -File show.ps1 <이미지 경로> [...]
# 상태는 Claude 가 도는 WezTerm 창(pane)마다 따로 둔다 — 세션 여러 개가 각자 자기 뷰어를 쓴다.
param([Parameter(ValueFromRemainingArguments)][string[]]$Paths)

if ($env:CLAUDE_IMGVIEW -eq '0') { return }
if (-not $env:WEZTERM_PANE) { Write-Output 'WezTerm 밖이라 건너뜀'; return }
if (-not (Get-Command wezterm -ErrorAction SilentlyContinue)) { Write-Output 'wezterm CLI 없음 — 건너뜀'; return }
if (-not $Paths) { Write-Output '사용: show.ps1 <이미지 경로> [...]'; return }

$dir = Join-Path (Join-Path $HOME '.claude/imgview') $env:WEZTERM_PANE
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$list  = Join-Path $dir 'list.txt'
$state = Join-Path $dir 'pane.txt'

$full = @(foreach ($p in $Paths) {
    $r = Resolve-Path -LiteralPath $p -ErrorAction SilentlyContinue
    if ($r) { $r.Path } else { Write-Output "파일 없음: $p" }
})
if ($full.Count -eq 0) { return }

# Claude 가 이미지를 병렬로 Read 하면 훅이 동시에 돈다. 잠그지 않으면 저마다 "뷰어 없음"으로 보고
# 창을 하나씩 열어 버리므로, 목록 추가부터 창 번호 저장까지를 Claude 창별로 한 번에 하나씩만 하게 한다
$mutex = [System.Threading.Mutex]::new($false, "claude-imgview-$env:WEZTERM_PANE")
$locked = $false
try {
    # 훅 제한 시간(10초) 안에 끝나도록 기다림에 상한을 둔다
    try { $locked = $mutex.WaitOne(6000) }
    catch [System.Threading.AbandonedMutexException] { $locked = $true }   # 앞 훅이 도중에 죽음 — 잠금은 넘겨받았다
    if (-not $locked) { Write-Output '다른 show.ps1 이 끝나지 않아 건너뜀'; return }

    # 바로 앞 항목과 같은 경로(같은 이름으로 덮어쓴 스크린샷 등)는 덧붙이지 않고 다시 그리게만 한다
    $last = if (Test-Path -LiteralPath $list) { Get-Content -LiteralPath $list -Encoding utf8 -Tail 1 } else { $null }
    $add = @($full | Where-Object { $_ -ne $last })
    if ($add.Count -gt 0) {
        Add-Content -LiteralPath $list -Value $add -Encoding utf8
    } else {
        (Get-Item -LiteralPath $list).LastWriteTimeUtc = [DateTime]::UtcNow
    }

    # 뷰어 창이 살아 있으면 목록만 갱신하고 끝
    if (Test-Path -LiteralPath $state) {
        $paneId = (Get-Content -LiteralPath $state -Raw).Trim()
        $alive = wezterm cli list --format json | ConvertFrom-Json | Where-Object { "$($_.pane_id)" -eq $paneId }
        if ($alive) { Write-Output "viewer pane $paneId 갱신"; return }
    }

    $viewer = Join-Path $PSScriptRoot 'imgview.ps1'
    $paneId = wezterm cli split-pane --pane-id $env:WEZTERM_PANE --top --percent 45 -- pwsh -NoProfile -NoLogo -File "$viewer" -List "$list"
    if ($paneId) {
        Set-Content -LiteralPath $state -Value $paneId.Trim()
        Write-Output "viewer pane $($paneId.Trim()) 열림"
    }
} finally {
    if ($locked) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
