# Automated SQL Server Backup & Recovery

A database administration project that automates SQL Server 
backups, integrity verification, activity logging, and database 
recovery using PowerShell and T-SQL.

The project uses a sample library database to demonstrate 
recovery following accidental data loss.

## Prerequisites

- [Microsoft SQL Server Developer Edition](https://www.microsoft.com/en-us/sql-server/sql-server-downloads)
- [SQL Server Management Studio (SSMS)](https://learn.microsoft.com/en-us/ssms/install/install)
- Windows PowerShell
- SqlServer PowerShell Module

Install the required PowerShell module:

```powershell
Install-Module SqlServer -Scope CurrentUser
```

## Project Files

| File | Description |
|---|---|
| setup.sql | Creates and populates the sample database |
| backup.ps1 | Automates database backup and verification |
| restore.ps1 | Restores the database and measures recovery time |

## How to Use

### 1. Create the Sample Database

Open `setup.sql` in SQL Server Management Studio and execute 
the script to create `LibraryDB`.

Example output:

| BookID | Title | Author | PublicationYear |
|---|---|---|---|
| 1 | 1984 | George Orwell | 1949 |
| 2 | The Hobbit | J.R.R. Tolkien | 1937 |
| 3 | Pride and Prejudice | Jane Austen | 1813 |
| 4 | Frankenstein | Mary Shelley | 1818 |
| 5 | The Great Gatsby | F. Scott Fitzgerald | 1925 |

### 2. Back Up the Database

Open PowerShell in the database directory and execute:

```powershell
.\backup.ps1
```

Example output should look like this:

```text
2026-12-12 14:30:00 Starting backup: C:\SQLBackups\LibraryDB_20261212_143000_000.bak
2026-12-12 14:30:03 SUCCESS: Backup created and verified.
```

Backups and activity logs are stored in:

```text
C:\SQLBackups\
├── LibraryDB_20261212_143000_000.bak
└── backup.log
```

Ensure the SQL Server service account has read and write 
permissions to the backup directory.

### 3. Simulate Accidental Data Loss

Execute the following query in SSMS to delete a book:

```sql
DELETE FROM LibraryDB.dbo.Books
WHERE Title = 'The Hobbit';

SELECT * FROM LibraryDB.dbo.Books;
```

Example output:

| BookID | Title | Author | PublicationYear |
|---|---|---|---|
| 1 | 1984 | George Orwell | 1949 |
| 3 | Pride and Prejudice | Jane Austen | 1813 |
| 4 | Frankenstein | Mary Shelley | 1818 |
| 5 | The Great Gatsby | F. Scott Fitzgerald | 1925 |

The database now contains four of the original five records.

### 4. Restore the Database

Execute the recovery script using the backup file created 
in Step 2:

```powershell
.\restore.ps1 -BackupFile "C:\SQLBackups\LibraryDB_20261212_143000_000.bak"
```

Replace the example filename with your actual backup filename.

Example output:

```text
RecoveredBooks
--------------
             5

Recovery completed in 2.34 seconds.
```

The backup is restored to `LibraryDB_Recovered` without 
overwriting the original database.

### 5. Verify Database Recovery

Execute the following query in SSMS:

```sql
SELECT * FROM LibraryDB_Recovered.dbo.Books;
```

Example output:

| BookID | Title | Author | PublicationYear |
|---|---|---|---|
| 1 | 1984 | George Orwell | 1949 |
| 2 | The Hobbit | J.R.R. Tolkien | 1937 |
| 3 | Pride and Prejudice | Jane Austen | 1813 |
| 4 | Frankenstein | Mary Shelley | 1818 |
| 5 | The Great Gatsby | F. Scott Fitzgerald | 1925 |

All five original records have been recovered in this example.

## Schedule Automated Backups (Optional)

Use Windows Task Scheduler to automatically execute the 
backup script every day.

| Setting | Value |
|---|---|
| Task Name | SQL Server Daily Backup |
| Trigger | Daily |
| Start Time | 2:00 AM |
| Program | powershell.exe |

Arguments:

```text
-NoProfile -File "C:\Scripts\backup.ps1"
```

Replace the script path with its actual location and configure 
the task to run under an account with the required permissions.

## Troubleshooting

Both scripts connect to `localhost` by default.

If using a named SQL Server instance such as SQLEXPRESS, 
specify the instance when executing the scripts.

**Backup:**

```powershell
.\backup.ps1 -Server "localhost\SQLEXPRESS"
```

**Recovery:**

```powershell
.\restore.ps1 -Server "localhost\SQLEXPRESS" -BackupFile "C:\SQLBackups\LibraryDB_TIMESTAMP.bak"
```

The recovery script will refuse to overwrite an existing 
`LibraryDB_Recovered` database.

