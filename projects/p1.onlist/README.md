# Olist Brazilian E-Commerce Analysis

A PostgreSQL project exploring the Olist Brazilian E-Commerce dataset.
The project uses relational tables and SQL queries to analyse sales,
customers, sellers, payments, product categories, reviews, and delivery
performance.

## Project overview

Olist is a Brazilian online marketplace. This project uses its public
e-commerce dataset to answer practical business questions with
PostgreSQL.

**Main goals** - Understand and query a multi-table relational
dataset. - Analyse revenue, order trends, payment methods, and delivery
performance. - Practise joins, aggregation, subqueries, window
functions, date/time functions, and de-duplication. - Build a foundation
for a later data-warehouse model.

## Dataset

-   **Name:** Brazilian E-Commerce Public Dataset by Olist
-   **Source:** [Kaggle -- Olist Brazilian
    E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
-   **Database:** PostgreSQL
-   **SQL client:** DBeaver

Download the dataset from Kaggle. The project uses nine CSV files
corresponding to the nine tables below.

## Database tables

  ----------------------------------------------------------------------------------
  Table                    Purpose                 Important columns
  ------------------------ ----------------------- ---------------------------------
  `customers`              Customer information    `customer_id`,
                                                   `customer_unique_id`,
                                                   `customer_city`, `customer_state`

  `geolocation`            ZIP-code location       `geolocation_zip_code_prefix`,
                           information             `geolocation_lat`,
                                                   `geolocation_lng`

  `order_items`            Products included in    `order_id`, `order_item_id`,
                           each order              `product_id`, `seller_id`,
                                                   `price`, `freight_value`

  `order_payments`         Payment details for     `order_id`, `payment_sequential`,
                           orders                  `payment_type`, `payment_value`

  `order_reviews`          Customer reviews        `review_id`, `order_id`,
                                                   `review_score`,
                                                   `review_creation_date`

  `orders`                 Order and delivery      `order_id`, `customer_id`,
                           information             `order_status`,
                                                   `order_purchase_timestamp`

  `products`               Product attributes      `product_id`,
                                                   `product_category_name`,
                                                   dimensions and weight

  `sellers`                Seller information      `seller_id`, `seller_city`,
                                                   `seller_state`

  `category_translation`   Portuguese-to-English   `product_category_name`,
                           category names          `product_category_name_english`
  ----------------------------------------------------------------------------------

## Relationships

The main relationships used in the analytical queries are:

-   `customers.customer_id` → `orders.customer_id`
-   `orders.order_id` → `order_items.order_id`
-   `orders.order_id` → `order_payments.order_id`
-   `orders.order_id` → `order_reviews.order_id`
-   `products.product_id` → `order_items.product_id`
-   `sellers.seller_id` → `order_items.seller_id`
-   `products.product_category_name` →
    `category_translation.product_category_name`

`geolocation` is matched using ZIP-code prefixes. It is not a simple
one-row-per-ZIP lookup: the source contains repeated ZIP-code prefixes
and duplicate-looking location records.

### Grain and key notes

-   `orders`: one row per order.
-   `order_items`: one row per item within an order. The natural key is
    typically (`order_id`, `order_item_id`).
-   `order_payments`: one row per payment sequence within an order. The
    natural key is typically (`order_id`, `payment_sequential`).
-   `order_reviews`: an order can have more than one review record in
    the source, so do not assume `order_id` is unique here.
-   `geolocation`: multiple records can exist for a ZIP-code prefix.

The SQL pasted for this project defines the table columns. Before
treating the database as a production-quality relational model, add and
validate primary keys, foreign keys, `NOT NULL`, `UNIQUE`, and `CHECK`
constraints where the source data supports them. Do not add a uniqueness
constraint to `order_reviews.order_id` or
`geolocation.geolocation_zip_code_prefix` without first changing the
data model.

## Project structure

A suggested repository layout:

``` text
p1_olist/
├── README.md
├── schema.sql
├── load.sql
├── er_diagram.png
└── queries/
    └── olist_analysis.sql
```

Keep the table-creation statements in `schema.sql` and the analytical
`SELECT` statements in a separate file such as
`queries/olist_analysis.sql`. Put CSV import commands in `load.sql` if
you create a repeatable loading script.

## Setup and execution

### 1. Create a PostgreSQL database

Create a database in PostgreSQL, for example:

``` sql
CREATE DATABASE olist;
```

Connect DBeaver to that database and open a SQL editor.

### 2. Create the tables

Run the `CREATE TABLE` statements for all nine tables from `schema.sql`.

If you are using a dedicated schema, create it first and set the search
path:

``` sql
CREATE SCHEMA IF NOT EXISTS oltp;
SET search_path TO oltp;
```

Use the same schema consistently in the table-creation, loading, and
analysis scripts.

### 3. Load the CSV files

Import each matching Kaggle CSV into its table. In DBeaver, you can use
the table's **Import Data** option and select the corresponding CSV
file.

Alternatively, PostgreSQL's `\copy` command can load a local CSV when
using `psql`. Example:

``` sql
\copy customers FROM '/absolute/path/olist_customers_dataset.csv' WITH (FORMAT csv, HEADER true);
```

Repeat for the other eight CSV files, changing the table and file names.
The path must be replaced with the actual path on your computer. `\copy`
is a `psql` command, not a normal SQL statement to run in every DBeaver
SQL editor.

Load parent tables before dependent tables if you have already added
foreign-key constraints. If you load into unconstrained staging tables
first, validate the relationships before adding constraints.

### 4. Run the analysis queries

Run the queries from `queries/olist_analysis.sql` after the data has
been imported.

The supplied SQL includes queries for: - Top product categories by
revenue - Orders per month - Average delivery time - Late-delivery
percentage - Payment-type distribution - Repeat-customer percentage -
Top sellers by revenue - Review-score distribution - Cancelled-order
percentage - Average order basket value - Seller revenue ranking within
each state - Top three products per category - Latest review per order -
Monthly revenue and month-over-month growth - Three-month moving average
of orders - Running revenue total per seller - Customers whose second
order occurred within 30 days of their first - Orders by weekday and
delivery-time buckets - Customers with no recent orders - Duplicate
geolocation checks and de-duplication

## Data cleaning and validation

The source data needs checks before it is used for analysis.

1.  **Geolocation duplicates:** inspect repeated records using all
    location columns. Decide and document whether exact duplicate rows
    should be removed. Do not collapse different coordinates just
    because they share a ZIP-code prefix.
2.  **Order reviews:** inspect multiple review records for the same
    order. For queries requiring one review per order, define a rule
    such as keeping the latest review.
3.  **Timestamps:** confirm date columns are stored as `TIMESTAMP`. When
    importing CSVs, convert empty strings to `NULL` rather than
    attempting to cast an empty string to a timestamp.
4.  **Foreign keys:** check for orphaned customer, order, product, and
    seller IDs before enforcing foreign-key constraints.
5.  **Row counts:** record the number of rows loaded into each table and
    compare them with the source CSV row counts.

Useful validation queries:

``` sql
-- Row count for each table
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;
```

``` sql
-- Orders whose customer_id does not exist in customers
SELECT o.customer_id
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
```

Record actual row counts and validation outcomes here after running the
project. No row counts or query-result values are claimed in this README
because they were not included with the supplied SQL.

## SQL concepts practised

-   `JOIN` and `LEFT JOIN`
-   `GROUP BY`, aggregate functions, and `HAVING`
-   Subqueries
-   `CASE`
-   Date/time functions such as `DATE_TRUNC`, `EXTRACT`, and `INTERVAL`
-   Window functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, and `LAG`
-   Running totals and moving averages
-   Anti-joins
-   Duplicate detection and de-duplication

## Current scope and next steps

The supplied SQL covers the nine source tables and analytical queries.
The following are useful next milestones for a fuller data-engineering
portfolio project:

-   Add and test relational constraints in `schema.sql`.
-   Make the CSV load process repeatable in `load.sql`.
-   Save an ER diagram with table relationships and cardinalities.
-   Document the cleaning rules and actual row counts.
-   Build a dimensional model in a separate `dw` schema, including a
    fact table at a clearly stated grain and customer, product, seller,
    and date dimensions.
-   Add reconciliation checks between the source tables and the
    warehouse.
-   Use `EXPLAIN ANALYZE` to compare query performance before and after
    adding justified indexes.

## References

-   [Olist Brazilian E-Commerce dataset --
    Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
-   [PostgreSQL --
    Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)
-   [PostgreSQL --
    COPY](https://www.postgresql.org/docs/current/sql-copy.html)
-   [PostgreSQL -- Date/Time
    Functions](https://www.postgresql.org/docs/current/functions-datetime.html)

------------------------------------------------------------------------

**Project status:** Initial relational tables and analytical SQL queries
are supplied. Update this README as the schema constraints, CSV loading
process, ER diagram, and validation results are completed.
