{{ config(materialized='view') }}

-- Here we decide the grain is customer, so top level parent (which is the parent_account_id).
-- customer_id = COALESCE(parent_account_id, account_id)

select
    a.account_id,
    a.account_name,
    a.parent_account_id,
    coalesce(a.parent_account_id, a.account_id) as customer_id,
    coalesce(p.account_name, a.account_name)    as customer_name,
    a.parent_account_id is not null             as is_child_account
from {{ ref('accounts') }} a
left join {{ ref('accounts') }} p
       on a.parent_account_id = p.account_id