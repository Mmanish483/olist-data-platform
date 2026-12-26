import duckdb
from pathlib import Path

RAW_DIR = Path("data/raw")      # where the CSV files are
DB_PATH = "olist.duckdb"        # the database file to create

con = duckdb.connect(DB_PATH)                   # open (or create) the database
con.execute("CREATE SCHEMA IF NOT EXISTS raw")  # a 'raw' area for untouched data

for csv_file in sorted(RAW_DIR.glob("*.csv")):
    # olist_orders_dataset.csv -> orders
    table_name = csv_file.stem.replace("olist_", "").replace("_dataset", "")

    con.execute(f"""
        CREATE OR REPLACE TABLE raw.{table_name} AS
        SELECT * FROM read_csv_auto('{csv_file.as_posix()}')
    """)

    row_count = con.execute(f"SELECT COUNT(*) FROM raw.{table_name}").fetchone()[0]
    print(f"raw.{table_name}: {row_count:,} rows")

con.close()