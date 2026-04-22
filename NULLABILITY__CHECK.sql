CREATE OR REPLACE PROCEDURE PROD_RAW_DB.PUBLIC.NULLABILITY_CHECK("SCH_NAME" VARCHAR(16777216), "TAB_NAME" VARCHAR(16777216))
RETURNS TABLE ()
LANGUAGE SQL
EXECUTE AS OWNER
AS '
DECLARE
    QUERY STRING;
    res resultset;
    

begin 


create or replace temp table temp_nullabilty_check_table as 

SELECT  LISTAGG(c.COLUMN_NAME, '', '') WITHIN GROUP(ORDER BY c.COLUMN_NAME) AS column_list
    ,ANY_VALUE(c.TABLE_SCHEMA || ''.'' || c.TABLE_NAME) AS full_table_name
    ,LISTAGG(REPLACE(SPACE(6) || '',total_rows - COUNT(<col_name>) AS <col_name>''
                              || CHAR(13)
             , ''<col_name>'', c.COLUMN_NAME), '''')
     WITHIN GROUP(ORDER BY COLUMN_NAME) AS column_count_list
    ,REPLACE(REPLACE(REPLACE(
''WITH cte AS (
  SELECT
      COUNT(*) AS total_rows
<column_count_list>
  FROM <table_name>
)
SELECT COLUMN_NAME, total_rows,NULLS_COLUMN_COUNT, ((NULLS_COLUMN_COUNT/total_rows)*100) as PERCENTAGE_OF_NULL_VALUES,
CASE
    WHEN PERCENTAGE_OF_NULL_VALUES=0 THEN \\''ZERO NULL VALUES\\''
    WHEN PERCENTAGE_OF_NULL_VALUES=100 THEN \\''ALL ARE NULL VALUES\\''
    ELSE \\''CONTAINS PARTIAL NULL VALUES\\''
END as NULLABILITY_RESULT, SUM(NULLS_COLUMN_COUNT) OVER() AS NULLS_TOTAL_COUNT
FROM cte
UNPIVOT (NULLS_COLUMN_COUNT FOR COLUMN_NAME IN (<column_list>))
ORDER BY COLUMN_NAME;''
    ,''<column_count_list>'',     column_count_list)
    ,''<table_name>'',            full_table_name)
    ,''<column_list>'',           column_list) AS query_to_run
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE TABLE_SCHEMA = UPPER(:sch_name)
  AND TABLE_NAME = UPPER(:tab_name);

   QUERY := ''SELECT QUERY_TO_RUN from temp_nullabilty_check_table'';
    res := (EXECUTE IMMEDIATE :QUERY);

return table(res);

    end;
';
