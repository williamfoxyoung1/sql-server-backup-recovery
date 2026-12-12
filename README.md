# Automated SQL Server Backup & Recovery

A beginner-friendly DBA home lab using a five-book library database, PowerShell and SQL Server. Creates timestamped full backups, verifies checksums, logs results, and restores to a separate database without overwriting the original.

## Setup
- Install SQL Server Developer Edition, SSMS and the SqlServer PowerShell module (`Install-Module SqlServer -Scope CurrentUser`).
- Run `setup.sql` in SSMS. Use a local lab instance and Windows authentication. The scripts assume a current SqlServer module and use TrustServerCertificate for local lab connections only; production should use a trusted certificate.
- Create C:\SQLBackups and grant the SQL Server service account access to write/read backups; your script account needs folder access and appropriate SQL backup/restore permissions. Restrict access to the folder.
- Run PowerShell from this repository. For named instances use `-Server 'localhost\SQLEXPRESS'` (or your actual instance).

```powershell
.\backup.ps1
.\restore.ps1 -BackupFile 'C:\SQLBackups\LibraryDB_REPLACE_WITH_ACTUAL_TIMESTAMP.bak'
```

## Recovery drill
After a successful backup, run `DELETE FROM LibraryDB.dbo.Books WHERE Title = N'The Hobbit';` in SSMS (lab database only). Run restore.ps1 with the actual backup path. Compare `SELECT * FROM LibraryDB.dbo.Books;` and `SELECT * FROM LibraryDB_Recovered.dbo.Books;`. Expect four and five rows respectively on the first run. The restore script refuses to overwrite an existing recovery database. For a repeat drill, manually remove the prior recovery database only after verifying it is disposable, or use a fresh lab instance.

## Scheduling
In Windows Task Scheduler create a daily task using powershell.exe with arguments `-NoProfile -File "C:\path\to\backup.ps1"` (replace path). Use a Windows account with appropriate SQL and folder permissions and ensure the module is installed for that account. Test the task manually and review backup.log and task history.

## Learning and validation
Record actual backup duration, file size, restored row count and restore elapsed time. VERIFYONLY is not a substitute for a test restore. This lab uses full copy-only backups, not transaction log or point-in-time recovery. Local backups are not a complete disaster recovery strategy. Future work: retention, off-host copies, encryption and transaction log backups.

Scripts are supplied as a starter implementation; execution against a live SQL Server has not been tested here.
