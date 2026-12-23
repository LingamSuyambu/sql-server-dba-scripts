/*
  Last backup of every database

  Shows:      Last full, differential and log backup, with a flag for anything that looks wrong.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: Read access to msdb (db_datareader in msdb is enough)
  Notes:      The flag uses 7 days for full and 24 hours for log backups: change them to match
              your own targets. Copy-only and availability group secondary backups need a manual
              look.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-backup-types-and-recovery.html

  Read-only. License: MIT.
*/
WITH b AS (
    SELECT d.name,
           d.recovery_model_desc,
           MAX(CASE WHEN bs.type = 'D' THEN bs.backup_finish_date END) AS last_full,
           MAX(CASE WHEN bs.type = 'I' THEN bs.backup_finish_date END) AS last_diff,
           MAX(CASE WHEN bs.type = 'L' THEN bs.backup_finish_date END) AS last_log
    FROM sys.databases AS d
    LEFT JOIN msdb.dbo.backupset AS bs ON bs.database_name = d.name
    WHERE d.name <> N'tempdb'
    GROUP BY d.name, d.recovery_model_desc
)
SELECT name,
       recovery_model_desc,
       last_full,
       last_diff,
       last_log,
       CASE
           WHEN last_full IS NULL THEN 'NO FULL BACKUP'
           WHEN last_full < DATEADD(DAY, -7, GETDATE()) THEN 'FULL OLDER THAN 7 DAYS'
           WHEN recovery_model_desc <> N'SIMPLE' AND name <> N'model'
                AND (last_log IS NULL OR last_log < DATEADD(HOUR, -24, GETDATE())) THEN 'NO RECENT LOG BACKUP'
           ELSE ''
       END AS warning
FROM b
ORDER BY CASE WHEN last_full IS NULL THEN 0 ELSE 1 END, last_full;
