{{ config(materialized='view') }}

-- Generates month-end snapshot dates Dec-2024 through Dec-2025.
-- Starts in Dec-2024

select
    month_start,
    last_day(month_start)              as month_end,
    format_date('%Y-%m', month_start)  as month_label
from unnest(
    generate_date_array(date '2024-12-01', date '2025-12-01', interval 1 month)
) as month_start