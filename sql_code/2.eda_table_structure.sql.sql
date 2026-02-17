-- DATABASE SCHEMA EXPLORATION --
SELECT
    table_name,
    table_type,
    engine,
    table_rows,
    create_time
FROM INFORMATION_SCHEMA.TABLES
WHERE table_schema = DATABASE()
ORDER BY table_type, table_name;


-- COLUMN-LEVEL STRUCTURE OVERVIEW --
SELECT
    table_name,
    column_name,
    data_type,
    is_nullable
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_schema = DATABASE()
ORDER BY table_name, ordinal_position;


-- TABLE KEYS AND RELATIONSHIPS --
SELECT
    c.table_name,
    c.column_name,
    c.data_type,
    c.is_nullable,
    CASE
        WHEN k.constraint_name = 'PRIMARY' THEN 'PRIMARY KEY'
        WHEN k.referenced_table_name IS NOT NULL THEN 'FOREIGN KEY'
        ELSE NULL
    END AS key_type,
    k.referenced_table_name,
    k.referenced_column_name
FROM information_schema.columns c
LEFT JOIN information_schema.key_column_usage k
    ON c.table_schema = k.table_schema
    AND c.table_name = k.table_name
    AND c.column_name = k.column_name
WHERE c.table_schema = DATABASE()
ORDER BY c.table_name, c.ordinal_position;
