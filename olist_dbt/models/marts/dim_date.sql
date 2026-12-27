with date_spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2016-01-01' as date)",
        end_date="cast('2019-01-01' as date)"
    ) }}

),

final as (

    select
        cast(date_day as date)                         as date_day,
        extract(year from date_day)                    as year,
        extract(quarter from date_day)                 as quarter,
        extract(month from date_day)                   as month,
        strftime(date_day, '%B')                       as month_name,
        strftime(date_day, '%Y-%m')                    as year_month,
        extract(week from date_day)                    as week_of_year,
        extract(isodow from date_day)                  as day_of_week,
        strftime(date_day, '%A')                       as day_name,
        extract(isodow from date_day) in (6, 7)        as is_weekend
    from date_spine

)

select * from final