
{{ config(materialized='table') }}

SELECT DISTINCT
    HASH(PRODUCT_ID) AS PRODUCT_KEY,
    PRODUCT_ID,
    PRODUCT_NAME,
    CATEGORY,
    BRAND

FROM {{ ref('silver_orders') }}

WHERE PRODUCT_ID IS NOT NULL
