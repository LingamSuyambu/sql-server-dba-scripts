/*
  Temporal tables: history size and retention

  Shows:      Checks that history cleanup is configured and switched on.
  Runs on:    SQL Server 2017+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW DATABASE STATE
  Notes:      is_temporal_history_retention_enabled is turned off after a point-in-time restore.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-temporal-tables-built-in.html

  Read-only. License: MIT.
*/
SELECT s.name + N'.' + t.name AS table_name,
       h.name                AS history_table,
       t.history_retention_period,
       t.history_retention_period_unit_desc,
       d.is_temporal_history_retention_enabled,
       SUM(ps.reserved_page_count) * 8 / 1024 AS history_mb
FROM sys.tables AS t
JOIN sys.schemas AS s ON s.schema_id = t.schema_id
JOIN sys.tables AS h ON h.object_id = t.history_table_id
JOIN sys.dm_db_partition_stats AS ps ON ps.object_id = h.object_id
JOIN sys.databases AS d ON d.database_id = DB_ID()
WHERE t.temporal_type = 2
GROUP BY s.name, t.name, h.name, t.history_retention_period,
         t.history_retention_period_unit_desc,
         d.is_temporal_history_retention_enabled
ORDER BY history_mb DESC;
