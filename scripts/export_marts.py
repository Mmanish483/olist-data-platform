import duckdb
from pathlib import Path

EXPORT_DIR = Path("exports")
EXPORT_DIR.mkdir(exist_ok=True)          # create the folder if it doesn't exist

MART_TABLES = [
    "fct_orders",
    "fct_order_items",
    "dim_customers",
    "dim_products",
    "dim_sellers",
    "dim_date",
]

con = duckdb.connect("olist.duckdb", read_only=True)

for table in MART_TABLES:
    path = EXPORT_DIR / f"{table}.parquet"
    con.execute(f"COPY (SELECT * FROM main.{table}) TO '{path.as_posix()}' (FORMAT PARQUET)")
    rows = con.execute(f"SELECT COUNT(*) FROM main.{table}").fetchone()[0]
    print(f"{table}: {rows:,} rows -> {path}")

con.close()