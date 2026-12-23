/*
  Duplicate and overlapping indexes

  Shows:      Pairs where one index repeats another, or where its keys are the start of a wider
              one.
  Runs on:    SQL Server 2016+, Azure SQL Managed Instance, Azure SQL Database
  Permission: Metadata visibility on the tables
  Notes:      Compare INCLUDE columns, uniqueness and filters before dropping the narrower
              index. Each pair is listed once.
  Guide:      https://sqlcloudlab.blogspot.com/2026/11/how-to-find-unused-and-duplicate.html

  Read-only. License: MIT.
*/
WITH idx AS (
    SELECT i.object_id,
           i.index_id,
           i.name,
           i.is_unique,
           i.filter_definition,
           STUFF((
               SELECT N',' + QUOTENAME(c.name) + CASE WHEN ic.is_descending_key = 1 THEN N' DESC' ELSE N'' END
               FROM sys.index_columns AS ic
               JOIN sys.columns AS c
                 ON c.object_id = ic.object_id
                AND c.column_id = ic.column_id
               WHERE ic.object_id = i.object_id
                 AND ic.index_id = i.index_id
                 AND ic.key_ordinal > 0
               ORDER BY ic.key_ordinal
               FOR XML PATH(''), TYPE).value('.', 'nvarchar(max)'), 1, 1, N'') AS key_cols
    FROM sys.indexes AS i
    WHERE i.type IN (1, 2)
      AND OBJECTPROPERTY(i.object_id, 'IsUserTable') = 1
)
SELECT OBJECT_SCHEMA_NAME(a.object_id) + N'.' + OBJECT_NAME(a.object_id) AS table_name,
       CASE WHEN a.key_cols = b.key_cols THEN 'duplicate' ELSE 'overlap' END AS finding,
       a.name              AS narrower_index,
       a.key_cols          AS narrower_keys,
       a.is_unique         AS narrower_is_unique,
       a.filter_definition AS narrower_filter,
       b.name              AS wider_index,
       b.key_cols          AS wider_keys,
       b.filter_definition AS wider_filter
FROM idx AS a
JOIN idx AS b
  ON b.object_id = a.object_id
 AND ((b.key_cols = a.key_cols AND b.index_id < a.index_id)
      OR LEFT(b.key_cols, LEN(a.key_cols) + 1) = a.key_cols + N',')
ORDER BY table_name, narrower_index;
