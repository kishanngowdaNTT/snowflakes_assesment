
{% snapshot snap_customers %}

{{
    config(
        target_schema='GOLD',
        unique_key='CUSTOMER_ID',
        strategy='timestamp',
        updated_at='ORDER_UPDATED_AT',
        invalidate_hard_deletes=True
    )
}}

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    CUSTOMER_CITY,
    CUSTOMER_STATE,
    CUSTOMER_DOB,
    ORDER_UPDATED_AT

FROM {{ ref('int_customers') }}

{% endsnapshot %}
