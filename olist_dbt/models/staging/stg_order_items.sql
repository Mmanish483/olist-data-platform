with source as (

    select * from {{ source('olist', 'order_items') }}

),

renamed as (

    select
        order_id || '-' || cast(order_item_id as varchar) as order_item_key,
        order_id,
        order_item_id                         as item_number,
        product_id,
        seller_id,
        cast(shipping_limit_date as timestamp) as shipping_limit_at,
        price                                  as item_price,
        freight_value                          as freight_cost
    from source

)

select * from renamed