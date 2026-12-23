/*
  Slowest queries in the last 24 hours

  Shows:      Total and average duration per query from Query Store.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW DATABASE STATE
  Notes:      Run in the user database. Query Store must be on.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/how-to-find-slow-queries-in-sql-server.html

  Read-only. License: MIT.
*/
SELECT TOP (25)
       q.query_id,
       SUM(rs.count_executions)                            AS executions,
       SUM(rs.avg_duration * rs.count_executions) / 1000.0 AS total_duration_ms,
       SUM(rs.avg_duration * rs.count_executions)
         / NULLIF(SUM(rs.count_executions), 0) / 1000.0    AS avg_duration_ms,
       MAX(qt.query_sql_text)                              AS query_text
FROM sys.query_store_runtime_stats AS rs
JOIN sys.query_store_runtime_stats_interval AS i
  ON i.runtime_stats_interval_id = rs.runtime_stats_interval_id
JOIN sys.query_store_plan AS p ON p.plan_id = rs.plan_id
JOIN sys.query_store_query AS q ON q.query_id = p.query_id
JOIN sys.query_store_query_text AS qt ON qt.query_text_id = q.query_text_id
WHERE i.start_time > DATEADD(HOUR, -24, SYSUTCDATETIME())
GROUP BY q.query_id
ORDER BY total_duration_ms DESC;
