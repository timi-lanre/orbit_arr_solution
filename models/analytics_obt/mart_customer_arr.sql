{{ config(materialized='table') }}

-- One Big Table (OBT) — the analytical layer to show waterfall for ARR and for looker self serve.
-- Combines the snapshot balance (fct_customer_arr_monthly) with
-- movement classification (fct_customer_arr_movements) into one wide table.

-- Grain: customer × month (dense — includes zero-ARR months for churn).
-- LEFT JOIN from movements so zero-ARR months are preserved.
-- Looker defines dimensions and measures on top of this model directly.

select
    m.customer_id,
    m.customer_name,
    m.month_end,
    m.month_label,

    -- snapshot measures (current balance)
    coalesce(f.arr, 0)           as arr,
    coalesce(f.arr_platform, 0)  as arr_platform,
    coalesce(f.arr_analytics, 0) as arr_analytics,
    coalesce(f.arr_connect, 0)   as arr_connect,
    coalesce(f.active_subscriptions, 0) as active_subscriptions,

    -- movement measures (what changed)
    m.beginning_arr,
    m.ending_arr,
    m.new_arr,
    m.reactivation_arr,
    m.expansion_arr,
    m.contraction_arr,
    m.churned_arr,
    m.movement_type

from {{ ref('fct_customer_arr_movements') }} m
left join {{ ref('fct_customer_arr_monthly') }} f
       on m.customer_id = f.customer_id
      and m.month_end   = f.month_end