/*
  Queries with functions in the WHERE clause

  Shows:      Text search of Query Store for patterns that often block an index seek, sorted by
              reads.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW DATABASE STATE
  Notes:      Expect false positives: a function applied to a variable is harmless. Slow on a
              very large Query Store.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/sargable-queries-in-sql-server-why.html

  Read-only. License: MIT.
*/
SELECT TOP (25)
       q.query_id,
       SUM(rs.count_executions)                           AS executions,
       SUM(rs.avg_logical_io_reads * rs.count_executions) AS total_reads,
       MAX(qt.query_sql_text)                             AS query_text
FROM sys.query_store_query_text AS qt
JOIN sys.query_store_query AS q ON q.query_text_id = qt.query_text_id
JOIN sys.query_store_plan AS p ON p.query_id = q.query_id
JOIN sys.query_store_runtime_stats AS rs ON rs.plan_id = p.plan_id
WHERE qt.query_sql_text LIKE N'%WHERE%YEAR(%'
   OR qt.query_sql_text LIKE N'%WHERE%DATEDIFF(%'
   OR qt.query_sql_text LIKE N'%WHERE%CONVERT(%'
   OR qt.query_sql_text LIKE N'%WHERE%ISNULL(%'
   OR qt.query_sql_text LIKE N'%WHERE%LEFT(%'
GROUP BY q.query_id
ORDER BY total_reads DESC;
