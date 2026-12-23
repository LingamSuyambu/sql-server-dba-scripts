/*
  Untrusted foreign keys and the statement to fix them

  Shows:      Lists foreign keys the optimizer cannot rely on and generates the re-check
              statement.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: Metadata visibility on the tables
  Notes:      Only prints the ALTER statements. Running them scans the child table, so choose a
              quiet period. Keys disabled on purpose are listed too: check is_disabled.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/why-foreign-key-columns-need-indexes-in.html

  Read-only. License: MIT.
*/
SELECT N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id)) + N'.'
       + QUOTENAME(OBJECT_NAME(fk.parent_object_id))
       + N' WITH CHECK CHECK CONSTRAINT ' + QUOTENAME(fk.name) + N';' AS fix_statement,
       fk.is_disabled
FROM sys.foreign_keys AS fk
WHERE fk.is_not_trusted = 1
  AND fk.is_not_for_replication = 0
ORDER BY fix_statement;
