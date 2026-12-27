-- Fails if the total item price differs between staging, fct_orders and fct_order_items.
-- A small tolerance (0.01 BRL) ignores tiny rounding differences.

with totals as (

    select
        (select sum(item_price)     from {{ ref('stg_order_items') }}) as staging_total,
        (select sum(products_value) from {{ ref('fct_orders') }})      as orders_total,
        (select sum(item_price)     from {{ ref('fct_order_items') }}) as items_total

)

select *
from totals
where abs(staging_total - orders_total) > 0.01
   or abs(staging_total - items_total)  > 0.01