with sellers as (

    select * from {{ ref('stg_sellers') }}

),

items as (

    select * from {{ ref('fct_order_items') }}

),

-- one row per seller: sales and shipping performance
seller_sales as (

    select
        seller_id,
        count(*)                                                    as items_sold,
        count(distinct order_id)                                    as orders_count,
        sum(item_price)                                             as total_item_price,
        min(order_date)                                             as first_sale_date,
        max(order_date)                                             as last_sale_date,
        sum(case when shipped_at is not null then 1 else 0 end)     as items_shipped,
        sum(case when is_shipped_late_by_seller then 1 else 0 end)  as items_shipped_late
    from items
    group by seller_id

),

final as (

    select
        sellers.seller_id,
        sellers.zip_code_prefix,
        sellers.city,
        sellers.state,
        coalesce(seller_sales.items_sold, 0)          as items_sold,
        coalesce(seller_sales.orders_count, 0)        as orders_count,
        coalesce(seller_sales.total_item_price, 0)    as total_item_price,
        seller_sales.first_sale_date,
        seller_sales.last_sale_date,
        coalesce(seller_sales.items_shipped, 0)       as items_shipped,
        coalesce(seller_sales.items_shipped_late, 0)  as items_shipped_late,
        case
            when coalesce(seller_sales.items_shipped, 0) = 0 then null
            else round(1.0 * seller_sales.items_shipped_late
                       / seller_sales.items_shipped, 4)
        end                                           as late_shipping_rate
    from sellers
    left join seller_sales
        on sellers.seller_id = seller_sales.seller_id

)

select * from final