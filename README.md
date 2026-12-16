# Budget vs. Actuals

A dbt project that compares San Francisco's adopted budget with actual spending
and revenue, by department. It uses two public DataSF datasets and a local
DuckDB database.

## Setup (once)

1. Install [uv](https://docs.astral.sh/uv/), then dbt:

   ```
   uv tool install dbt-core --with dbt-duckdb
   ```

2. Add this to `~/.dbt/profiles.yml`:

   ```yaml
   controller:
     target: dev
     outputs:
       dev:
         type: duckdb
         path: dev.duckdb
   ```

## Run

From the project folder:

```
uv run load_raw_data.py   # download the data into dev.duckdb
dbt deps                  # install dbt packages
dbt build                 # build the tables and run the tests
```

## See the results

The main table is `budget_vs_actuals_wide` in `dev.duckdb`.

To list the departments most over and under their FY2026 spending budget:

```
dbt show --select department_spending_most_over_and_under --limit 10
```

Add `--output json` if some columns, such as variance, are cut off.

For a plain-language overview, see
[how the numbers are prepared](docs/non_technical_explanation.md).
