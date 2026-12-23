/*
  Queries that switch between plans

  Shows:      Queries with more than one plan, with the best and worst average duration. Typical
              candidates for parameter sniffing.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW DATABASE STATE
  Notes:      Run in the user database. A big gap between best and worst is a prompt to compare
              the plans, not proof of a problem.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/sql-server-query-store-practical.html

  Read-only. License: MIT.
*/
WITH per_plan AS (
    SELECT p.query_id,
           p.plan_id,
           SUM(rs.avg_duration * rs.count_executions)
             / NULLIF(SUM(rs.count_executions), 0) / 1000.0 AS avg_ms
    FROM sys.query_store_plan AS p
    JOIN sys.query_store_runtime_stats AS rs ON rs.plan_id = p.plan_id
    GROUP BY p.query_id, p.plan_id
)
SELECT TOP (25)
       pp.query_id,
       COUNT(*)               AS plan_count,
       MIN(pp.avg_ms)         AS best_avg_ms,
       MAX(pp.avg_ms)         AS worst_avg_ms,
       MAX(qt.query_sql_text) AS query_text
FROM per_plan AS pp
JOIN sys.query_store_query AS q ON q.query_id = pp.query_id
JOIN sys.query_store_query_text AS qt ON qt.query_text_id = q.query_text_id
GROUP BY pp.query_id
HAVING COUNT(*) > 1
ORDER BY MAX(pp.avg_ms) / NULLIF(MIN(pp.avg_ms), 0) DESC;
