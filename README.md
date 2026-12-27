# Olist E-commerce Analytics Platform

An end-to-end analytics project on **100,000 real orders** from Olist, a Brazilian e-commerce marketplace.
Raw CSV files are turned into a **tested, documented star schema with dbt**, analysed in Python, and presented in a Power BI dashboard.

**Main question:** *How do late deliveries affect customer satisfaction and loyalty, and who is responsible for them: sellers or carriers?*

---

## Key findings (so far)

- **6.8% of delivered orders arrive late**, and they score **2.27 / 5** on average vs **4.29** for on-time orders.
- **Only 3.1% of customers ever place a second order**, so retention is a major weakness.
- **72% of late deliveries happen after the seller shipped on time** (carrier / delivery-estimate side); 28% start with sellers missing their shipping deadline.
- When a seller ships late, the order is **about 4x more likely to arrive late** (20.8% vs 5.4%).

*Full analysis and recommendations: in progress.*

---

## Architecture

```mermaid
flowchart LR
    A[Kaggle CSV files] -->|Python load script| B[(DuckDB<br/>raw schema)]
    B -->|dbt staging<br/>clean + test| C[Staging views]
    C -->|dbt marts<br/>star schema| D[Facts & dimensions]
    D --> E[Python analysis]
    D --> F[Power BI dashboard]
```

### dbt lineage

![dbt lineage graph](docs/images/lineage_graph.png)

---

## Data model (star schema)

| Table | Type | Grain |
|---|---|---|
| `fct_orders` | Fact | One row per order: value, payments, delivery performance, late cause, review |
| `fct_order_items` | Fact | One row per item sold: price, freight, product, seller |
| `dim_customers` | Dimension | One row per real person: location, order history, repeat flag |
| `dim_products` | Dimension | One row per product: English category (from a seed), size, weight |
| `dim_sellers` | Dimension | One row per seller: location, sales, late-shipping rate |
| `dim_date` | Dimension | One row per day (2016–2018) |

**Quality:** 80 automated checks, including generic tests (unique, not null, relationships, accepted values) and custom reconciliation tests proving that totals match across every layer.
Data issues found and how they were handled: [docs/data_quality.md](docs/data_quality.md).

---

## Tech stack

Python · DuckDB · dbt Core (dbt-duckdb, dbt_utils) · SQL · Git & GitHub · Power BI *(coming)* · Google BigQuery *(coming)*

---

## Project structure

```
olist-data-platform/
├── scripts/            # Python: load raw CSVs into DuckDB, build the seed file
├── olist_dbt/          # dbt project
│   ├── models/
│   │   ├── staging/    # one cleaned model per source table
│   │   └── marts/      # star schema: facts and dimensions
│   ├── seeds/          # category translation (PT -> EN)
│   ├── macros/         # reusable SQL (days_between)
│   └── tests/          # custom reconciliation and business-rule tests
├── docs/               # data quality notes, findings, learning notes, images
└── requirements.txt
```

---

## How to run it

**1. Clone and install**
```bash
git clone https://github.com/YOUR-USERNAME/olist-data-platform.git
cd olist-data-platform
python -m venv .venv
.venv\Scripts\Activate.ps1        # Windows (PowerShell)
# source .venv/bin/activate       # Mac / Linux
pip install -r requirements.txt
```

**2. Get the data**
Download the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle and put the CSV files in `data/raw/`.

**3. Load the raw data**
```bash
python scripts/load_raw.py
```

**4. Build and test the models**
```bash
cd olist_dbt
dbt deps
dbt build
```

**5. Browse the documentation**
```bash
dbt docs generate
dbt docs serve
```

---

## Data source

Olist Brazilian E-commerce public dataset (Kaggle), released by Olist under CC BY-NC-SA 4.0. Used here for non-commercial, educational purposes.

## Author

Manish Adhikari