{{ config(materialized='view') }}

-- one row per subscription per month where active at month-end.
-- Active = start_date <= month_end AND (end_date IS NULL OR end_date >= month_end)
-- end_date is the last active day (inclusive).
-- Overlap dedupe: if same account+product has >1 active sub in a month


select * except (rn_overlap)
from (
    select
        m.month_end,
        m.month_label,
        s.subscription_id,
        s.account_id,
        s.product_name,
        s.plan_type,
        s.arr,
        row_number() over (
            partition by m.month_end, s.account_id, s.product_name
            order by s.start_date desc, s.subscription_id desc
        ) as rn_overlap
    from {{ ref('stg_subscriptions') }} s
    join {{ ref('int_reporting_period') }}   m
      on s.start_date <= m.month_end
     and (s.end_date is null or s.end_date >= m.month_end)
)
where rn_overlap = 1