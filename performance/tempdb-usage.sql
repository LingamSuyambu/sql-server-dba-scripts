/*
  Who is using tempdb

  Shows:      Overall tempdb breakdown, then the sessions that have the most space allocated.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      Session figures are updated when a request finishes, so a query still running may
              show less than it uses.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/sql-server-tempdb-best-practices.html

  Read-only. License: MIT.
*/
SELECT SUM(user_object_reserved_page_count) * 8 / 1024     AS user_objects_mb,
       SUM(internal_object_reserved_page_count) * 8 / 1024 AS internal_objects_mb,
       SUM(version_store_reserved_page_count) * 8 / 1024   AS version_store_mb,
       SUM(unallocated_extent_page_count) * 8 / 1024       AS free_mb
FROM tempdb.sys.dm_db_file_space_usage;

SELECT TOP (10)
       session_id,
       (user_objects_alloc_page_count - user_objects_dealloc_page_count
        + internal_objects_alloc_page_count - internal_objects_dealloc_page_count) * 8 / 1024 AS net_allocated_mb
FROM sys.dm_db_session_space_usage
ORDER BY net_allocated_mb DESC;
