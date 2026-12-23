/*
  Identity columns close to their limit

  Shows:      How much of the positive range each identity column has used.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: Metadata visibility on the tables
  Notes:      Covers tinyint, smallint, int and bigint. Columns seeded with a negative value
              show a negative percentage.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/identity-vs-sequence-in-sql-server.html

  Read-only. License: MIT.
*/
SELECT OBJECT_SCHEMA_NAME(ic.object_id) + N'.' + OBJECT_NAME(ic.object_id) AS table_name,
       ic.name AS column_name,
       TYPE_NAME(ic.system_type_id) AS data_type,
       CAST(ic.last_value AS bigint) AS last_value,
       CAST(CAST(ic.last_value AS bigint) * 100.0 /
            CASE TYPE_NAME(ic.system_type_id)
                 WHEN 'tinyint' THEN 255
                 WHEN 'smallint' THEN 32767
                 WHEN 'int' THEN 2147483647
                 WHEN 'bigint' THEN 9223372036854775807
            END AS decimal(6, 2)) AS pct_used
FROM sys.identity_columns AS ic
WHERE ic.last_value IS NOT NULL
  AND TYPE_NAME(ic.system_type_id) IN ('tinyint', 'smallint', 'int', 'bigint')
  AND OBJECTPROPERTY(ic.object_id, 'IsUserTable') = 1
ORDER BY pct_used DESC;
