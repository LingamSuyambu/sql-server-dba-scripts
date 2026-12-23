/*
  Azure SQL: databases that are nearly idle

  Shows:      Databases whose CPU stayed under 5% for 14 days. Candidates for serverless, a pool
              or a smaller size.
  Runs on:    Azure SQL Database (run in master)
  Permission: VIEW DATABASE STATE in master, or the server admin login
  Notes:      Low CPU alone is not enough. Check IO, storage and who owns the database before
              changing it.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/how-to-reduce-azure-sql-costs-practical.html

  Read-only. License: MIT.
*/
SELECT database_name,
       MAX(sku)                  AS sku,
       AVG(avg_cpu_percent)      AS avg_cpu,
       MAX(avg_cpu_percent)      AS peak_cpu,
       MAX(avg_data_io_percent)  AS peak_data_io,
       MAX(storage_in_megabytes) AS storage_mb
FROM sys.resource_stats
WHERE start_time > DATEADD(DAY, -14, GETUTCDATE())
GROUP BY database_name
HAVING MAX(avg_cpu_percent) < 5
ORDER BY storage_mb DESC;
