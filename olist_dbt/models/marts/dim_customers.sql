with orders as (

    select * from {{ ref('fct_orders') }}

),

customers as (

    select * from {{ ref('stg_customers') }}

),

-- one row per person: their order history
customer_orders as (

    select
        customer_unique_id,
        min(order_date)                                  as first_order_date,
        max(order_date)                                  as last_order_date,
        count(*)                                         as orders_count,
        sum(case when is_delivered then 1 else 0 end)    as delivered_orders_count,
        sum(case when is_late then 1 else 0 end)         as late_orders_count,
        sum(order_value)                                 as total_order_value,
        avg(review_score)                                as avg_review_score
    from orders
    group by customer_unique_id

),

-- one row per person: location from their most recent order
latest_location as (

    select
        orders.customer_unique_id,
        customers.zip_code_prefix,
        customers.city,
        customers.state
    from orders
    inner join customers
        on orders.customer_id = customers.customer_id
    qualify row_number() over (
        partition by orders.customer_unique_id
        order by orders.purchased_at desc
    ) = 1

),

final as (

    select
        customer_orders.customer_unique_id,
        latest_location.zip_code_prefix,
        latest_location.city,
        latest_location.state,
        customer_orders.first_order_date,
        customer_orders.last_order_date,
        customer_orders.orders_count,
        customer_orders.orders_count > 1                 as is_repeat_customer,
        customer_orders.delivered_orders_count,
        customer_orders.late_orders_count,
        customer_orders.total_order_value,
        customer_orders.total_order_value
          / customer_orders.orders_count                 as avg_order_value,
        customer_orders.avg_review_score
    from customer_orders
    left join latest_location
        on customer_orders.customer_unique_id = latest_location.customer_unique_id

)

select * from final