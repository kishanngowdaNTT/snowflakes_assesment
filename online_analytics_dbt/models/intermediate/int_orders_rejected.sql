
{{
    config(
        materialized='incremental',
        schema='BRONZE',
        unique_key='REJECTION_KEY',
        incremental_strategy='merge',
        on_schema_change='sync_all'
    )
}}

WITH invalid_records AS (

    SELECT
        ORDER_ID,
        ORDER_DATE,
        ORDER_STATUS,
        ORDER_UPDATED_AT,
        CUSTOMER_ID,
        CUSTOMER_NAME,
        CUSTOMER_CITY,
        CUSTOMER_STATE,
        CUSTOMER_DOB,
        PRODUCT_ID,
        PRODUCT_NAME,
        CATEGORY,
        BRAND,
        QUANTITY,
        UNIT_PRICE,
        DISCOUNT,
        PAYMENT_METHOD_ID,
        PAYMENT_METHOD,
        PAYMENT_PROVIDER,
        BATCH_ID,
        SOURCE_FILE,
        INGESTION_TIMESTAMP,

        'INVALID_RECORD' AS REJECTION_CATEGORY,
        REJECTION_REASON,

        MD5(CONCAT_WS('|',
            COALESCE(ORDER_ID, ''),
            COALESCE(BATCH_ID, ''),
            COALESCE(SOURCE_FILE, ''),
            COALESCE(TO_VARCHAR(ORDER_UPDATED_AT), ''),
            COALESCE(TO_VARCHAR(INGESTION_TIMESTAMP), ''),
            'INVALID_RECORD'
        )) AS REJECTION_KEY

    FROM {{ ref('int_orders_validated') }}
    WHERE IS_VALID = FALSE

),

older_versions AS (

    SELECT
        ORDER_ID,
        ORDER_DATE,
        ORDER_STATUS,
        ORDER_UPDATED_AT,
        CUSTOMER_ID,
        CUSTOMER_NAME,
        CUSTOMER_CITY,
        CUSTOMER_STATE,
        CUSTOMER_DOB,
        PRODUCT_ID,
        PRODUCT_NAME,
        CATEGORY,
        BRAND,
        QUANTITY,
        UNIT_PRICE,
        DISCOUNT,
        PAYMENT_METHOD_ID,
        PAYMENT_METHOD,
        PAYMENT_PROVIDER,
        BATCH_ID,
        SOURCE_FILE,
        INGESTION_TIMESTAMP,

        'OLDER_ORDER_VERSION' AS REJECTION_CATEGORY,
        'OLDER_ORDER_VERSION' AS REJECTION_REASON,

        MD5(CONCAT_WS('|',
            COALESCE(ORDER_ID, ''),
            COALESCE(BATCH_ID, ''),
            COALESCE(SOURCE_FILE, ''),
            COALESCE(TO_VARCHAR(ORDER_UPDATED_AT), ''),
            COALESCE(TO_VARCHAR(INGESTION_TIMESTAMP), ''),
            'OLDER_ORDER_VERSION'
        )) AS REJECTION_KEY

    FROM {{ ref('int_orders_ranked') }}
    WHERE ORDER_VERSION_RANK > 1

),

all_rejected_records AS (

    SELECT * FROM invalid_records

    UNION ALL

    SELECT * FROM older_versions

)

SELECT *
FROM all_rejected_records
