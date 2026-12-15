/*
    stg_actuals

    Codes and names are trimmed, and blank values become null.

    Grain: one row per spending or revenue line, as published.
    'Actual' of fct_budget_vs_actuals.

*/

with source as (

    select * from {{ source('datasf', 'raw_spending_and_revenue') }}

),

cleaned as (

    select

        'Actual'                                         as record_type,
        cast(trim(fiscal_year) as integer)               as fiscal_year,
        trim(revenue_or_spending)                        as revenue_or_spending,
        upper(trim(related_govt_units)) = 'YES'          as is_related_govt_unit,

        -- organization
        nullif(trim(organization_group_code), '')        as organization_group_code,
        nullif(trim(organization_group), '')             as organization_group,
        nullif(trim(department_code), '')                as department_code,
        nullif(trim(department), '')                     as department,
        nullif(trim(program_code), '')                   as program_code,
        nullif(trim(program), '')                        as program,

        -- account type
        nullif(trim(character_code), '')                 as character_code,
        nullif(trim("character"), '')                    as "character",
        nullif(trim(object_code), '')                    as object_code,
        nullif(trim("object"), '')                       as "object",
        nullif(trim(sub_object_code), '')                as sub_object_code,
        nullif(trim(sub_object), '')                     as sub_object,

        -- fund
        nullif(trim(fund_type_code), '')                 as fund_type_code,
        nullif(trim(fund_type), '')                      as fund_type,
        nullif(trim(fund_code), '')                      as fund_code,
        nullif(trim(fund), '')                           as fund,
        nullif(trim(fund_category_code), '')             as fund_category_code,
        nullif(trim(fund_category), '')                  as fund_category,

        cast(amount as decimal(18, 2))                   as amount

    from source

)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['organization_group_code', 'department_code', 'program_code']) }} as organization_key,
    {{ dbt_utils.generate_surrogate_key(['character_code', 'object_code', 'sub_object_code']) }}          as account_key,
    {{ dbt_utils.generate_surrogate_key(['fund_type_code', 'fund_code', 'fund_category_code']) }}         as fund_key
from cleaned
