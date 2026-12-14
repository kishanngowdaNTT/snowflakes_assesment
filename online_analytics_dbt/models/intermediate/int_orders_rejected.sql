
{{
    config(
        materialized='incremental',
        schema='BRONZE',
        incremental_strategy='append',
        on_schema_change='sync_all'
    )
}}

WITH invalid_records AS (

    SELECT
        * EXCLUDE (IS_VALID)
    FROM {{ ref('int_orders_validated') }}
    WHERE IS_VALID = FALSE

),

older_versions AS (

    SELECT
        * EXCLUDE (
            ORDER_VERSION_RANK,
            IS_VALID,
            REJECTION_REASON
        ),

        'OLDER_ORDER_VERSION' AS REJECTION_REASON

    FROM {{ ref('int_orders_ranked') }}
    WHERE ORDER_VERSION_RANK > 1

)

SELECT * FROM invalid_records

UNION ALL

SELECT * FROM older_versions
