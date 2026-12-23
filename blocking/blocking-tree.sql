/*
  Blocking chains as a tree

  Shows:      Every blocked session under its head blocker, including idle sessions with an open
              transaction.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      An empty result means nobody is blocked right now.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/sql-server-blocking-how-to-find-head.html

  Read-only. License: MIT.
*/
WITH s AS (
    SELECT s.session_id,
           ISNULL(r.blocking_session_id, 0) AS blocking_session_id,
           r.wait_type,
           r.wait_time,
           s.status,
           s.open_transaction_count
    FROM sys.dm_exec_sessions AS s
    LEFT JOIN sys.dm_exec_requests AS r ON r.session_id = s.session_id
    WHERE s.is_user_process = 1
      AND ISNULL(r.blocking_session_id, 0) <> s.session_id
),
chain AS (
    SELECT session_id, blocking_session_id, wait_type, wait_time,
           status, open_transaction_count,
           0 AS lvl,
           CAST(session_id AS varchar(400)) AS path
    FROM s
    WHERE blocking_session_id = 0
      AND session_id IN (SELECT blocking_session_id FROM s)
    UNION ALL
    SELECT s.session_id, s.blocking_session_id, s.wait_type, s.wait_time,
           s.status, s.open_transaction_count,
           c.lvl + 1,
           CAST(c.path + ' > ' + CAST(s.session_id AS varchar(10)) AS varchar(400))
    FROM s
    JOIN chain AS c ON s.blocking_session_id = c.session_id
)
SELECT REPLICATE('    ', lvl) + CAST(session_id AS varchar(10)) AS tree,
       status,
       open_transaction_count,
       wait_type,
       wait_time / 1000 AS wait_seconds,
       path
FROM chain
ORDER BY path;
