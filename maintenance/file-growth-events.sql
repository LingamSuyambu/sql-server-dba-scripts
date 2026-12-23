/*
  Recent file growth events

  Shows:      Data and log file autogrowth from the default trace, with duration.
  Runs on:    SQL Server 2016+
  Permission: ALTER TRACE
  Notes:      Works only while the default trace is enabled, which is the default setting. Long
              log growths stall writes.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-autogrowth-instant-file.html

  Read-only. License: MIT.
*/
DECLARE @path nvarchar(260) =
    (SELECT REVERSE(SUBSTRING(REVERSE(path), CHARINDEX(N'\', REVERSE(path)), 260)) + N'log.trc'
     FROM sys.traces
     WHERE is_default = 1);

SELECT DatabaseName,
       FileName,
       CASE EventClass WHEN 92 THEN 'data' ELSE 'log' END AS file_type,
       StartTime,
       Duration / 1000        AS duration_ms,
       IntegerData * 8 / 1024 AS growth_mb
FROM sys.fn_trace_gettable(@path, DEFAULT)
WHERE EventClass IN (92, 93)
ORDER BY StartTime DESC;
