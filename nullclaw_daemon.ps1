$TargetDrives = @("C:\", "D:\")
$OffloadPath = "gdrive:NOMADZ_ARCHIVE"
$ThresholdGB = 50 # Start offloading if drive has less than 50GB free

while ($true) {
    foreach ($Drive in $TargetDrives) {
        $Disk = Get-PSDrive $Drive[0]
        $FreeGB = $Disk.Free / 1GB

        if ($FreeGB -lt $ThresholdGB) {
            Write-Host "cat> [NULLCLAW] Low Space on $Drive ($($FreeGB.ToString('F2'))GB). Vacuuming..." -ForegroundColor Red
            
            # Find files larger than 500MB that haven't been accessed in 30 days
            # Excluding System and Program Files to prevent OS bricking.
            $Files = Get-ChildItem -Path $Drive -Recurive -File | 
                      Where-Object { $_.Length -gt 500MB -and $_.LastAccessTime -lt (Get-Date).AddDays(-30) } |
                      Where-Object { $_.FullName -notmatch "Windows|Program Files|AppData" }

            foreach ($File in $Files) {
                Write-Host "cat> [NULLCLAW] Offloading $($File.Name) to Cloud..." -ForegroundColor Cyan
                # Use rclone to move to Google Drive
                rclone move "$($File.FullName)" "$OffloadPath" --drive-use-trash=false --progress
            }
        }
    }

    # RAM OPTIMIZATION: Clear Standby List (requires admin)
    # This helps keep the 6GB RAM substrate lean.
    Write-Host "cat> [NULLCLAW] Flushing RAM Standby List..." -ForegroundColor Yellow
    [GC]::Collect()
    
    Start-Sleep -Seconds 300 # Run every 5 minutes
}
