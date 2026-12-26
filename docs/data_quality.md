# Data quality notes

Issues found in the raw Olist data, how big they are, and what I decided.

| Table | Issue | Size | Decision |
|---|---|---|---|
| customers | Postal codes lost their leading zero when loaded (read as numbers) | Many rows | Restored with lpad to 5 characters in stg_customers |
| order_payments | Payment method 'not_defined' | 3 rows, total value 0 BRL | Kept and allowed in the accepted_values test. No effect on revenue. |
| orders / order_payments | One delivered order has no payment record | 1 order | Kept. Shows 0 paid revenue; item prices still exist. Explains a tiny gap between payment-based and price-based revenue. |