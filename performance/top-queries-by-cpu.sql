/*
  Top queries by CPU from the plan cache

  Shows:      Most expensive statements by total CPU since they were cached.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      The plan cache is lost on restart and under memory pressure. For history, use the
              Query Store scripts.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/how-to-find-slow-queries-in-sql-server.html

  Read-only. License: MIT.
*/
SELECT TOP (25)
       qs.execution_count,
       qs.total_worker_time / 1000                       AS total_cpu_ms,
       qs.total_worker_time / qs.execution_count / 1000  AS avg_cpu_ms,
       qs.total_logical_reads / qs.execution_count       AS avg_reads,
       qs.total_elapsed_time / qs.execution_count / 1000 AS avg_duration_ms,
       qs.last_execution_time,
       SUBSTRING(t.text, (qs.statement_start_offset / 2) + 1,
           ((CASE qs.statement_end_offset WHEN -1 THEN DATALENGTH(t.text)
             ELSE qs.statement_end_offset END - qs.statement_start_offset) / 2) + 1) AS statement_text
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS t
ORDER BY qs.total_worker_time DESC;
