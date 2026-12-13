{{ config(materialized='view') }}

WITH source_data AS (

    SELECT *
    FROM {{ source('bronze', 'orders_raw') }}
    WHERE batch_id = '{{ var("batch_id") }}'

),

staged AS (

    SELECT
        TRIM(ORDER_ID) AS ORDER_ID,
        ORDER_DATE,
        {{ standardize_text('ORDER_STATUS') }} AS ORDER_STATUS,
        ORDER_UPDATED_AT,
        TRIM(CUSTOMER_ID) AS CUSTOMER_ID,
        {{ standardize_text('CUSTOMER_NAME') }} AS CUSTOMER_NAME,
        {{ standardize_text('CUSTOMER_CITY') }} AS CUSTOMER_CITY,
        {{ standardize_text('CUSTOMER_STATE') }} AS CUSTOMER_STATE,
        CUSTOMER_DOB,
        TRIM(PRODUCT_ID) AS PRODUCT_ID,
        {{ standardize_text('PRODUCT_NAME') }} AS PRODUCT_NAME,
        {{ standardize_text('CATEGORY') }} AS CATEGORY,
        {{ standardize_text('BRAND') }} AS BRAND,
        QUANTITY,
        UNIT_PRICE,
        DISCOUNT,
        PAYMENT_METHOD_ID,
        PAYMENT_METHOD,
        PAYMENT_PROVIDER,
        BATCH_ID,
        SOURCE_FILE,
        INGESTION_TIMESTAMP

    FROM source_data

)

SELECT * FROM staged