/*
    Which departments are the most over or under their spending budget in the
    most recent complete fiscal year (FY2026)?

    Assumptions:

    1. Operating funds only. 

    2. Related government units are excluded.

    3. Debt service paid from 'Unspecified' funds is counted as operating
       spending. 
*/

with related_govt_unit_funds as (

    select distinct fund_code
    from {{ ref('budget_vs_actuals_wide') }}
    where is_related_govt_unit

),

lines as (

    select *
    from {{ ref('budget_vs_actuals_wide') }}
    where fiscal_year = 2026
      and revenue_or_spending = 'Spending'
      and fund_code not in (select fund_code from related_govt_unit_funds)

),

by_department as (

    select
        fiscal_year,
        department_code,
        department,
        sum(budget_amount) filter (where fund_category = 'Operating')        as operating_budget,
        coalesce(sum(actual_amount) filter (where fund_category = 'Operating'), 0)
                                                                              as operating_actual,
        coalesce(sum(actual_amount) filter (
            where fund_category = 'Unspecified' and "character" = 'Debt Service'
        ), 0)                                                                 as debt_service_from_other_funds,
        operating_actual + debt_service_from_other_funds                      as actual,
        actual - operating_budget                                             as variance,
        round(actual / nullif(operating_budget, 0), 3)                        as pct_of_budget_used
    from lines
    group by fiscal_year, department_code, department

),

ranked as (

    select
        *,
        row_number() over (order by variance desc) as over_rank,
        row_number() over (order by variance asc)  as under_rank
    from by_department
    where operating_budget is not null   -- no operating budget, nothing to compare

)

select
    case when variance > 0 then 'Most over budget' else 'Most under budget' end as result,
    fiscal_year,
    department_code,
    department,
    operating_budget                    as budget,
    operating_actual,
    debt_service_from_other_funds,
    actual,
    variance,
    pct_of_budget_used
from ranked
where (over_rank <= 5 and variance > 0)
   or (under_rank <= 5 and variance < 0)
order by variance desc
