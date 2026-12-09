{{ config(materialized='view') }}

select
    customer_id,
    tenure_months,
    case
        when tenure_months <= 6 then '01: 0-6 months'
        when tenure_months <= 12 then '02: 7-12 months'
        when tenure_months <= 24 then '03: 13-24 months'
        when tenure_months <= 48 then '04: 25-48 months'
        else '05: 49+ months'
    end as tenure_bucket
from {{ ref('stg_telco__subscriptions') }}