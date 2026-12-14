
{{ config(materialized='view') }}

WITH customer_records AS (

    SELECT
        CUSTOMER_ID,
        CUSTOMER_NAME,
        CUSTOMER_CITY,
        CUSTOMER_STATE,
        CUSTOMER_DOB,
        ORDER_UPDATED_AT,
        INGESTION_TIMESTAMP

    FROM {{ ref('silver_orders') }}

    WHERE CUSTOMER_ID IS NOT NULL
      AND TRIM(CUSTOMER_ID) != ''

),

ranked_customers AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY CUSTOMER_ID
            ORDER BY
                ORDER_UPDATED_AT DESC,
                INGESTION_TIMESTAMP DESC
        ) AS CUSTOMER_RANK

    FROM customer_records

)

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    CUSTOMER_CITY,
    CUSTOMER_STATE,
    CUSTOMER_DOB,
    ORDER_UPDATED_AT,
    INGESTION_TIMESTAMP

FROM ranked_customers
WHERE CUSTOMER_RANK = 1
