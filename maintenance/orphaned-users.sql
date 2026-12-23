/*
  Orphaned database users

  Shows:      Users whose server login no longer exists, common after restoring to another
              server.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance
  Permission: VIEW ANY DEFINITION, otherwise valid users can be reported as orphaned
  Notes:      Run in the restored database. Contained database users are excluded.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/how-to-fix-orphaned-users-in-sql-server.html

  Read-only. License: MIT.
*/
SELECT dp.name AS user_name,
       dp.type_desc,
       dp.authentication_type_desc
FROM sys.database_principals AS dp
LEFT JOIN sys.server_principals AS sp ON sp.sid = dp.sid
WHERE sp.sid IS NULL
  AND dp.type IN ('S', 'U', 'G')
  AND dp.authentication_type_desc IN (N'INSTANCE', N'WINDOWS')
  AND dp.principal_id > 4
ORDER BY dp.name;
