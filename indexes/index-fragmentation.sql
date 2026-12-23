/*
  Fragmentation and page density

  Shows:      Indexes of 1,000 pages or more, with fragmentation and how full the pages are.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW DATABASE STATE
  Notes:      SAMPLED mode reads part of every index and causes real I/O on a large database.
              Run it off-peak.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-index-fragmentation-rebuild.html

  Read-only. License: MIT.
*/
SELECT OBJECT_SCHEMA_NAME(ips.object_id) + N'.' + OBJECT_NAME(ips.object_id) AS table_name,
       i.name AS index_name,
       ips.index_type_desc,
       ips.partition_number,
       ips.page_count,
       ips.avg_fragmentation_in_percent,
       ips.avg_page_space_used_in_percent
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'SAMPLED') AS ips
JOIN sys.indexes AS i
  ON i.object_id = ips.object_id
 AND i.index_id = ips.index_id
WHERE ips.page_count >= 1000
ORDER BY ips.page_count DESC;
