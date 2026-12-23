/*
  Oldest open transactions

  Shows:      Sessions with an open transaction, oldest first. Useful for blocking and for a log
              that will not truncate.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      A sleeping session with an old transaction is usually an application that never
              committed.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-transaction-log-full-causes.html

  Read-only. License: MIT.
*/
SELECT s.session_id,
       s.status,
       s.login_name,
       s.host_name,
       s.program_name,
       t.transaction_begin_time,
       DATEDIFF(SECOND, t.transaction_begin_time, GETDATE()) AS open_seconds
FROM sys.dm_tran_active_transactions AS t
JOIN sys.dm_tran_session_transactions AS st ON st.transaction_id = t.transaction_id
JOIN sys.dm_exec_sessions AS s ON s.session_id = st.session_id
WHERE s.is_user_process = 1
ORDER BY t.transaction_begin_time;
