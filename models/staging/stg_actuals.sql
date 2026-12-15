/*
    stg_actuals

    Grain: one row per spending or revenue line, as published.
    'Actual' of fct_budget_vs_actuals.

*/

with source as (

    select * from {{ source('datasf', 'raw_spending_and_revenue') }}

),

cleaned as (

    select

        'Actual'                                         as record_type,
        cast(fiscal_year as integer)                     as fiscal_year,
        revenue_or_spending,
        upper(related_govt_units) = 'YES'                as is_related_govt_unit,

        -- organization
        organization_group_code,
        organization_group,
        department_code,
        department,
        program_code,
        program,

        -- account type
        character_code,
        "character",
        object_code,
        "object",
        sub_object_code,
        sub_object,

        -- fund
        fund_type_code,
        fund_type,
        fund_code,
        fund,
        fund_category_code,
        fund_category,

        cast(amount as decimal(18, 2))                   as amount

    from source

)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['organization_group_code', 'department_code', 'program_code']) }} as organization_key,
    {{ dbt_utils.generate_surrogate_key(['character_code', 'object_code', 'sub_object_code']) }}          as account_key,
    {{ dbt_utils.generate_surrogate_key(['fund_type_code', 'fund_code', 'fund_category_code']) }}         as fund_key
from cleaned
