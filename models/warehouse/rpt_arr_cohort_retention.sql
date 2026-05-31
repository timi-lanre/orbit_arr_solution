{{ config(materialized='table') }}

-- Cohort retention: acquisition month × months since acquisition → ARR + retention %.
-- Cohort = first month where movement_type = 'new'.
-- LEFT JOIN preserves zero-ARR months so churned customers don't disappear.

with cohorts as (
    select customer_id, customer_name, month_label as cohort_month
    from {{ ref('fct_customer_arr_movements') }}
    where movement_type = 'new'
),
cohort_arr as (
    select
        c.cohort_month,
        c.customer_id,
        c.customer_name,
        f.month_label,
        date_diff(
            parse_date('%Y-%m', f.month_label),
            parse_date('%Y-%m', c.cohort_month),
            month
        ) as months_since_acquisition,
        coalesce(f.arr, 0) as arr
    from cohorts c
    left join {{ ref('fct_customer_arr_monthly') }} f using (customer_id)
    where f.month_label >= c.cohort_month
)
select
    cohort_month,
    months_since_acquisition,
    count(distinct customer_id)   as customers,
    sum(arr)                      as cohort_arr,
    first_value(sum(arr)) over (
        partition by cohort_month
        order by months_since_acquisition
    )                             as cohort_opening_arr,
    safe_divide(
        sum(arr),
        first_value(sum(arr)) over (
            partition by cohort_month
            order by months_since_acquisition
        )
    )                             as retention_pct
from cohort_arr
group by 1, 2
order by cohort_month, months_since_acquisition