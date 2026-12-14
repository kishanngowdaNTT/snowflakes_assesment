
{{ config(materialized='table') }}

WITH customer_history AS (

    SELECT
        CUSTOMER_ID,
        CUSTOMER_CITY,
        CUSTOMER_STATE,
        DBT_VALID_FROM,
        DBT_VALID_TO,
        DBT_SCD_ID

    FROM {{ ref('snap_customers') }}

),

latest_customer_attributes AS (

    SELECT
        CUSTOMER_ID,
        CUSTOMER_NAME,
        CUSTOMER_DOB

    FROM {{ ref('int_customers') }}

)

SELECT

    ROW_NUMBER() OVER (
        ORDER BY
            h.CUSTOMER_ID,
            h.DBT_VALID_FROM,
            h.DBT_SCD_ID
    ) AS CUSTOMER_KEY,

    h.CUSTOMER_ID,

    c.CUSTOMER_NAME,

    h.CUSTOMER_CITY,
    h.CUSTOMER_STATE,

    c.CUSTOMER_DOB,

    h.DBT_VALID_FROM AS EFFECTIVE_FROM,
    h.DBT_VALID_TO AS EFFECTIVE_TO,

    IFF(h.DBT_VALID_TO IS NULL, TRUE, FALSE) AS IS_CURRENT,

    h.DBT_SCD_ID AS CUSTOMER_VERSION_ID

FROM customer_history h

LEFT JOIN latest_customer_attributes c
    ON h.CUSTOMER_ID = c.CUSTOMER_ID
