/*
  Foreign keys without a supporting index

  Shows:      Foreign keys where no index has all key columns as its leading columns, in the
              same order.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: Metadata visibility on the tables
  Notes:      Strict on purpose: an index with the same columns in another order can still help.
  Guide:      https://sqlcloudlab.blogspot.com/2026/10/why-foreign-key-columns-need-indexes-in.html

  Read-only. License: MIT.
*/
SELECT OBJECT_SCHEMA_NAME(fk.parent_object_id) + N'.' + OBJECT_NAME(fk.parent_object_id) AS child_table,
       fk.name AS foreign_key,
       OBJECT_NAME(fk.referenced_object_id) AS parent_table
FROM sys.foreign_keys AS fk
WHERE NOT EXISTS (
    SELECT 1
    FROM sys.indexes AS i
    WHERE i.object_id = fk.parent_object_id
      AND i.type IN (1, 2)
      AND i.has_filter = 0
      AND NOT EXISTS (
          SELECT 1
          FROM sys.foreign_key_columns AS fkc
          WHERE fkc.constraint_object_id = fk.object_id
            AND NOT EXISTS (
                SELECT 1
                FROM sys.index_columns AS ic
                WHERE ic.object_id = i.object_id
                  AND ic.index_id = i.index_id
                  AND ic.column_id = fkc.parent_column_id
                  AND ic.key_ordinal = fkc.constraint_column_id)))
ORDER BY child_table, foreign_key;
