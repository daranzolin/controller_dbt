/*
    dim_account

    Grain: one row per sub-object (Character -> Object -> Sub-object).
    Built from both budget and actuals; most recent name wins.
*/

with lines as (

    select * from {{ ref('int_budget_and_actuals') }}

)

select
    account_key,
    character_code,
    arg_max("character", fiscal_year)   as "character",
    object_code,
    arg_max(object, fiscal_year)        as object,
    sub_object_code,
    arg_max(sub_object, fiscal_year)    as sub_object
from lines
group by account_key, character_code, object_code, sub_object_code
