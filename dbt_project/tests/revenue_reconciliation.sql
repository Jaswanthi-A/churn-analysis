-- Test: Total annual revenue lost in the customer_360 mart should
-- match what we compute directly from the raw source data.
-- If they differ by more than $1, we have a data loss or 
-- transformation bug somewhere in the pipeline.
-- This test FAILS when the query returns rows.

with mart_total as (
    select sum(annual_revenue_lost) as mart_revenue
    from {{ ref('customer_360') }}
),

raw_total as (
    select sum(monthlycharges * 12) as raw_revenue
    from {{ source('raw', 'telco_raw') }}
    where churn = true
)

select 
    mart_total.mart_revenue,
    raw_total.raw_revenue,
    abs(mart_total.mart_revenue - raw_total.raw_revenue) as difference
from mart_total, raw_total
where abs(mart_total.mart_revenue - raw_total.raw_revenue) > 1