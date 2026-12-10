{% snapshot snap_customer_contracts %}

{{
    config(
      target_schema='snapshots',
      unique_key='customer_id',
      strategy='check',
      check_cols=['contract_type', 'payment_method', 'monthly_charges'],
      invalidate_hard_deletes=True,
    )
}}

select
    s.customer_id,
    s.contract_type,
    s.payment_method,
    b.monthly_charges
from {{ ref('stg_telco__subscriptions') }} s
inner join {{ ref('stg_telco__billing') }} b 
    on s.customer_id = b.customer_id

{% endsnapshot %}