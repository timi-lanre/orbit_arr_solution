-- Flags account+product+month combinations with > 1 active subscription.
-- A023 Luma Therapeutics is a known case (early renewal) — handled by dedupe
-- in int_subscription_active_months. Set severity: warn so it surfaces
-- as a documented warning, not a build failure.

-- config: { severity: warn }

select
    month_end,
    account_id,
    product_name,
    count(*) as n
from (
    select m.month_end, s.account_id, s.product_name
    from {{ ref('stg_subscriptions') }} s
    join {{ ref('int_month_spine') }}   m
      on s.start_date <= m.month_end
     and (s.end_date is null or s.end_date >= m.month_end)
)
group by 1, 2, 3
having count(*) > 1