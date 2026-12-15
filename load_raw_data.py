# /// script
# dependencies = ["duckdb", "pandas", "truststore"]
# ///
"""Load raw SF Controller datasets into dev.duckdb. Run with: uv run load_raw_data.py"""

import duckdb
import pandas as pd
import truststore

truststore.inject_into_ssl()  # uv's Python doesn't ship system SSL certs

DATASETS = {
    "budget": "https://data.sf.gov/resource/xdgd-c79v.csv?$limit=99999999",
    "spending_and_revenue": "https://data.sf.gov/resource/bpnb-jwfb.csv?$limit=99999999",
}

con = duckdb.connect("dev.duckdb")
con.execute("create schema if not exists raw")

for table, url in DATASETS.items():
    df = pd.read_csv(url, dtype=str)  # keep as text; cast in dbt staging
    con.execute(f"create or replace table raw.{table} as select * from df")
    print(f"Loaded {len(df):,} rows into raw.{table}")
