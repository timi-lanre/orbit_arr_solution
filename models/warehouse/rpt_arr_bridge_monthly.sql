{{ config(materialized='table') }}

-- company waterfall. Jan–Dec 2025 only.
-- recon_check must be 0 every month, tested by assert_arr_bridge_reconciles.

select
    month_label,
    sum(beginning_arr)                                                              as beginning_arr,
    sum(new_arr)                                                                    as new_arr,
    sum(reactivation_arr)                                                           as reactivation_arr,
    sum(expansion_arr)                                                              as expansion_arr,
    -sum(contraction_arr)                                                           as contraction_arr,
    -sum(churned_arr)                                                               as churned_arr,
    sum(new_arr+reactivation_arr+expansion_arr-contraction_arr-churned_arr)         as net_new_arr,
    sum(ending_arr)                                                                 as ending_arr,
    sum(ending_arr)-sum(beginning_arr+new_arr+reactivation_arr
        +expansion_arr-contraction_arr-churned_arr)                                 as recon_check,
    countif(ending_arr > 0)                                                         as active_customers,
    countif(movement_type = 'new')                                                  as new_logos,
    countif(movement_type = 'churn')                                                as churned_logos
from {{ ref('fct_customer_arr_movements') }}
where month_label >= '2025-01'
group by month_label
order by month_label