/*
  Top waits since startup

  Shows:      What the server has been waiting on, with harmless background waits removed.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      Totals are cumulative since the last restart. For a live problem, run it twice a
              few minutes apart and compare. On Azure SQL Database use sys.dm_db_wait_stats.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-wait-statistics-explained.html

  Read-only. License: MIT.
*/
SELECT TOP (15)
       wait_type,
       wait_time_ms / 1000.0                         AS wait_s,
       (wait_time_ms - signal_wait_time_ms) / 1000.0 AS resource_s,
       signal_wait_time_ms / 1000.0                  AS signal_s,
       waiting_tasks_count,
       CAST(100.0 * wait_time_ms / SUM(wait_time_ms) OVER () AS decimal(5, 2)) AS pct
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN (
        N'BROKER_TASK_STOP', N'BROKER_TO_FLUSH', N'SQLTRACE_BUFFER_FLUSH',
        N'CLR_AUTO_EVENT', N'CLR_MANUAL_EVENT', N'LAZYWRITER_SLEEP', N'CHECKPOINT_QUEUE',
        N'WAITFOR', N'XE_TIMER_EVENT', N'XE_DISPATCHER_WAIT', N'FT_IFTS_SCHEDULER_IDLE_WAIT',
        N'LOGMGR_QUEUE', N'REQUEST_FOR_DEADLOCK_SEARCH', N'DIRTY_PAGE_POLL',
        N'HADR_FILESTREAM_IOMGR_IOCOMPLETION', N'SP_SERVER_DIAGNOSTICS_SLEEP',
        N'QDS_PERSIST_TASK_MAIN_LOOP_SLEEP', N'QDS_ASYNC_QUEUE',
        N'QDS_CLEANUP_STALE_QUERIES_TASK_MAIN_LOOP_SLEEP', N'SOS_WORK_DISPATCHER',
        N'BROKER_EVENTHANDLER', N'BROKER_RECEIVE_WAITFOR', N'ONDEMAND_TASK_QUEUE')
  AND wait_type NOT LIKE N'SLEEP%'
  AND wait_time_ms > 0
ORDER BY wait_time_ms DESC;
