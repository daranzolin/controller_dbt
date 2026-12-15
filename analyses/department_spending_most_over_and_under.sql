/*
    Which departments are the most over or under their spending budget in the
    most recent complete fiscal year (FY2026)?

    Compared at department level across ALL fund categories. Fund categories
    don't line up between budget and actuals (e.g. debt service budgeted in an
    operating fund but paid from an 'Unspecified' debt service fund), so the
    department total is the fairest single comparison. Trade-off: multi-year
    capital and grant spending can make a department look over or under in
    any one year.

    Every dollar a department spent in the year is counted, including
    spending with no budget anywhere (related government units such as the
    pension and health trusts). Unbudgeted spending counts as over budget.

    The operating_* columns show the same comparison for the Operating fund
    category only (annual appropriations), for context. The gap between the
    two is mostly multi-year capital/grant timing, plus money budgeted in one
    fund category and spent from another. Ranking is on the all-funds variance.
*/

with lines as (

    select *
    from {{ ref('budget_vs_actuals_wide') }}
    where fiscal_year = 2026
      and revenue_or_spending = 'Spending'

),

by_department as (

    select
        fiscal_year,
        department_code,
        department,
        sum(budget_amount)                                   as budget,
        sum(actual_amount)                                   as actual,
        actual - budget                                      as variance,
        round(actual / nullif(budget, 0), 3)                 as pct_of_budget_used,
        coalesce(sum(budget_amount) filter (where fund_category = 'Operating'), 0) as operating_budget,
        coalesce(sum(actual_amount) filter (where fund_category = 'Operating'), 0) as operating_actual,
        operating_actual - operating_budget                  as operating_variance,
        round(operating_actual / nullif(operating_budget, 0), 3) as operating_pct_of_budget_used
    from lines
    group by fiscal_year, department_code, department

),

ranked as (

    select
        *,
        row_number() over (order by variance desc) as over_rank,
        row_number() over (order by variance asc)  as under_rank
    from by_department   -- no-budget departments are ranked too (pct is null)

)

select
    case when variance > 0 then 'Most over budget' else 'Most under budget' end as result,
    fiscal_year,
    department_code,
    department,
    budget,
    actual,
    variance,
    pct_of_budget_used,
    operating_budget,
    operating_actual,
    operating_variance,
    operating_pct_of_budget_used
from ranked
where (over_rank <= 5 and variance > 0)
   or (under_rank <= 5 and variance < 0)
order by variance desc
