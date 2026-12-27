-- Fails if fct_orders does not have exactly one row per order in stg_orders.

with counts as (

    select
        (select count(*) from {{ ref('fct_orders') }}) as fct_rows,
        (select count(*) from {{ ref('stg_orders') }}) as stg_rows

)

select *
from counts
where fct_rows != stg_rows