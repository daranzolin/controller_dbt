/*
    fct_budget_vs_actuals

    Grain: one row per fiscal year x revenue/spending x program x sub-object
    x fund category. Join to dim_organization, dim_account and dim_fund to
    roll up or drill down.

    Two legs, stacked and then summed:
        Budget  stg_budget   adopted budget
        Actual  stg_actuals  actual spending and revenue (current year is YTD)

    A line can be in one leg only: budget that was never spent, or spending
    with no budget line. Union-then-sum keeps both; a join would drop one.

*/

with legs as (

    select * from {{ ref('int_budget_and_actuals') }}

)

select

    -- ---- grain -----------------------------------------------------------
    fiscal_year,
    revenue_or_spending,
    is_related_govt_unit,
    organization_key,
    account_key,
    fund_key,

    -- ---- measures ----------------------------------------------------------
    sum(case when record_type = 'Budget' then amount else 0 end)   as budget_amount,
    sum(case when record_type = 'Actual' then amount else 0 end)   as actual_amount,
    actual_amount - budget_amount                                  as variance_amount,
    round(actual_amount / nullif(budget_amount, 0), 4)             as pct_of_budget_used

from legs
group by all
