/*
    budget_vs_actuals_wide

    Grain: same as fct_budget_vs_actuals (one row per fiscal year x
    revenue/spending x related-govt-unit flag x program x sub-object x fund
    category), with every dimension attribute joined on.

*/

with fct as (

    select * from {{ ref('fct_budget_vs_actuals') }}

),

current_year as (

    -- Latest fiscal year with any actuals; its actuals are year-to-date.
    select max(fiscal_year) as fiscal_year
    from fct
    where actual_amount <> 0

)

select

    -- ---- time ------------------------------------------------------------
    fct.fiscal_year,
    fct.fiscal_year = current_year.fiscal_year              as is_current_fiscal_year_ytd,

    -- ---- revenue / spending ----------------------------------------------
    fct.revenue_or_spending,

    -- ---- organization ----------------------------------------------------
    org.organization_group_code,
    org.organization_group,
    org.department_code,
    org.department,
    org.program_code,
    org.program,

    -- ---- account ---------------------------------------------------------
    acct.character_code,
    acct."character",
    acct.object_code,
    acct."object",
    acct.sub_object_code,
    acct.sub_object,

    -- ---- fund ------------------------------------------------------------
    fund.fund_type_code,
    fund.fund_type,
    fund.fund_code,
    fund.fund,
    fund.fund_category_code,
    fund.fund_category,

    -- ---- filter flags ----------------------------------------------------
    fct.is_related_govt_unit,
    -- Like-for-like comparison: excludes actuals that never have a budget
    -- (related government units and the 'Unspecified' fund category).
    not fct.is_related_govt_unit
        and coalesce(fund.fund_category, '') <> 'Unspecified' as is_budgeted_comparable,

    -- ---- measures --------------------------------------------------------
    fct.budget_amount,
    fct.actual_amount,
    fct.variance_amount,
    -- Positive = good: under budget for spending, over budget for revenue.
    case
        when fct.revenue_or_spending = 'Spending' then -fct.variance_amount
        else fct.variance_amount
    end                                                     as favorable_variance_amount,
    fct.pct_of_budget_used,

    -- ---- keys (for joining back to the star schema) ----------------------
    fct.organization_key,
    fct.account_key,
    fct.fund_key

from fct
cross join current_year
left join {{ ref('dim_organization') }} as org  using (organization_key)
left join {{ ref('dim_account') }}      as acct using (account_key)
left join {{ ref('dim_fund') }}         as fund using (fund_key)
