/*
    Which departments are the most over or under their spending budget in the
    most recent complete fiscal year (FY2026)?

    Ranked on OPERATING funds only.

    Related government units and 'Unspecified' lines have no budget and are
    excluded (is_budgeted_comparable).
*/

with lines as (

    select *
    from {{ ref('budget_vs_actuals_wide') }}
    where fiscal_year = 2026
      and revenue_or_spending = 'Spending'
      and is_budgeted_comparable

),

by_department as (

    select
        fiscal_year,
        department_code,
        department,
        sum(budget_amount) filter (where fund_category = 'Operating')             as operating_budget,
        sum(actual_amount) filter (where fund_category = 'Operating')             as operating_actual,
        operating_actual - operating_budget                                       as operating_variance,
        round(operating_actual / nullif(operating_budget, 0), 3)                  as operating_pct_of_budget_used,
        coalesce(sum(budget_amount) filter (where fund_category <> 'Operating'), 0) as non_operating_budget,
        coalesce(sum(actual_amount) filter (where fund_category <> 'Operating'), 0) as non_operating_actual
    from lines
    group by fiscal_year, department_code, department

),

ranked as (

    select
        *,
        row_number() over (order by operating_variance desc) as over_rank,
        row_number() over (order by operating_variance asc)  as under_rank
    from by_department
    where operating_budget is not null   -- departments with no operating budget can't be ranked

)

select
    case when operating_variance > 0 then 'Most over budget' else 'Most under budget' end as result,
    fiscal_year,
    department_code,
    department,
    operating_budget,
    operating_actual,
    operating_variance,
    operating_pct_of_budget_used,
    non_operating_budget,
    non_operating_actual
from ranked
where (over_rank <= 5 and operating_variance > 0)
   or (under_rank <= 5 and operating_variance < 0)
order by operating_variance desc
