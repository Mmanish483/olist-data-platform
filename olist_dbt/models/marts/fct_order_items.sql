with items as (

    select * from {{ ref('stg_order_items') }}

),

orders as (

    select * from {{ ref('fct_orders') }}

),

final as (

    select
        -- keys
        items.order_item_key,
        items.order_id,
        items.item_number,
        items.product_id,
        items.seller_id,
        orders.customer_unique_id,

        -- order context (for filtering and grouping, not for summing)
        orders.order_status,
        orders.order_date,
        orders.is_delivered,
        orders.is_late,

        -- item measures (safe to sum)
        items.item_price,
        items.freight_cost,
        items.item_price + items.freight_cost           as item_value,

        -- seller shipping performance
        items.shipping_limit_at,
        orders.shipped_at,
        case
            when orders.shipped_at is null then null
            when orders.shipped_at > items.shipping_limit_at then true
            else false
        end                                             as is_shipped_late_by_seller

    from items
    inner join orders
        on items.order_id = orders.order_id

)

select * from final