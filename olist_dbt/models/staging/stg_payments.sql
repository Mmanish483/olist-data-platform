with source as (

    select * from {{ source('olist', 'order_payments') }}

),

renamed as (

    select
        order_id || '-' || cast(payment_sequential as varchar) as payment_key,
        order_id,
        payment_sequential   as payment_number,
        payment_type         as payment_method,
        payment_installments as installments,
        payment_value        as payment_amount
    from source

)

select * from renamed