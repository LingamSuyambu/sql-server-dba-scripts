/*
  Live memory grants

  Shows:      Queries holding or waiting for a memory grant, and how much of it they use.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      A NULL grant_time means the query is still waiting (RESOURCE_SEMAPHORE).
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-memory-grants-and-tempdb.html

  Read-only. License: MIT.
*/
SELECT mg.session_id,
       mg.requested_memory_kb / 1024 AS requested_mb,
       mg.granted_memory_kb / 1024   AS granted_mb,
       mg.used_memory_kb / 1024      AS used_mb,
       mg.grant_time,
       mg.wait_time_ms,
       t.text                        AS query_text
FROM sys.dm_exec_query_memory_grants AS mg
CROSS APPLY sys.dm_exec_sql_text(mg.sql_handle) AS t
ORDER BY mg.requested_memory_kb DESC;
