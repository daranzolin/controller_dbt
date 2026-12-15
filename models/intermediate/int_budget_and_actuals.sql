/*
    int_budget_and_actuals

    Budget and actual lines stacked (union all by name), limited to the most
    recent N fiscal years (var 'mart_fiscal_years', default 5).

    "Most recent" is anchored on the latest fiscal year with actuals (the
    current, year-to-date year), so budget-only future years are excluded.

    Every mart builds from this model, so the window is applied in one place.
*/

with lines as (

    select * from {{ ref('stg_budget') }}
    union all by name
    select * from {{ ref('stg_actuals') }}

)

select *
from lines
-- From N - 1 years before the latest year with actuals, through that year.
where fiscal_year between (select max(fiscal_year) from {{ ref('stg_actuals') }}) - ({{ var('mart_fiscal_years', 5) }} - 1)
                      and (select max(fiscal_year) from {{ ref('stg_actuals') }})
