param(
    [string]$Server = 'localhost',
    [string]$BackupFolder = 'C:\SQLBackups'
)
$ErrorActionPreference = 'Stop'
Import-Module SqlServer
New-Item -ItemType Directory -Path $BackupFolder -Force | Out-Null
$log = Join-Path $BackupFolder 'backup.log'
$file = Join-Path $BackupFolder ('LibraryDB_' + (Get-Date -Format 'yyyyMMdd_HHmmss_fff') + '.bak')
$escaped = $file.Replace("'", "''")
function Write-Log($Message) {
    $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Message"
    Add-Content -LiteralPath $log -Value $line
    Write-Host $line
}
try {
    Write-Log "Starting backup: $file"
    Invoke-Sqlcmd -ServerInstance $Server -Database master -Query "BACKUP DATABASE [LibraryDB] TO DISK = N'$escaped' WITH COPY_ONLY, CHECKSUM;" -QueryTimeout 0 -AbortOnError -ErrorAction Stop -TrustServerCertificate
    Invoke-Sqlcmd -ServerInstance $Server -Database master -Query "RESTORE VERIFYONLY FROM DISK = N'$escaped' WITH CHECKSUM;" -QueryTimeout 0 -AbortOnError -ErrorAction Stop -TrustServerCertificate
    Write-Log 'SUCCESS: Backup created and verified.'
} catch {
    Write-Log "FAILURE: $($_.Exception.Message)"
    throw
}
