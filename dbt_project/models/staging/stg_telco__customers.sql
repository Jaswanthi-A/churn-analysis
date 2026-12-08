{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'telco_raw') }}
),

renamed as (
    select
        customerid as customer_id,
        gender,
        case when seniorcitizen = 1 then true else false end as is_senior,
        partner as has_partner,
        dependents as has_dependents
    from source
)

select * from renamed