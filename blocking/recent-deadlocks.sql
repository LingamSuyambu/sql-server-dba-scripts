/*
  Recent deadlocks from system_health

  Shows:      Deadlock graphs already captured by the built-in system_health session. No setup
              needed.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      Reads the event files instead of the ring buffer, which can drop large events.
              Save deadlock_graph as an .xdl file to see the picture in SSMS.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/how-to-fix-sql-server-deadlocks-causes.html

  Read-only. License: MIT.
*/
SELECT e.event_xml.value('(event/@timestamp)[1]', 'datetime2(3)')             AS deadlock_time_utc,
       e.event_xml.query('(event/data[@name="xml_report"]/value/deadlock)[1]') AS deadlock_graph
FROM (
    SELECT CAST(event_data AS xml) AS event_xml
    FROM sys.fn_xe_file_target_read_file(N'system_health*.xel', NULL, NULL, NULL)
    WHERE object_name = N'xml_deadlock_report'
) AS e
ORDER BY deadlock_time_utc DESC;
