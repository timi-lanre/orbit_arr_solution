{{ config(materialized='view') }}

-- monthly_arr is MRR. ARR = monthly_arr * 12

select
    subscription_id,
    account_id,
    product_name,
    plan_type,
    safe_cast(start_date  as date)          as start_date,
    safe_cast(end_date    as date)          as end_date,       
    safe_cast(monthly_arr as numeric)       as mrr,
    safe_cast(monthly_arr as numeric) * 12  as arr,
    safe_cast(seat_count  as int64)         as seat_count,
    current_timestamp()                     as _loaded_at     
from {{ ref('subscriptions') }}