{{ config(materialized='table') }}

select
    c.customer_id,
    c.gender,
    c.is_senior,
    c.has_partner,
    c.has_dependents,
    s.contract_type,
    s.payment_method,
    s.uses_paperless_billing,
    b.monthly_charges,
    b.total_charges,
    t.tenure_months,
    t.tenure_bucket,
    r.risk_score,
    case
        when r.risk_score >= 70 then '1: Critical'
        when r.risk_score >= 50 then '2: High'
        when r.risk_score >= 30 then '3: Medium'
        else '4: Low'
    end as risk_tier,
    ch.has_churned,
    case when ch.has_churned then b.monthly_charges * 12 else 0 end 
        as annual_revenue_lost
from {{ ref('stg_telco__customers') }} c
inner join {{ ref('stg_telco__subscriptions') }} s on c.customer_id = s.customer_id
inner join {{ ref('stg_telco__billing') }} b on c.customer_id = b.customer_id
inner join {{ ref('int_customer_tenure_buckets') }} t on c.customer_id = t.customer_id
inner join {{ ref('int_customer_risk_factors') }} r on c.customer_id = r.customer_id
inner join {{ ref('stg_telco__churn') }} ch on c.customer_id = ch.customer_id