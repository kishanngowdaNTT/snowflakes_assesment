
{{ config(materialized='view') }}

WITH valid_orders AS (

    SELECT *
    FROM {{ ref('int_orders_validated') }}
    WHERE IS_VALID = TRUE

),

ranked_orders AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY ORDER_ID
            ORDER BY ORDER_UPDATED_AT DESC, INGESTION_TIMESTAMP DESC
        ) AS ORDER_VERSION_RANK

    FROM valid_orders

)

SELECT *
FROM ranked_orders
