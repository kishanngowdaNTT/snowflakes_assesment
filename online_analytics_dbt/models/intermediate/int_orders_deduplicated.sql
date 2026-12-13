
{{ config(materialized='view') }}

SELECT *
FROM {{ ref('int_orders_ranked') }}
WHERE ORDER_VERSION_RANK = 1
