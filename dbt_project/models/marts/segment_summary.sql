{{ config(materialized='table') }}

with customer_data as (
    select * from {{ ref('customer_360') }}
),

joined_segments as (
    select
        c360.contract_type,
        case 
            when c360.monthly_charges >= 70 then 'High-Revenue'
            else 'Standard-Revenue'
        end as revenue_segment,
        c360.has_churned,
        c360.annual_revenue_lost,
        c360.monthly_charges
    from customer_data c360
)

select
    contract_type,
    revenue_segment,
    count(*) as customer_count,
    sum(case when has_churned then 1 else 0 end) as churned_count,
    round(avg(case when has_churned then 1.0 else 0 end) * 100, 1) as churn_rate_pct,
    sum(annual_revenue_lost) as annual_revenue_lost,
    round(
        sum(annual_revenue_lost) * 100.0 / 
        nullif(sum(sum(annual_revenue_lost)) over (), 0),
        1
    ) as pct_of_total_churn_revenue
from joined_segments
group by 1, 2
order by annual_revenue_lost desc