/*
  Agent steps that failed inside a job

  Shows:      Every failed job step in the last 7 days, including jobs that still ended as
              succeeded.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: Read access to msdb (db_datareader in msdb is enough)
  Notes:      Job history is trimmed by default, so raise the limits if a busy server shows too
              little.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/how-to-monitor-sql-server-agent-job.html

  Read-only. License: MIT.
*/
SELECT j.name AS job_name,
       h.step_id,
       h.step_name,
       msdb.dbo.agent_datetime(h.run_date, h.run_time) AS run_at,
       LEFT(h.message, 300) AS message
FROM msdb.dbo.sysjobhistory AS h
JOIN msdb.dbo.sysjobs AS j ON j.job_id = h.job_id
WHERE h.step_id > 0
  AND h.run_status = 0
  AND msdb.dbo.agent_datetime(h.run_date, h.run_time) >= DATEADD(DAY, -7, GETDATE())
ORDER BY run_at DESC;
