
{{
    config(
        materialized='incremental',
        unique_key='ORDER_ID',
        incremental_strategy='merge',
        on_schema_change='sync_all'
    )
}}

WITH deduplicated_orders AS (

    SELECT *
    FROM {{ ref('int_orders_deduplicated') }}

),

latest_orders AS (

    SELECT *
    FROM deduplicated_orders

    {% if is_incremental() %}

    WHERE NOT EXISTS (

        SELECT 1
        FROM {{ this }} AS existing

        WHERE existing.ORDER_ID = deduplicated_orders.ORDER_ID

          AND existing.ORDER_UPDATED_AT >=
              deduplicated_orders.ORDER_UPDATED_AT

    )

    {% endif %}

)

SELECT *
    EXCLUDE (ORDER_VERSION_RANK)
FROM latest_orders
