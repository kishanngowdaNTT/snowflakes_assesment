
{{
    config(
        materialized='incremental',
        unique_key='ORDER_ID',
        incremental_strategy='merge',
        on_schema_change='sync_all'
    )
}}

SELECT *
    EXCLUDE (ORDER_VERSION_RANK)
FROM {{ ref('int_orders_deduplicated') }}
