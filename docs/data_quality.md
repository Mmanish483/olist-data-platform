# Data quality notes

Issues found in the raw Olist data, how big they are, and what I decided.

| Table | Issue | Size | Decision |
|---|---|---|---|
| customers | Postal codes lost their leading zero when loaded (read as numbers) | Many rows | Restored with lpad to 5 characters in stg_customers |
| order_payments | Payment method 'not_defined' | 3 rows, total value 0 BRL | Kept and allowed in the accepted_values test. No effect on revenue. |
| orders / order_payments | One delivered order has no payment record | 1 order | Kept. Shows 0 paid revenue; item prices still exist. Explains a tiny gap between payment-based and price-based revenue. |

| order_reviews | review_id is not unique: the same review is linked to several orders | 789 review IDs (814 extra rows) | Kept all rows. Grain = review-order pair, key = review_id + order_id (unique, tested). |
| order_reviews | Some orders have more than one review; 768 orders have no review | 551 extra rows; 768 orders | Kept in staging. In fct_orders (Day 3), keep the most recent review per order. |

| products | Products with no category | 610 products | Kept. Will show as "unknown" category in dim_products (Day 3). |
| products | Products with no weight or dimensions | 2 products | Kept. No not_null test on these columns. |
| products / translation | 2 categories missing from Olist's translation file (pc_gamer, portateis_cozinha_e_preparadores_de_alimentos) | 2 categories | Added English names manually to the seed. |
| products | Misspelled raw column names (product_name_lenght, product_description_lenght) | 2 columns | Renamed to name_length and description_length in stg_products. |

| orders | One delivered order has no shipped (carrier) date | 1 order | Kept. Its seller/carrier split is unknown; late_cause shows carrier_late by default. Negligible impact. |