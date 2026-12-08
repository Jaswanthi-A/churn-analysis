{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'telco_raw') }}
),

renamed as (
    select
        customerid as customer_id,
        tenure as tenure_months,
        contract as contract_type,
        paperlessbilling as uses_paperless_billing,
        paymentmethod as payment_method
    from source
)

select * from renamed