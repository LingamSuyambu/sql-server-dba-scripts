/*
  Indexes nobody reads

  Shows:      Nonclustered indexes with no seeks, scans or lookups, but with write cost.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW DATABASE STATE (SQL Server: VIEW SERVER STATE (SQL Server 2022 and later:
              VIEW SERVER PERFORMANCE STATE))
  Notes:      Counters reset on restart. Check uptime, month-end jobs and readable secondaries
              before dropping anything.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/how-to-find-unused-and-duplicate.html

  Read-only. License: MIT.
*/
SELECT OBJECT_SCHEMA_NAME(i.object_id) + N'.' + OBJECT_NAME(i.object_id) AS table_name,
       i.name                       AS index_name,
       i.is_unique,
       ISNULL(us.user_updates, 0)   AS updates,
       ps.size_mb
FROM sys.indexes AS i
LEFT JOIN sys.dm_db_index_usage_stats AS us
  ON us.object_id = i.object_id
 AND us.index_id = i.index_id
 AND us.database_id = DB_ID()
CROSS APPLY (
    SELECT SUM(p.used_page_count) * 8 / 1024 AS size_mb
    FROM sys.dm_db_partition_stats AS p
    WHERE p.object_id = i.object_id
      AND p.index_id = i.index_id
) AS ps
WHERE OBJECTPROPERTY(i.object_id, 'IsUserTable') = 1
  AND i.type_desc = N'NONCLUSTERED'
  AND i.is_primary_key = 0
  AND i.is_unique_constraint = 0
  AND ISNULL(us.user_seeks, 0) + ISNULL(us.user_scans, 0) + ISNULL(us.user_lookups, 0) = 0
ORDER BY updates DESC, ps.size_mb DESC;
