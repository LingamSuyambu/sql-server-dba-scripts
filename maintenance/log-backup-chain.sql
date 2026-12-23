/*
  Gaps in the log backup chain

  Shows:      Checks that each log backup starts where the previous one ended.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: Read access to msdb (db_datareader in msdb is enough)
  Notes:      Set the database name in the first line. A gap means you cannot restore past that
              point from these backups alone.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/how-to-do-point-in-time-restore-in-sql.html

  Read-only. License: MIT.
*/
DECLARE @database_name sysname = N'SalesDb';
DECLARE @days int = 14;

WITH logs AS (
    SELECT bs.backup_finish_date,
           bs.first_lsn,
           bs.last_lsn,
           LAG(bs.last_lsn) OVER (ORDER BY bs.first_lsn, bs.last_lsn) AS prev_last_lsn
    FROM msdb.dbo.backupset AS bs
    WHERE bs.database_name = @database_name
      AND bs.type = 'L'
      AND bs.is_copy_only = 0
      AND bs.backup_finish_date >= DATEADD(DAY, -@days, GETDATE())
)
SELECT backup_finish_date,
       first_lsn,
       last_lsn,
       CASE WHEN prev_last_lsn IS NOT NULL AND first_lsn <> prev_last_lsn
            THEN 'GAP' ELSE '' END AS chain_check
FROM logs
ORDER BY first_lsn, last_lsn;
