{{ config(materialized='view') }}

with subs as (
    select * from {{ ref('stg_telco__subscriptions') }}
),
billing as (
    select * from {{ ref('stg_telco__billing') }}
),
tenure as (
    select * from {{ ref('int_customer_tenure_buckets') }}
)

select
    s.customer_id,
    case when s.contract_type = 'Month-to-month' then 30 else 0 end
    + case when t.tenure_months <= 6 then 25 else 0 end
    + case when b.monthly_charges > 70 then 15 else 0 end
    + case when s.payment_method = 'Electronic check' then 15 else 0 end
    + case when t.tenure_months <= 12 and b.monthly_charges > 80 then 15 else 0 end
    as risk_score
from subs s
inner join billing b on s.customer_id = b.customer_id
inner join tenure t on s.customer_id = t.customer_id