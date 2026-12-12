param(
    [string]$Server = 'localhost',
    [Parameter(Mandatory=$true)][string]$BackupFile
)
$ErrorActionPreference = 'Stop'
Import-Module SqlServer
$BackupFile = (Resolve-Path -LiteralPath $BackupFile).Path
$escaped = $BackupFile.Replace("'", "''")
$target = 'LibraryDB_Recovered'
function Run-Sql($Query) {
    Invoke-Sqlcmd -ServerInstance $Server -Database master -Query $Query -QueryTimeout 0 -AbortOnError -ErrorAction Stop -TrustServerCertificate
}
$watch = [System.Diagnostics.Stopwatch]::StartNew()
try {
    $info = Run-Sql "SELECT DB_ID(N'$target') AS TargetID, CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS nvarchar(4000)) AS DataPath, CAST(SERVERPROPERTY('InstanceDefaultLogPath') AS nvarchar(4000)) AS LogPath;"
    if ($info.TargetID -ne [DBNull]::Value -and $null -ne $info.TargetID) { throw 'Recovery database already exists. No database will be overwritten.' }
    Run-Sql "RESTORE VERIFYONLY FROM DISK = N'$escaped' WITH CHECKSUM;"
    $files = @(Run-Sql "RESTORE FILELISTONLY FROM DISK = N'$escaped';")
    if ($files.Count -ne 2 -or @($files | Where-Object Type -eq 'D').Count -ne 1 -or @($files | Where-Object Type -eq 'L').Count -ne 1) { throw 'This beginner lab supports one data file and one log file only.' }
    $data = ($files | Where-Object Type -eq 'D').LogicalName.Replace("'", "''")
    $log = ($files | Where-Object Type -eq 'L').LogicalName.Replace("'", "''")
    $dataPath = (Join-Path $info.DataPath "$target.mdf").Replace("'", "''")
    $logPath = (Join-Path $info.LogPath "${target}_log.ldf").Replace("'", "''")
    Run-Sql "RESTORE DATABASE [$target] FROM DISK = N'$escaped' WITH MOVE N'$data' TO N'$dataPath', MOVE N'$log' TO N'$logPath', CHECKSUM, RECOVERY;"
    $watch.Stop()
    Run-Sql "SELECT COUNT(*) AS RecoveredBooks FROM [$target].dbo.Books;" | Format-Table -AutoSize
    Write-Host "Recovery completed in $([math]::Round($watch.Elapsed.TotalSeconds, 2)) seconds."
} catch {
    Write-Error $_ -ErrorAction Continue
    throw
}
