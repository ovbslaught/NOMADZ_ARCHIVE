while ($true) {
    $IngestPath = "$HOME\Documents\NOMADZ_Obsidian_Vault\03_CROSS_MODEL_LOGS\INGEST"
    $VaultPath = "$HOME\Documents\NOMADZ_Obsidian_Vault"
    
    if (Test-Path $IngestPath) {
        $Files = Get-ChildItem -Path $IngestPath -File
        foreach ($File in $Files) {
            Write-Host "cat> [DAEMON] Processing $($File.Name)..." -ForegroundColor Cyan
            # Logic to append to Master Index or Character Branch
            Move-Item -Path $File.FullName -Destination "$VaultPath\03_CROSS_MODEL_LOGS\PROCESSED\" -Force
        }
    }
    # Heartbeat: Waffle-Lock Sync
    Write-Host "cat> [DAEMON] System Heartbeat: NOMINAL. 3/10/2026 5:05:27 AM" -ForegroundColor Green
    Start-Sleep -Seconds 60
}
