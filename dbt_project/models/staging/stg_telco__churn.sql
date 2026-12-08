{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'telco_raw') }}
)

select
    customerid as customer_id,
    churn as has_churned
from source