
{{ config(materialized='table') }}

WITH orders AS (

    SELECT *
    FROM {{ ref('silver_orders') }}

)

SELECT
    o.ORDER_ID,

    d.DATE_KEY,
    c.CUSTOMER_KEY,
    p.PRODUCT_KEY,
    pm.PAYMENT_KEY,

    o.ORDER_ID AS ORDER_NUMBER,
    o.ORDER_DATE,
    o.ORDER_STATUS,

    o.CUSTOMER_ID,
    o.PRODUCT_ID,
    o.PAYMENT_METHOD_ID,

    o.QUANTITY,
    o.UNIT_PRICE,
    o.DISCOUNT,

    o.QUANTITY * o.UNIT_PRICE AS GROSS_AMOUNT,

    o.DISCOUNT AS DISCOUNT_AMOUNT,

    (o.QUANTITY * o.UNIT_PRICE)
        - o.DISCOUNT AS NET_AMOUNT,

    o.ORDER_UPDATED_AT,
    o.BATCH_ID

FROM orders o

LEFT JOIN {{ ref('dim_date') }} d
    ON o.ORDER_DATE = d.FULL_DATE

LEFT JOIN {{ ref('dim_customer') }} c
    ON o.CUSTOMER_ID = c.CUSTOMER_ID
   AND c.IS_CURRENT = TRUE

LEFT JOIN {{ ref('dim_product') }} p
    ON o.PRODUCT_ID = p.PRODUCT_ID

LEFT JOIN {{ ref('dim_payment') }} pm
    ON o.PAYMENT_METHOD_ID = pm.PAYMENT_METHOD_ID
