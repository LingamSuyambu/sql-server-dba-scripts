/*
  Agent jobs running longer than usual

  Shows:      Jobs that have run for more than 10 minutes and over 3 times their own average.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: Read access to msdb (db_datareader in msdb is enough)
  Notes:      A job that hangs never fails, so it never sends a failure email.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/how-to-monitor-sql-server-agent-job.html

  Read-only. License: MIT.
*/
WITH hist AS (
    SELECT job_id,
           AVG((run_duration / 10000) * 3600
               + (run_duration / 100 % 100) * 60
               + run_duration % 100 * 1.0) AS avg_sec
    FROM msdb.dbo.sysjobhistory
    WHERE step_id = 0
      AND run_status = 1
    GROUP BY job_id
)
SELECT j.name,
       ja.start_execution_date,
       DATEDIFF(SECOND, ja.start_execution_date, GETDATE()) AS running_sec,
       CAST(h.avg_sec AS int) AS avg_sec
FROM msdb.dbo.sysjobactivity AS ja
JOIN msdb.dbo.sysjobs AS j ON j.job_id = ja.job_id
JOIN hist AS h ON h.job_id = ja.job_id
WHERE ja.session_id = (SELECT MAX(session_id) FROM msdb.dbo.syssessions)
  AND ja.start_execution_date IS NOT NULL
  AND ja.stop_execution_date IS NULL
  AND DATEDIFF(SECOND, ja.start_execution_date, GETDATE()) > 3 * h.avg_sec
  AND DATEDIFF(SECOND, ja.start_execution_date, GETDATE()) > 600;
