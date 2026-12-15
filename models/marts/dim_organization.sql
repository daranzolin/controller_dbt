/*
    dim_organization

    Grain: one row per program (Organization Group -> Department -> Program).
    Built from both budget and actuals, so every program in either dataset
    is here. When a name changed over time, the most recent one is used.
*/

with lines as (

    select * from {{ ref('int_budget_and_actuals') }}

)

select
    organization_key,
    organization_group_code,
    arg_max(organization_group, fiscal_year)    as organization_group,
    department_code,
    arg_max(department, fiscal_year)            as department,
    program_code,
    arg_max(program, fiscal_year)               as program
from lines
group by organization_key, organization_group_code, department_code, program_code
