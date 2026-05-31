# Orbit ARR Reporting Foundation

> BigQuery · dbt · One source of truth, two reporting lenses

**[Full Analysis & Summary →](https://docs.google.com/document/d/12Q8Vqd_h_zi0Xkhqiy3wcyfIp3V2y16kKnWSKRhQPvg/edit?usp=sharing)**
**[Live Dashboard →](https://datastudio.google.com/reporting/8b13599a-2b95-430c-af6a-e4e064cc9104)**

---

## Results — FY2025

| Metric                 |      Value |
| ---------------------- | ---------: |
| Opening ARR (Dec 2024) |   $310,800 |
| Ending ARR (Dec 2025)  | $1,191,000 |
| ARR growth             |      +283% |
| New logo ARR           |  +$533,400 |
| Expansion ARR          |  +$366,000 |
| Contraction ARR        |   −$19,200 |
| Churned ARR            |         $0 |
| NRR (Dec-24 cohort)    |     173.6% |

---

## Architecture

```
staging/          → clean and type source data
warehouse/        → active-month logic, fact tables, report models
analytics_obt/    → mart_customer_arr (OBT — Looker sits here)
snapshots/        → SCD Type 2 for account hierarchy
```

---

## Run it yourself

```bash
git clone <https://github.com/timi-lanre/orbit_arr_solution> && cd orbit-arr
python3 -m venv .venv && source .venv/bin/activate
pip install dbt-bigquery
cp profiles.example.yml ~/.dbt/profiles.yml   # add your GCP project
dbt deps && dbt seed && dbt build


All tests pass. Bridge reconciles to $0 in every month.
```

---

## Models

| Layer         | Model                          | Description                                      |
| ------------- | ------------------------------ | ------------------------------------------------ |
| staging       | stg_subscriptions              | Cast types, derive ARR = monthly_arr × 12        |
| staging       | stg_accounts                   | Resolve customer_id via COALESCE                 |
| warehouse     | int_reporting_period           | Month-end snapshot dates Dec-24 → Dec-25         |
| warehouse     | int_subscription_active_months | Active-at-month-end + overlap dedupe             |
| warehouse     | int_customer_arr_panel         | Shows LAG and cumulative ARR                     |
| warehouse     | fct_customer_arr_monthly       | Snapshot: customer × month ARR                   |
| warehouse     | fct_customer_arr_movements     | Movements: new / expansion / contraction / churn |
| warehouse     | rpt_arr_bridge_monthly         | Company waterfall — Finance lens                 |
| warehouse     | rpt_arr_cohort_retention       | Cohort retention — Sales / CS lens               |
| analytics_obt | mart_customer_arr              | OBT combining snapshot + movements for Looker    |

---

## Key decisions

- **Customer grain** — subsidiaries rolled to top-level parent via
  `COALESCE(parent_account_id, account_id)`. A subsidiary signing a contract
  is expansion, not a new customer.
- **Active = month-end** — snapshot taken on the last day of each month.
  End date is the last active day (inclusive).
- **Movements netted within customer** — adding a product while another renews
  flat = one expansion. Prevents renewals from inflating new and churn.
- **OBT for Looker** — `mart_customer_arr` pre-joins snapshot and movements
  at the same grain so Finance and Sales can self-serve without writing SQL.

---

## Data quality / Modelling considerations

| Issue                                           | Handling                                 |
| ----------------------------------------------- | ---------------------------------------- |
| A023 overlap — two active Platform subs Oct-Nov | ROW_NUMBER dedupe: keep newest contract  |
| monthly_arr is MRR                              | arr = monthly_arr × 12 in staging        |
| Subsidiaries hold own subscriptions             | COALESCE parent rollup                   |
| A007 Atlas Financial has no direct subs         | Customer rollup handles zero-sub parents |

---

## Author

Timi Olanrewaju — timilanre@gmail.com
[LinkedIn](https://linkedin.com/in/timi-o-512bb8b8)
