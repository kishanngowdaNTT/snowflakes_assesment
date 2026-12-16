USE DATABASE ONLINE_ANALYTICS_DB;
USE SCHEMA BRONZE;

--Create the Bronze Table
CREATE TABLE IF NOT EXISTS ONLINE_ANALYTICS_DB.BRONZE.ORDERS_RAW (
    ORDER_ID             VARCHAR,
    ORDER_DATE           DATE,
    ORDER_STATUS         VARCHAR,
    ORDER_UPDATED_AT     TIMESTAMP_NTZ,
    CUSTOMER_ID          VARCHAR,
    CUSTOMER_NAME        VARCHAR,
    CUSTOMER_CITY        VARCHAR,
    CUSTOMER_STATE       VARCHAR,
    CUSTOMER_DOB         DATE,
    PRODUCT_ID           VARCHAR,
    PRODUCT_NAME         VARCHAR,
    CATEGORY             VARCHAR,
    BRAND                VARCHAR,
    QUANTITY             NUMBER,
    UNIT_PRICE           NUMBER(10,2),
    DISCOUNT              NUMBER(10,2),
    PAYMENT_METHOD_ID    VARCHAR,
    PAYMENT_METHOD       VARCHAR,
    PAYMENT_PROVIDER     VARCHAR,
    BATCH_ID             VARCHAR,
    SOURCE_FILE          VARCHAR,
    INGESTION_TIMESTAMP  TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
ENABLE_SCHEMA_EVOLUTION = TRUE;

--Load Data
CREATE OR REPLACE PROCEDURE
    ONLINE_ANALYTICS_DB.BRONZE.LOAD_BRONZE_BATCH(
        P_BATCH_ID VARCHAR,
        P_FILE_NAME VARCHAR
    )
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
DECLARE
    V_COPY_SQL VARCHAR;

    E_INVALID_INPUT EXCEPTION
        (-20001, 'Invalid batch ID or file name');

BEGIN

    -- 1. Validate batch ID format
    IF (
        P_BATCH_ID IS NULL
        OR NOT REGEXP_LIKE(P_BATCH_ID, '^Batch_[0-9]+$')
    ) THEN
        RAISE E_INVALID_INPUT;
    END IF;

    -- 2. Validate that filename matches batch ID
    IF (
        P_FILE_NAME IS NULL
        OR P_FILE_NAME <> P_BATCH_ID || '_Online_Shopping.csv'
    ) THEN
        RAISE E_INVALID_INPUT;
    END IF;

    -- 3. Construct dynamic COPY statement
    V_COPY_SQL :=
        'COPY INTO ONLINE_ANALYTICS_DB.BRONZE.ORDERS_RAW
         FROM @ONLINE_ANALYTICS_DB.BRONZE.ONLINE_SHOPPING_STAGE
         FILES = (''' || P_FILE_NAME || ''')
         FILE_FORMAT = (
             FORMAT_NAME =
             ''ONLINE_ANALYTICS_DB.BRONZE.ONLINE_SHOPPING_CSV_FORMAT''
         )
         MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE
         INCLUDE_METADATA = (
             SOURCE_FILE = METADATA$FILENAME,
             INGESTION_TIMESTAMP = METADATA$START_SCAN_TIME
         )
         ON_ERROR = ''ABORT_STATEMENT''';

    -- 4. Execute COPY statement
    EXECUTE IMMEDIATE :V_COPY_SQL;

    -- 5. Assign batch ID to newly loaded records
    UPDATE ONLINE_ANALYTICS_DB.BRONZE.ORDERS_RAW
    SET BATCH_ID = :P_BATCH_ID
    WHERE SOURCE_FILE ILIKE '%' || :P_FILE_NAME
      AND BATCH_ID IS NULL;

    RETURN 'Bronze ingestion completed for '
           || P_BATCH_ID;

END;
$$;

--Bronze Injestin Task
CREATE OR REPLACE TASK
    ONLINE_ANALYTICS_DB.BRONZE.BRONZE_ROOT_TASK
    WAREHOUSE = ONLINE_ANALYTICS_WH
    SCHEDULE = 'USING CRON 0 0 * * * UTC'
AS
DECLARE
    V_BATCH_ID VARCHAR;
    V_FILE_NAME VARCHAR;
BEGIN
    -- Retrieve batch configuration
    V_BATCH_ID :=
        SYSTEM$GET_TASK_GRAPH_CONFIG('batch_id')::VARCHAR;
    V_FILE_NAME :=
        SYSTEM$GET_TASK_GRAPH_CONFIG('file_name')::VARCHAR;
    -- Execute Bronze stored procedure
    CALL ONLINE_ANALYTICS_DB.BRONZE.LOAD_BRONZE_BATCH(
        :V_BATCH_ID,
        :V_FILE_NAME
    );
END;

--Create The DBT object before creating the dbt TASK
CREATE DBT PROJECT
    ONLINE_ANALYTICS_DB.DBT_DEV.ONLINE_ANALYTICS_DBT
FROM 'snow://workspace/USER$.PUBLIC."snowflakes_assesment"/versions/live/online_analytics_dbt';

ALTER DBT PROJECT
    ONLINE_ANALYTICS_DB.DBT_DEV.ONLINE_ANALYTICS_DBT
DEPLOY FROM
    'snow://workspace/USER$.PUBLIC."snowflakes_assesment"/versions/live/online_analytics_dbt';

--DBT Task
CREATE OR REPLACE TASK
    ONLINE_ANALYTICS_DB.BRONZE.DBT_BUILD_TASK
    WAREHOUSE = ONLINE_ANALYTICS_WH
    AFTER ONLINE_ANALYTICS_DB.BRONZE.BRONZE_ROOT_TASK
AS
EXECUTE DBT PROJECT
    ONLINE_ANALYTICS_DB.DBT_DEV.ONLINE_ANALYTICS_DBT
    ARGS = 'build --target dev'
    ENV_VARS = (
        'DBT_BATCH_ID' =
        '{{ select SYSTEM$GET_TASK_GRAPH_CONFIG(\'batch_id\')::string }}'
    );

--Check the tasks we crated
SHOW TASKS LIKE 'BRONZE_ROOT_TASK'
IN SCHEMA ONLINE_ANALYTICS_DB.BRONZE;

--Resume the child Task because when the job is running it resuems only the root TASK
--and if the child task are suspended it will skip so we will resume the child task
ALTER TASK
    ONLINE_ANALYTICS_DB.BRONZE.DBT_BUILD_TASK
RESUME;
SHOW TASKS IN SCHEMA ONLINE_ANALYTICS_DB.BRONZE;

--JOB RUN COMMAND
EXECUTE TASK
    ONLINE_ANALYTICS_DB.BRONZE.BRONZE_ROOT_TASK
USING CONFIG = $${"batch_id":"Batch_02",
                  "file_name":"Batch_02_Online_Shopping.csv"}$$
AWAIT;