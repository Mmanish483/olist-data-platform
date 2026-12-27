-- Fails if any order was delivered before it was purchased (impossible in real life).

select
    order_id,
    purchased_at,
    delivered_at
from {{ ref('fct_orders') }}
where delivered_at < purchased_at