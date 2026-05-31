{{ config(materialized='view') }}

--  every customer × every month, ARR = 0 where inactive.
-- Without zeros, a customer going to $0 has no row.
-- LAG gives prior month ARR. cum_arr_before separates new from reactivation.

with customers as (
    select distinct customer_id, customer_name
    from {{ ref('fct_customer_arr_monthly') }}
),
panel as (
    select c.customer_id, c.customer_name, m.month_end, m.month_label
    from customers c
    cross join {{ ref('int_reporting_period') }} m
),
joined as (
    select
        p.customer_id, p.customer_name, p.month_end, p.month_label,
        coalesce(f.arr, 0)           as arr,
        coalesce(f.arr_platform, 0)  as arr_platform,
        coalesce(f.arr_analytics, 0) as arr_analytics,
        coalesce(f.arr_connect, 0)   as arr_connect
    from panel p
    left join {{ ref('fct_customer_arr_monthly') }} f
           on p.customer_id = f.customer_id and p.month_end = f.month_end
)
select
    *,
    lag(arr) over (partition by customer_id order by month_end)      as prev_arr,
    sum(arr) over (partition by customer_id order by month_end
                   rows between unbounded preceding and 1 preceding)  as cum_arr_before
from joined