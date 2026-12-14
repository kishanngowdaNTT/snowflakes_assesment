
{% snapshot snap_customers %}

{{
    config(
        target_schema='GOLD',
        unique_key='CUSTOMER_ID',
        strategy='check',
        check_cols=[
            'CUSTOMER_CITY',
            'CUSTOMER_STATE'
        ],
        invalidate_hard_deletes=False
    )
}}

SELECT
    CUSTOMER_ID,
    CUSTOMER_CITY,
    CUSTOMER_STATE

FROM {{ ref('int_customers') }}

{% endsnapshot %}
