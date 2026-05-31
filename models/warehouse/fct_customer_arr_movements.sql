{{ config(materialized='table') }}

-- Grain: customer × month ( includes zero-ARR months).
-- Movements netted within customer: adding a product while another renews flat
-- one expansion, not new + churn.

select
    customer_id,
    customer_name,
    month_end,
    month_label,
    coalesce(prev_arr, 0) as beginning_arr,
    arr                   as ending_arr,

    if(coalesce(prev_arr,0)=0 and arr>0 and coalesce(cum_arr_before,0)=0, arr, 0) as new_arr,
    if(coalesce(prev_arr,0)=0 and arr>0 and coalesce(cum_arr_before,0)>0, arr, 0) as reactivation_arr,
    if(coalesce(prev_arr,0)>0 and arr>prev_arr, arr-prev_arr, 0)                   as expansion_arr,
    if(coalesce(prev_arr,0)>0 and arr>0 and arr<prev_arr, prev_arr-arr, 0)         as contraction_arr,
    if(coalesce(prev_arr,0)>0 and arr=0, prev_arr, 0)                              as churned_arr,

    case
        when coalesce(prev_arr,0)=0 and arr>0 and coalesce(cum_arr_before,0)=0 then 'new'
        when coalesce(prev_arr,0)=0 and arr>0 and coalesce(cum_arr_before,0)>0 then 'reactivation'
        when coalesce(prev_arr,0)>0 and arr=0                                  then 'churn'
        when coalesce(prev_arr,0)>0 and arr>prev_arr                           then 'expansion'
        when coalesce(prev_arr,0)>0 and arr>0 and arr<prev_arr                 then 'contraction'
        when coalesce(prev_arr,0)=0 and arr=0                                  then 'inactive'
        else 'no_change'
    end as movement_type

from {{ ref('int_customer_arr_panel') }}