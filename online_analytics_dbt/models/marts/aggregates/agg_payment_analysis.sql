
{{ config(materialized='table') }}

SELECT
    pm.PAYMENT_METHOD,
    pm.PAYMENT_PROVIDER,

    COUNT(DISTINCT f.ORDER_ID) AS TOTAL_ORDERS,
    SUM(f.NET_AMOUNT) AS TOTAL_NET_SALES,
    AVG(f.NET_AMOUNT) AS AVERAGE_ORDER_VALUE

FROM {{ ref('fact_orders') }} f

LEFT JOIN {{ ref('dim_payment') }} pm
    ON f.PAYMENT_KEY = pm.PAYMENT_KEY

GROUP BY
    pm.PAYMENT_METHOD,
    pm.PAYMENT_PROVIDER
