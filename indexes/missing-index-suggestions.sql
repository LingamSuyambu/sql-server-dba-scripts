/*
  Missing index suggestions, ranked

  Shows:      Optimizer suggestions for the current database with a rough impact score.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: VIEW SERVER STATE (SQL Server 2022 and later: VIEW SERVER PERFORMANCE STATE)
  Notes:      These are hints. They overlap, ignore existing indexes and never consider write
              cost. Do not create them all.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/missing-index-dmvs-in-sql-server-use.html

  Read-only. License: MIT.
*/
SELECT TOP (25)
       d.statement                                AS table_name,
       d.equality_columns,
       d.inequality_columns,
       d.included_columns,
       s.user_seeks + s.user_scans                AS times_wanted,
       s.avg_user_impact                          AS avg_pct_improvement,
       CAST(s.avg_total_user_cost * s.avg_user_impact / 100.0
            * (s.user_seeks + s.user_scans) AS decimal(18, 0)) AS impact_score,
       s.last_user_seek
FROM sys.dm_db_missing_index_details AS d
JOIN sys.dm_db_missing_index_groups AS g ON g.index_handle = d.index_handle
JOIN sys.dm_db_missing_index_group_stats AS s ON s.group_handle = g.index_group_handle
WHERE d.database_id = DB_ID()
ORDER BY impact_score DESC;
