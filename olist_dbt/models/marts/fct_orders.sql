with orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select * from {{ ref('stg_customers') }}

),

-- one row per order: summarize the items (an order can have several)
items_per_order as (

    select
        order_id,
        count(*)                 as items_count,
        sum(item_price)          as products_value,
        sum(freight_cost)        as freight_value,
        max(shipping_limit_at)   as shipping_limit_at   -- NEW: latest seller deadline in the order
    from {{ ref('stg_order_items') }}
    group by order_id

),

-- one row per order: summarize the payments (an order can have several)
payments_per_order as (

    select
        order_id,
        count(*)              as payments_count,
        sum(payment_amount)   as paid_amount
    from {{ ref('stg_payments') }}
    group by order_id

),

-- one row per order: keep only the most recent review (our Day 2 decision)
latest_review as (

    select
        order_id,
        review_score
    from {{ ref('stg_reviews') }}
    qualify row_number() over (
        partition by order_id
        order by review_answered_at desc, review_created_at desc
    ) = 1

),

joined as (

    select
        -- keys
        orders.order_id,
        orders.customer_id,
        customers.customer_unique_id,

        -- descriptive
        orders.order_status,
        customers.state                                   as customer_state,

        -- dates
        orders.purchased_at,
        cast(orders.purchased_at as date)                 as order_date,
        orders.approved_at,
        orders.shipped_at,
        orders.delivered_at,
        orders.estimated_delivery_at,
        items_per_order.shipping_limit_at,

        -- money (0 when an order has no items or payments)
        coalesce(items_per_order.items_count, 0)          as items_count,
        coalesce(items_per_order.products_value, 0)       as products_value,
        coalesce(items_per_order.freight_value, 0)        as freight_value,
        coalesce(items_per_order.products_value, 0)
          + coalesce(items_per_order.freight_value, 0)    as order_value,
        coalesce(payments_per_order.payments_count, 0)    as payments_count,
        coalesce(payments_per_order.paid_amount, 0)       as paid_amount,

        -- delivery (now using the days_between macro: works on DuckDB and BigQuery)
        orders.delivered_at is not null                   as is_delivered,
        {{ days_between('orders.purchased_at', 'orders.delivered_at') }}
                                                          as delivery_days,
        {{ days_between('cast(orders.estimated_delivery_at as date)',
                        'cast(orders.delivered_at as date)') }}
                                                          as delivery_delay_days,
        case
            when orders.delivered_at is null then null
            when cast(orders.delivered_at as date)
               > cast(orders.estimated_delivery_at as date) then true
            else false
        end                                               as is_late,

        -- NEW: the two parts of the delivery
        {{ days_between('orders.approved_at', 'orders.shipped_at') }}
                                                          as seller_handling_days,
        {{ days_between('orders.shipped_at', 'orders.delivered_at') }}
                                                          as carrier_transit_days,

        -- NEW: did the seller ship after the deadline?
        case
            when orders.shipped_at is null then null
            when orders.shipped_at > items_per_order.shipping_limit_at then true
            else false
        end                                               as is_shipped_late_by_seller,

        -- review
        latest_review.review_score,
        latest_review.review_score is not null            as has_review

    from orders
    left join customers
        on orders.customer_id = customers.customer_id
    left join items_per_order
        on orders.order_id = items_per_order.order_id
    left join payments_per_order
        on orders.order_id = payments_per_order.order_id
    left join latest_review
        on orders.order_id = latest_review.order_id

),

final as (

    select
        *,
        -- NEW: why was a delivered order late?
        case
            when not is_delivered then null
            when not is_late then 'on_time'
            when is_shipped_late_by_seller then 'seller_late'
            else 'carrier_late'
        end                                               as late_cause
    from joined

)

, with_cohort as (

    select
        *,
        cast(date_trunc('month', min(order_date) over (partition by customer_unique_id)) as date) as first_order_month,
        cast(date_trunc('month', order_date) as date) as order_month
    from final

)

select
    *,
    case late_cause
        when 'on_time'      then 'On time'
        when 'carrier_late' then 'Carrier late'
        when 'seller_late'  then 'Seller late'
    end as late_cause_label,
    case late_cause
        when 'on_time'      then 1
        when 'carrier_late' then 2
        when 'seller_late'  then 3
    end as late_cause_sort,
    {{ dbt.datediff('first_order_month', 'order_month', 'month') }} as months_since_first_order
from with_cohort