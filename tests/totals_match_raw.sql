-- Total budget and actual amounts in the mart must match the raw tables

with totals as (

    select
        (select sum(cast(budget as decimal(18, 2)))
         from {{ source('datasf', 'raw_budget') }}
         where cast(fiscal_year as integer) between 2023 and 2027) as raw_budget,

        (select sum(cast(amount as decimal(18, 2)))
         from {{ source('datasf', 'raw_spending_and_revenue') }}
         where cast(fiscal_year as integer) between 2023 and 2027) as raw_actual,

        (select sum(budget_amount) from {{ ref('budget_vs_actuals_wide') }}) as mart_budget,
        (select sum(actual_amount) from {{ ref('budget_vs_actuals_wide') }}) as mart_actual

)

select *
from totals
where raw_budget <> mart_budget
   or raw_actual <> mart_actual
