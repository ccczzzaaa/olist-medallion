# Olist E-Commerce Analytics Pipeline

### Medallion Architecture · MySQL · Looker Studio · SQL

> End-to-end data engineering and analytics project built on the Olist Brazilian E-Commerce Public Dataset (Kaggle). Raw CSV data is ingested, cleaned, and aggregated across three structured layers — Bronze, Silver, and Gold — then visualized in an interactive Looker Studio dashboard.

---

## Live Dashboard

🔗 [View the Looker Studio Dashboard](https://datastudio.google.com/reporting/9b3bb30b-a994-4170-a9c2-6e6fa9973c0e) ← replace with your link

---

## Project Overview

| Item          | Detail                              |
| ------------- | ----------------------------------- |
| Dataset       | Olist Brazilian E-Commerce (Kaggle) |
| Records       | 1.6M+ rows across 9 source files    |
| Architecture  | Medallion (Bronze → Silver → Gold)  |
| Database      | MySQL 8.0                           |
| Visualization | Google Looker Studio                |
| Time Period   | September 2016 – August 2018        |

---

## Architecture

```
Source CSVs (9 files)
       ↓
┌─────────────────────────────────┐
│  BRONZE  (olist_bronze)         │
│  Raw ingestion — no transforms  │
│  9 tables · 1.6M rows           │
└─────────────────────────────────┘
       ↓
┌─────────────────────────────────┐
│  SILVER  (olist_silver)         │
│  Cleaned · Typed · Joined       │
│  7 tables · 612K rows           │
│  · Cast VARCHAR → DATETIME      │
│  · Cast VARCHAR → DECIMAL       │
│  · Flagged late deliveries      │
│  · Translated PT → EN categories│
│  · Joined geolocation data      │
└─────────────────────────────────┘
       ↓
┌─────────────────────────────────┐
│  GOLD  (olist_gold)             │
│  Business-ready aggregates      │
│  6 tables · 98K rows            │
│  · Monthly revenue trends       │
│  · Category sales analysis      │
│  · Seller performance KPIs      │
│  · Delivery performance by state│
│  · Customer RFM segmentation    │
│  · Payment method summary       │
└─────────────────────────────────┘
       ↓
  Looker Studio Dashboard
```

---

## Dataset — Source Files

| File                                  | Rows      | Description          |
| ------------------------------------- | --------- | -------------------- |
| olist_orders_dataset.csv              | 99,441    | Core orders table    |
| olist_order_items_dataset.csv         | 112,650   | Line items per order |
| olist_order_payments_dataset.csv      | 103,886   | Payment details      |
| olist_order_reviews_dataset.csv       | 99,223    | Customer reviews     |
| olist_customers_dataset.csv           | 99,441    | Customer info        |
| olist_sellers_dataset.csv             | 3,095     | Seller info          |
| olist_products_dataset.csv            | 32,951    | Product attributes   |
| olist_geolocation_dataset.csv         | 1,000,163 | Zip code coordinates |
| product_category_name_translation.csv | 71        | PT → EN translation  |

---

## Layer Details

### Bronze — Raw Ingestion

- All 9 CSV files loaded as-is into `olist_bronze` schema
- All columns stored as `VARCHAR` or `TEXT` — no type casting
- Preserves original data integrity for audit trail
- Handled UTF-8 encoding for Portuguese special characters

### Silver — Cleaned & Transformed

- Cast timestamps from `VARCHAR` → `DATETIME` using `STR_TO_DATE()`
- Cast price and freight columns to `DECIMAL(10,2)`
- Computed `delivery_days` and `estimated_delivery_days`
- Flagged late deliveries: `is_late = 1` where actual > estimated delivery date
- Computed `days_late` for late orders
- Joined geolocation using AVG lat/lng per zip code prefix
- Translated Portuguese category names to English using `TRIM()` + `REPLACE()` to remove `\r` artifacts
- Applied `NULLIF()` to handle empty string timestamps

### Gold — Business Aggregates

| Table                | Description                                              | Rows   |
| -------------------- | -------------------------------------------------------- | ------ |
| monthly_revenue      | Revenue, orders, AOV by month                            | 24     |
| category_sales       | Revenue, units, avg price by category                    | 72     |
| seller_performance   | Revenue, review score, on-time rate per seller           | 2,970  |
| delivery_performance | Avg delivery days, late rate by state                    | 27     |
| customer_rfm         | Recency, frequency, monetary + RFM segment per customer  | 95,452 |
| payment_summary      | Transaction count, revenue, installments by payment type | 5      |

---

## Dashboard — Key Insights

**Revenue**

- Total GMV: R$15,841,412.75 across 98,660 orders
- Revenue grew 20x from Sep 2016 to Nov 2017
- Clear Black Friday spike in November 2017 (~R$1.2M in a single month)

**Product Categories**

- Health & Beauty is the top category at R$1.4M+
- Top 3 categories account for ~40% of total revenue

**Delivery Performance**

- Average late delivery rate: 10.44% nationally
- Northeastern states (MA, PI, CE) face up to 23.93% late delivery rates
- São Paulo region maintains ~2.88% late delivery rate

**Customer Segmentation (RFM)**

- 36,635 Loyal customers identified — strong repeat buyer base
- 25,613 At-risk customers — key re-engagement opportunity
- Only 1,531 Champions — high-value customers need retention focus

**Sellers**

- Top seller generated R$247,007 across 1,124 orders
- Most top sellers concentrated in São Paulo (SP)
- Average review score: 4.1 / 5.0

---

## SQL File Structure

```
olist-medallion/
├── data/
│   ├── (9 source CSVs)
│   └── gold/
│       └── (6 exported Gold CSVs)
├── sql/
│   ├── 01_bronze/
│   │   ├── 01_create_bronze_tables.sql
│   │   ├── 02_load_bronze_data.sql
│   │   └── 03_validate_bronze.sql
│   ├── 02_silver/
│   │   ├── 01_create_silver_tables.sql
│   │   └── 02_insert_silver_data.sql
│   └── 03_gold/
│       ├── 01_create_gold_tables.sql
│       └── 02_insert_gold_data.sql
└── README.md
```

---

## Data Quality Notes

- Empty string timestamps in `orders_raw` handled with `NULLIF()` before `STR_TO_DATE()`
- `SET SESSION sql_mode = ''` applied to handle zero-date edge cases
- Portuguese special characters (ã, é, ç) loaded with `CHARACTER SET utf8mb4`
- Windows-style `\r` line endings removed from category translation table
- Geolocation coordinates truncated to `DECIMAL(18,6)` — sufficient for mapping
- One corrupted timestamp in `order_reviews_raw` stored as NULL

---

## Tools & Technologies

| Tool                 | Purpose                                       |
| -------------------- | --------------------------------------------- |
| MySQL 8.0            | Database engine for all 3 layers              |
| MySQL Workbench      | SQL IDE and CSV import                        |
| Google Sheets        | Gold layer export and Looker Studio connector |
| Google Looker Studio | Interactive dashboard and visualization       |
| Kaggle               | Dataset source                                |
