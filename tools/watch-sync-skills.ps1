<#
  Watches D:\Projects\claude_skill for file changes and mirrors the mapped
  skill folders into the vn_bombtank_client project's .claude/skills directory.
  Run manually in a PowerShell window while editing skills; Ctrl+C to stop.
#>

$SourceRoot = "D:\Projects\claude_skill"
$DestRoot   = "D:\Projects\vn_bombtank_client\bombtank_rework\.claude\skills"

$Mappings = @(
    @{ Source = "BoomXSkill\create-feature";           Dest = "create-feature" }
    @{ Source = "BoomXSkill\end-feature";              Dest = "end-feature" }
    @{ Source = "BoomXSkill\update-feature";           Dest = "update-feature" }
    @{ Source = "BoomXSkill\worktree";                 Dest = "worktree" }
    @{ Source = "Global\unity-convention-check";       Dest = "unity-convention-check" }
    @{ Source = "Global\unity-localization";           Dest = "unity-localization" }
)

function Sync-Skills {
    $timestamp = Get-Date -Format "HH:mm:ss"
    foreach ($map in $Mappings) {
        $src = Join-Path $SourceRoot $map.Source
        $dst = Join-Path $DestRoot $map.Dest

        if (-not (Test-Path $src)) {
            Write-Warning "[$timestamp] Bo qua (khong ton tai nguon): $src"
            continue
        }

        try {
            $output = robocopy $src $dst /MIR /NFL /NDL /NP /NJH /NJS /R:1 /W:1
            if ($LASTEXITCODE -ge 8) {
                Write-Error "[$timestamp] Loi sync $($map.Dest): robocopy exit code $LASTEXITCODE"
            }
            else {
                Write-Host "[$timestamp] Da sync: $($map.Dest)" -ForegroundColor Green
            }
        }
        catch {
            Write-Error "[$timestamp] Loi sync $($map.Dest): $_"
        }
    }
}

Write-Host "Dang chay sync lan dau..." -ForegroundColor Cyan
Sync-Skills

$watcher = New-Object System.IO.FileSystemWatcher $SourceRoot
$watcher.IncludeSubdirectories = $true
$watcher.NotifyFilter = [System.IO.NotifyFilters]'LastWrite, FileName, DirectoryName, Size'

Write-Host "Dang theo doi thay doi trong $SourceRoot (Ctrl+C de dung)..." -ForegroundColor Cyan

while ($true) {
    $result = $watcher.WaitForChanged([System.IO.WatcherChangeTypes]::All, 2000)
    if (-not $result.TimedOut) {
        # Debounce: doi den khi khong con thay doi moi trong 1.5s roi moi sync
        do {
            $more = $watcher.WaitForChanged([System.IO.WatcherChangeTypes]::All, 1500)
        } while (-not $more.TimedOut)

        Sync-Skills
    }
}
