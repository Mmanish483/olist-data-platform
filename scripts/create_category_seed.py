import duckdb

con = duckdb.connect("olist.duckdb")

con.sql("""
    COPY (
        SELECT
            product_category_name         AS category_name_pt,
            product_category_name_english AS category_name_en
        FROM raw.product_category_name_translation
        ORDER BY 1
    )
    TO 'olist_dbt/seeds/category_translation.csv' (HEADER)
""")

con.close()
print("Seed file created: olist_dbt/seeds/category_translation.csv")
