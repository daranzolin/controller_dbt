/*
    dim_fund

    Grain: one row per fund category within a fund (Fund Type -> Fund -> Fund Category).
    Built from both budget and actuals; most recent name wins.
*/

with lines as (

    select * from {{ ref('int_budget_and_actuals') }}

)

select
    fund_key,
    fund_type_code,
    arg_max(fund_type, fiscal_year)     as fund_type,
    fund_code,
    arg_max(fund, fiscal_year)          as fund,
    fund_category_code,
    arg_max(fund_category, fiscal_year) as fund_category
from lines
group by fund_key, fund_type_code, fund_code, fund_category_code
