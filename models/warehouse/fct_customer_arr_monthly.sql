{{ config(materialized='table') }}

-- Grain: one row per customer per month-end.
-- Children rolled up to parent via customer_id from stg_accounts.
-- Product splits included at this aggregation level.

select
    acc.customer_id,
    acc.customer_name,
    am.month_end,
    am.month_label,
    sum(am.arr)                                              as arr,
    count(*)                                                 as active_subscriptions,
    sum(if(am.product_name = 'Orbit Platform',  am.arr, 0))  as arr_platform,
    sum(if(am.product_name = 'Orbit Analytics', am.arr, 0))  as arr_analytics,
    sum(if(am.product_name = 'Orbit Connect',   am.arr, 0))  as arr_connect
from {{ ref('int_subscription_active_months') }} am
join {{ ref('stg_accounts') }} acc using (account_id)
group by 1, 2, 3, 4