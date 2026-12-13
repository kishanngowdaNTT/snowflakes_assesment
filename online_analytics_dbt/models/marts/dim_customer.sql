
{{ config(materialized='table') }}

WITH current_customers AS (

    SELECT
        CUSTOMER_ID,
        CUSTOMER_NAME,
        CUSTOMER_CITY,
        CUSTOMER_STATE,
        CUSTOMER_DOB,
        DBT_VALID_FROM,
        DBT_VALID_TO,
        DBT_SCD_ID

    FROM {{ ref('snap_customers') }}

    WHERE DBT_VALID_TO IS NULL

)

SELECT
    ROW_NUMBER() OVER (
        ORDER BY CUSTOMER_ID
    ) AS CUSTOMER_KEY,

    CUSTOMER_ID,
    CUSTOMER_NAME,
    CUSTOMER_CITY,
    CUSTOMER_STATE,
    CUSTOMER_DOB,

    DBT_VALID_FROM AS EFFECTIVE_FROM,
    DBT_VALID_TO AS EFFECTIVE_TO,

    TRUE AS IS_CURRENT,

    DBT_SCD_ID AS CUSTOMER_VERSION_ID

FROM current_customers
