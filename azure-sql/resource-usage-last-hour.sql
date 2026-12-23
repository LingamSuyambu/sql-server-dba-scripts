/*
  Azure SQL Database: last hour of resource use

  Shows:      CPU, data IO, log and memory as a percentage of the service tier limit.
  Runs on:    Azure SQL Database
  Permission: VIEW DATABASE STATE
  Notes:      One row every 15 seconds for about an hour. Values near 100 show which limit you
              are hitting.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/how-to-monitor-azure-sql-database.html

  Read-only. License: MIT.
*/
SELECT end_time,
       avg_cpu_percent,
       avg_data_io_percent,
       avg_log_write_percent,
       avg_memory_usage_percent,
       max_worker_percent,
       max_session_percent
FROM sys.dm_db_resource_stats
ORDER BY end_time DESC;
