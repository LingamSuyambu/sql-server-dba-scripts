/*
  What is running right now

  Shows:      Active user requests with wait, blocker, CPU and reads. Start here when users say
              "it is slow".
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      On Azure SQL Database you see only the current database unless you have extra
              rights.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/how-to-find-slow-queries-in-sql-server.html

  Read-only. License: MIT.
*/
SELECT r.session_id,
       r.status,
       r.start_time,
       DATEDIFF(SECOND, r.start_time, GETDATE()) AS running_seconds,
       r.wait_type,
       r.wait_time                               AS wait_ms,
       r.blocking_session_id,
       r.cpu_time                                AS cpu_ms,
       r.logical_reads,
       DB_NAME(r.database_id)                    AS database_name,
       s.program_name,
       t.text                                    AS query_text
FROM sys.dm_exec_requests AS r
JOIN sys.dm_exec_sessions AS s ON s.session_id = r.session_id
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) AS t
WHERE s.is_user_process = 1
  AND r.session_id <> @@SPID
ORDER BY r.start_time;
