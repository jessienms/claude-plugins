# WezTerm 위쪽 창 하나에서 이미지를 넘겨 보는 뷰어. show.ps1 이 띄운다.
# show.ps1 이 목록 파일에 경로를 덧붙이면 최신 이미지로 따라간다.
# 키: ← / p 이전, → / n 다음, Home 처음, End 최신, r 다시 그리기, q / Esc 종료
param([Parameter(Mandatory)][string]$List)

$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

function Read-List {
    if (-not (Test-Path -LiteralPath $List)) { return @() }
    @(Get-Content -LiteralPath $List -Encoding utf8 | Where-Object { $_.Trim() -ne '' })
}

function Get-ListStamp {
    $f = Get-Item -LiteralPath $List
    if ($f) { "$($f.LastWriteTimeUtc.Ticks):$($f.Length)" } else { '' }
}

# imgcat 이 터미널에 보낸 질의의 응답이 입력으로 들어오므로 버린다
function Clear-Input {
    Start-Sleep -Milliseconds 300
    while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
}

$script:canReadSize = $true
try { Add-Type -AssemblyName System.Drawing -ErrorAction Stop } catch { $script:canReadSize = $false }

# 원본을 그대로 보내면 큰 스크린샷이 WezTerm 의 GPU 이미지 공간을 크게 차지해
# 다른 창에 잔상이 남는 일이 있다 — 표시할 픽셀 폭만큼 미리 줄여 보낸다
function Get-ResizeArgs {
    param([string]$Path, [int]$Cols)
    $pane = wezterm cli list --format json | ConvertFrom-Json | Where-Object { "$($_.pane_id)" -eq "$env:WEZTERM_PANE" }
    if (-not $pane -or -not $pane.size.cols) { return @() }
    $targetW = [int][Math]::Floor($pane.size.pixel_width / $pane.size.cols * $Cols)
    if ($targetW -lt 16) { return @() }

    if ($script:canReadSize) {
        try {
            $img = [System.Drawing.Image]::FromFile($Path)
            $w = $img.Width; $h = $img.Height
            $img.Dispose()
            if ($w -le $targetW) { return @() }   # 이미 작으면 그대로
            $targetH = [Math]::Max(1, [int][Math]::Round($h * $targetW / $w))
            return @('--resize', "${targetW}x${targetH}")
        } catch { }
    }
    # 크기를 못 읽으면 면적 상한만 건다(정사각형 기준)
    return @('--max-pixels', [string]([long]$targetW * $targetW))
}

function Show-Current {
    param([string[]]$Items, [int]$Index)
    Clear-Host
    [Console]::Write("`e[3J")   # 스크롤백에 남은 이전 이미지 지우기
    if ($Items.Count -eq 0) {
        Write-Host '표시할 이미지 없음 — 대기 중 (q 종료)' -ForegroundColor DarkGray
        return
    }
    $path = $Items[$Index]
    $name = Split-Path $path -Leaf
    # 메뉴는 각자 한 줄씩, 이미지는 그 아래 새 줄부터
    Write-Host ("[{0}/{1}] {2}" -f ($Index + 1), $Items.Count, $name) -ForegroundColor Cyan
    Write-Host '←/p 이전  →/n 다음  Home/End 처음/최신  r 다시 그리기  q 종료  (길면 휠로 스크롤)' -ForegroundColor DarkGray
    Write-Host ''
    if (-not (Test-Path -LiteralPath $path)) {
        Write-Host "파일 없음: $path" -ForegroundColor Red
        return
    }
    # 폭을 창에 맞추고(비율 유지) 높이는 제한하지 않는다 — 길면 스크롤로 본다
    $cols = [Math]::Max(10, [Console]::WindowWidth - 1)
    # Windows ConPTY 는 줄바꿈을 늦게 내보내 커서가 메뉴 끝에 머물 수 있어 위치를 직접 지정(메뉴 2줄+빈 줄 아래)
    $imgArgs = @('--position', '0,3', '--width', $cols) + (Get-ResizeArgs $path $cols)
    wezterm imgcat @imgArgs "$path"
    Clear-Input
}

function Exit-Viewer {
    # 목록과 창 번호를 지워 다음 show 때 새 창·새 목록으로 시작
    Remove-Item -LiteralPath (Split-Path $List -Parent) -Recurse -Force
    exit
}

$items = Read-List
$index = [Math]::Max(0, $items.Count - 1)
$stamp = Get-ListStamp
# 커서를 숨기지 않는다: Windows ConPTY 는 커서가 숨겨져 있으면 커서 이동을 WezTerm 에 보내지 않는다.
# 그러면 imgcat 의 이미지가 --position 대신 옛 커서 자리(창 오른쪽 끝)에 박혀 창 폭 밖으로 넘치고,
# WezTerm 은 넘친 칸을 잘라내지 않아 옆 창 위에 이미지가 드리워진다. 넘친 칸은 Clear-Host 로도 지워지지 않는다.

# 창이 막 분할된 직후엔 크기·ConPTY 상태가 안정되지 않아 첫 그림이 어긋난다 — 잠깐 기다렸다 그리고, 한 번 더 그린다
Start-Sleep -Milliseconds 700
$lastSize = "$([Console]::WindowWidth)x$([Console]::WindowHeight)"
Show-Current $items $index
Start-Sleep -Milliseconds 800
Show-Current $items $index

while ($true) {
    $redraw = $false

    # 목록이 바뀌면(새 이미지·같은 경로 재요청) 최신으로 이동해 다시 그림
    $s = Get-ListStamp
    if ($s -ne $stamp) {
        $stamp = $s
        $items = Read-List
        $index = [Math]::Max(0, $items.Count - 1)
        $redraw = $true
    }

    # 창 크기가 바뀌면 다시 그림
    $size = "$([Console]::WindowWidth)x$([Console]::WindowHeight)"
    if ($size -ne $lastSize) { $lastSize = $size; $redraw = $true }

    while ([Console]::KeyAvailable) {
        $k = [Console]::ReadKey($true)
        switch ($k.Key) {
            'LeftArrow'  { if ($index -gt 0) { $index--; $redraw = $true } }
            'P'          { if ($index -gt 0) { $index--; $redraw = $true } }
            'RightArrow' { if ($index -lt $items.Count - 1) { $index++; $redraw = $true } }
            'N'          { if ($index -lt $items.Count - 1) { $index++; $redraw = $true } }
            'Home'       { $index = 0; $redraw = $true }
            'End'        { $index = [Math]::Max(0, $items.Count - 1); $redraw = $true }
            'R'          { $redraw = $true }
            'Q'          { Exit-Viewer }
            'Escape'     { Exit-Viewer }
        }
    }

    if ($redraw) { Show-Current $items $index }
    Start-Sleep -Milliseconds 200
}
