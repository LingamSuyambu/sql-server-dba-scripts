/*
  Cached plans with implicit conversions

  Shows:      Finds plans containing CONVERT_IMPLICIT, sorted by reads.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      Reads plan XML for the whole cache, so run it at a quiet time. Not every hit is
              harmful: look for the conversion on the column side of a filter or join.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/implicit-conversions-in-sql-server.html

  Read-only. License: MIT.
*/
SELECT TOP (50)
       qs.total_logical_reads,
       qs.execution_count,
       st.text       AS query_text,
       qp.query_plan
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
CROSS APPLY sys.dm_exec_query_plan(qs.plan_handle) AS qp
WHERE CAST(qp.query_plan AS nvarchar(max)) LIKE N'%CONVERT_IMPLICIT%'
ORDER BY qs.total_logical_reads DESC;
