/*
  Statistics with the most changes

  Shows:      How many rows changed since each statistic was last updated.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: SELECT on the statistics columns, or table ownership
  Notes:      A high counter on a small table hardly matters. Read modified_pct together with
              the row count.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/sql-server-statistics-explained-why.html

  Read-only. License: MIT.
*/
SELECT OBJECT_SCHEMA_NAME(s.object_id) + N'.' + OBJECT_NAME(s.object_id) AS table_name,
       s.name AS stats_name,
       sp.last_updated,
       sp.rows,
       sp.rows_sampled,
       sp.modification_counter,
       CAST(100.0 * sp.modification_counter / NULLIF(sp.rows, 0) AS decimal(18, 2)) AS modified_pct
FROM sys.stats AS s
CROSS APPLY sys.dm_db_stats_properties(s.object_id, s.stats_id) AS sp
WHERE OBJECTPROPERTY(s.object_id, 'IsUserTable') = 1
ORDER BY sp.modification_counter DESC;
