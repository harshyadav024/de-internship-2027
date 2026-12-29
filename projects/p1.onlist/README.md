# Olist Brazilian E-Commerce Analysis & Data Warehouse

A PostgreSQL project exploring the Olist Brazilian E-Commerce dataset through relational SQL analysis and dimensional data modelling.

The project covers data cleaning, analytical queries, database relationships, fact and dimension tables, data reconciliation, and data-quality validation.

## 1. Project Overview

Olist is a Brazilian online marketplace. This project uses its public e-commerce dataset to answer practical business questions and practise SQL and data engineering concepts.

**Main objectives:**
- Understand and query a multi-table relational dataset.
- Analyse revenue, orders, customers, sellers, payments, and delivery performance.
- Practise joins, aggregations, subqueries, and window functions.
- Identify and handle duplicate records.
- Build a dimensional data warehouse using a star schema.
- Validate warehouse data through reconciliation and data-quality checks.

## 2. Dataset

- **Dataset:** Brazilian E-Commerce Public Dataset by Olist
- **Source:** [Kaggle – Olist Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Database:** PostgreSQL
- **SQL Client:** DBeaver

The dataset contains nine CSV files corresponding to the source tables below.

## 3. Source Database Tables

| Table | Purpose |
|---|---|
| `customers` | Customer information |
| `geolocation` | ZIP-code location information |
| `order_items` | Products included in each order |
| `order_payments` | Payment details |
| `order_reviews` | Customer reviews |
| `orders` | Order and delivery information |
| `products` | Product attributes |
| `sellers` | Seller information |
| `category_translation` | Portuguese-to-English category names |

### Important relationships

- `customers.customer_id` → `orders.customer_id`
- `orders.order_id` → `order_items.order_id`
- `orders.order_id` → `order_payments.order_id`
- `orders.order_id` → `order_reviews.order_id`
- `products.product_id` → `order_items.product_id`
- `sellers.seller_id` → `order_items.seller_id`
- `products.product_category_name` → `category_translation.product_category_name`

## 4. SQL Analysis

The relational database is used to answer business questions such as:

1. Top product categories by revenue.
2. Monthly order trends.
3. Average delivery time.
4. Late-delivery percentage.
5. Payment-type distribution.
6. Repeat-customer percentage.
7. Top sellers by revenue.
8. Review-score distribution.
9. Cancelled-order percentage.
10. Average order basket value.
11. Seller revenue ranking within each state.
12. Top three products per category.
13. Latest review per order.
14. Monthly revenue and month-over-month growth.
15. Three-month moving average of orders.
16. Running revenue total per seller.
17. Customers whose second order occurred within 30 days of their first.

## 5. Data Cleaning and Duplicate Handling

During warehouse preparation, duplicate records were identified in the source `order_items` table.

### Duplicate investigation

| Metric | Records |
|---|---:|
| Raw rows | 225,300 |
| Distinct order-item combinations | 112,650 |
| Duplicate rows beyond distinct combinations | 112,650 |

The natural key for an order item is `(order_id, order_item_id)`.

### Creating a clean source view

A clean view was created using `SELECT DISTINCT`:

```sql
CREATE OR REPLACE VIEW public.v_order_items_clean AS
SELECT DISTINCT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    price,
    freight_value
FROM public.order_items;
```

This view provides deduplicated order-item records for loading into the warehouse.

## 6. Data Warehouse Design

A separate PostgreSQL schema named `dw` was created for the dimensional model.

The warehouse follows a **Star Schema** design.

### What is a Star Schema?

A star schema is a data warehouse modelling approach in which a central fact table connects to multiple dimension tables.

- **Fact table:** Stores measurable business events and numeric values.
- **Dimension tables:** Store descriptive information used to analyse facts.

### Warehouse tables

**Dimension tables**

| Table | Purpose |
|---|---|
| `dw.dim_customer` | Customer details |
| `dw.dim_product` | Product and category details |
| `dw.dim_seller` | Seller details |
| `dw.dim_date` | Calendar attributes |

**Fact table**

| Table | Purpose |
|---|---|
| `dw.fact_order_items` | Stores order-item transactions and measures |

### Fact table grain

The grain of `dw.fact_order_items` is:

**One row per order item (`order_id`, `order_item_id`).**

Important measures include:
- `price`
- `freight_value`

The fact table connects to customer, product, seller, and date dimensions using their respective keys.

### Surrogate keys

Dimension tables use generated surrogate keys such as:
- `customer_key`
- `product_key`
- `seller_key`
- `date_key`

These provide warehouse-specific identifiers instead of relying only on source-system IDs.

### Seller dimension and SCD Type 2 preparation

The seller dimension includes:
- `start_date`
- `end_date`
- `is_current`

These columns provide the structure needed to support Slowly Changing Dimension Type 2 (SCD Type 2), which preserves historical versions of dimension records.

Historical versioning has not yet been fully implemented.

## 7. Data Loading and Reconciliation

Data was loaded from source tables into the warehouse dimensions and fact table.

Duplicate loading was handled using PostgreSQL's `ON CONFLICT` clause.

Example:

```sql
ON CONFLICT (order_id, order_item_id)
DO NOTHING;
```

This prevents an already-loaded order item from being inserted again.

### Reconciliation

Reconciliation was performed to compare source order-item records with the warehouse fact table.

The comparison included:
- Matching order-item records.
- Total item price.
- Total freight value.
- Row-level price differences.
- Row-level freight differences.

For the 112,650 matched records, the rounded totals were:

| Metric | Source | Warehouse |
|---|---:|---:|
| Item price | 13,591,643.70 | 13,591,643.70 |
| Freight value | 2,251,909.54 | 2,251,909.54 |

**Difference: 0.00** for both measures.

The comparison used values rounded to two decimal places to avoid floating-point precision differences.

## 8. Data Quality Checks

The following checks were performed on the warehouse fact table.

| Check | Result |
|---|---:|
| Missing dimension foreign keys | 0 |
| Duplicate fact records | 0 |
| Negative price or freight values | 0 |
| NULL important fact columns | 0 |
| Invalid dimension references | 0 |

All five checks returned zero problematic records.

These checks validate the tested conditions; additional checks may be required before treating the warehouse as production-ready.

## 9. SQL Concepts Learned

### SQL fundamentals
- `SELECT`, `WHERE`, `ORDER BY`
- `GROUP BY` and `HAVING`
- Aggregate functions
- `JOIN` and `LEFT JOIN`
- Subqueries
- `CASE`

### Intermediate SQL
- Window functions: `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`
- `LAG()` and `LEAD()`
- Running totals and moving averages
- Date/time functions: `DATE_TRUNC()`, `EXTRACT()`, `INTERVAL`
- Duplicate detection and de-duplication
- `ON CONFLICT` for handling duplicate inserts

### Data Engineering concepts
- OLTP vs OLAP
- Data warehouse fundamentals
- Star schema
- Fact tables and dimension tables
- Fact table grain
- Natural keys vs surrogate keys
- Dimension loading and fact loading
- Data reconciliation
- Data quality checks
- Slowly Changing Dimensions (SCD Type 2)
- PostgreSQL schemas and views

## 10. Project Structure

```text
p1.onlist/
├── README.md
├── sql/
│   └── olist/
│       ├── schema.sql
│       ├── analytical_queries.sql
│       └── cleaning.sql
└── projects/
    └── data_warehouse/
        ├── dimensional_schema.sql
        ├── fact_table.sql
        ├── dw.sql. (inserting data in tables)
        └── reconcile.sql (data quality checks)
```

### File descriptions

| File | Description |
|---|---|
| `README.md` | Project documentation |
| `schema.sql` | Source database table definitions |
| `analytical_queries.sql` | Business analysis SQL queries |
| `cleaning.sql` | Data cleaning and duplicate handling |
| `dimensions.sql` | Warehouse dimension table definitions |
| `fact_table.sql` | Warehouse fact table definition |
| `dw.sql` | Dimension and fact table loading queries |
| `reconcile.sql` | Reconciliation and data quality validation |

## 11. Future Improvements

- Complete and document a monthly revenue materialized view.
- Make the warehouse loading process repeatable.
- Implement and test SCD Type 2 historical updates.
- Add an ER diagram for the warehouse.
- Add indexes where query performance justifies them.
- Use `EXPLAIN ANALYZE` to study query performance.
- Automate the pipeline using Python.
- Explore workflow orchestration tools such as Apache Airflow.

## 12. References

- [Olist Brazilian E-Commerce Dataset – Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- [PostgreSQL Documentation – Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)
- [PostgreSQL Documentation – COPY](https://www.postgresql.org/docs/current/sql-copy.html)
- [PostgreSQL Documentation – Date/Time Functions](https://www.postgresql.org/docs/current/functions-datetime.html)

---

**Project status:** Relational SQL analysis and initial dimensional warehouse development completed. Fact-table reconciliation and five data-quality checks have passed. Further work includes the monthly revenue view, repeatable loading, historical dimension handling, and performance optimisation.
