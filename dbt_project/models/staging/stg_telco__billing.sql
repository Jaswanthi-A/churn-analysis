{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'telco_raw') }}
),

renamed as (
    select
        customerid as customer_id,
        monthlycharges as monthly_charges,
        coalesce(totalcharges, 0) as total_charges
    from source
)

select * from renamed
