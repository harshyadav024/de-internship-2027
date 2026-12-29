
# DAY 17 – DIMENSIONAL MODELLING

**Topic:** Facts, Dimensions and Star Schema  
**Track:** Data Engineering

---

## 1. DATA WAREHOUSE

### Definition

A Data Warehouse is a centralized system that collects, stores and organizes data from different sources for reporting, analysis and decision-making.

### Why do we need a Data Warehouse?

1. To analyse large amounts of historical data.
2. To identify business trends.
3. To generate reports and dashboards.
4. To support better business decisions.
5. To combine data from multiple sources.

**Example:** An e-commerce company wants to analyse monthly revenue, top-selling products and customer purchasing behaviour. A Data Warehouse makes this analysis easier.

### Database vs Data Warehouse

| Database | Data Warehouse |
|---|---|
| Stores operational data | Stores analytical data |
| Used for daily operations | Used for analysis |
| Frequent INSERT, UPDATE, DELETE | Mostly analytical queries |
| Usually focuses on current transactions | Maintains historical data |
| Example: Placing an order | Example: Analysing yearly sales |

**Remember:** A database helps run a business, whereas a Data Warehouse helps analyse a business.

---

## 2. OLTP VS OLAP

### A. OLTP (Online Transaction Processing)

**Definition:** OLTP is a system designed to manage everyday business transactions quickly and reliably.

Examples:
- Placing an order.
- Processing a payment.
- Cancelling an order.
- Updating customer information.

**Characteristics:**

1. Handles frequent transactions.
2. Supports INSERT, UPDATE and DELETE operations.
3. Deals with individual records.
4. Designed for fast transaction processing.
5. Maintains data consistency.

### B. OLAP (Online Analytical Processing)

**Definition:** OLAP is a system designed to analyse large amounts of data to identify patterns, trends and business insights.

Examples:
- Calculating monthly revenue.
- Finding top-selling products.
- Analysing yearly sales.
- Comparing customer performance.

**Characteristics:**

1. Handles complex analytical queries.
2. Mostly performs read operations.
3. Analyses large amounts of data.
4. Supports reporting and decision-making.
5. Often works with historical data.

### OLTP vs OLAP

| Feature | OLTP | OLAP |
|---|---|---|
| Full form | Online Transaction Processing | Online Analytical Processing |
| Purpose | Run business operations | Analyse business data |
| Operations | INSERT, UPDATE, DELETE | Mostly SELECT |
| Data | Operational | Historical and analytical |
| Queries | Usually simple | Often complex |
| Users | Applications, customers | Analysts, managers |
| Example | Placing an order | Analysing monthly revenue |

**Interview point:** OLTP handles day-to-day transactions, whereas OLAP is used to analyse business data and support decision-making.

---

## 3. GRAIN

**Definition:** Grain defines exactly what one row in a fact table represents.

It is one of the most important concepts in dimensional modelling.

### Example

Suppose a customer places an order containing three products.

| Order ID | Product ID | Price |
|---|---|---:|
| O101 | P1 | 500 |
| O101 | P2 | 300 |
| O101 | P3 | 200 |

Here, one order contains three individual items.

Therefore:

**Grain = One row per individual order item.**

If another table contains one row for the entire order, its grain would be one row per order.

### Why is Grain Important?

1. It determines what each row represents.
2. It helps design the fact table correctly.
3. It prevents incorrect calculations and aggregations.
4. It ensures consistency in reporting.
5. It helps determine which measures can be stored.

**Important:** Grain must be decided before designing a fact table.

**Olist Project:** The grain of `fact_order_items` is one row per order item.

---

## 4. FACT TABLES

### Definition

A Fact Table stores measurable business events and contains numerical measures and foreign keys connecting it to dimension tables.

In simple words:

**Fact Table = What happened + How much?**

### Example

An e-commerce company records product purchases.

| Order ID | Product Key | Price | Freight |
|---|---:|---:|---:|
| O101 | 1 | 500 | 50 |
| O101 | 2 | 300 | 30 |
| O102 | 3 | 700 | 70 |

Here:
- Price and freight are measures.
- Product Key is a foreign key.
- Order ID identifies the original order.

### Types of Fact Tables

#### A. Transaction Fact Table

Stores individual business events at a specific level of detail.

Examples:
- Individual product purchases.
- Bank transactions.
- Individual sales.

Each row represents one transaction or event.

#### B. Periodic Snapshot Fact Table

Stores the state of a business process at regular intervals.

Example: Daily inventory.

| Date | Product | Stock |
|---|---|---:|
| 27 Dec | P1 | 100 |
| 28 Dec | P1 | 85 |
| 29 Dec | P1 | 70 |

It helps analyse how inventory changes over time.

### Measures

Measures are numerical values stored in fact tables that can be analysed using mathematical operations.

Examples:
- Revenue
- Quantity
- Price
- Freight Value
- Discount

Common aggregations include SUM, AVG, COUNT, MIN and MAX.

---

## 5. DIMENSION TABLES

### Definition

A Dimension Table stores descriptive information about business entities and provides context for analysing facts.

In simple words:

**Dimension Table = Who, What, Where and When?**

### Examples in an E-commerce Company

#### A. Customer Dimension (dim_customer)

Stores customer information.

Attributes:
- Customer ID
- Customer City
- Customer State
- Customer Unique ID

Used to analyse customer behaviour and geographical sales.

#### B. Product Dimension (dim_product)

Stores product information.

Attributes:
- Product ID
- Product Category
- Product Weight
- Product Length
- Product Height

Used to analyse product performance and category-wise revenue.

#### C. Seller Dimension (dim_seller)

Stores seller information.

Attributes:
- Seller ID
- Seller City
- Seller State

Used to analyse seller performance and geographical distribution.

#### D. Date Dimension (dim_date)

Stores calendar-related information.

Attributes:
- Date
- Day
- Month
- Quarter
- Year
- Weekday

Used to analyse daily, monthly, quarterly and yearly performance.

### Fact Table vs Dimension Table

| Fact Table | Dimension Table |
|---|---|
| Stores business events | Stores descriptive information |
| Contains measures | Contains attributes |
| Contains foreign keys | Contains primary keys |
| Usually has many rows | Usually has fewer rows |
| Example: fact_order_items | Example: dim_customer |

**Remember:** Facts contain measurements, whereas dimensions provide context for those measurements.

---

## 6. SURROGATE KEYS

### Definition

A Surrogate Key is an artificial key generated specifically for a Data Warehouse to uniquely identify a record in a dimension table.

There are two important types of keys:

### A. Natural Key

A key that already exists in the original source system.

Example: `customer_id = C101`

### B. Surrogate Key

A new key generated by the Data Warehouse.

Example: `customer_key = 1`

### Example

| Customer Key | Customer ID | City |
|---:|---|---|
| 1 | C101 | Delhi |
| 2 | C102 | Jaipur |
| 3 | C103 | Mumbai |

Here:
- Customer Key is the Surrogate Key.
- Customer ID is the Natural Key.

### Why do we use Surrogate Keys?

1. They separate warehouse identifiers from source-system identifiers.
2. They help manage historical changes.
3. They provide unique identifiers for dimension records.
4. They help integrate data from different source systems.
5. They make it easier to maintain multiple versions of a dimension record.

**Interview point:** Surrogate keys are generally generated in dimension tables and referenced by fact tables through foreign keys.

---

## 7. STAR SCHEMA VS SNOWFLAKE SCHEMA

These are two common ways of organizing tables in a Data Warehouse.

### A. Star Schema

**Definition:** A Star Schema is a dimensional modelling structure in which one central fact table is directly connected to multiple dimension tables.

Structure:
- One central fact table.
- Multiple surrounding dimension tables.
- Dimensions connect directly to the fact table.

Example:

An Olist Star Schema contains:
- fact_order_items
- dim_customer
- dim_product
- dim_seller
- dim_date

**Advantages:**

1. Simple structure.
2. Easy to understand.
3. Requires fewer joins.
4. Queries are generally simpler.
5. Suitable for reporting and dashboards.

### B. Snowflake Schema

**Definition:** A Snowflake Schema is a dimensional modelling structure in which dimension tables are further divided into smaller related tables through normalization.

Example:

Instead of storing product category information directly in `dim_product`, we create a separate `dim_category` table.

**Advantages:**

1. Reduces duplicated descriptive data.
2. Provides a more normalized structure.
3. Can simplify the maintenance of shared attributes.

**Disadvantages:**

1. Requires more joins.
2. More complex structure.
3. Queries can become more complicated.

### Star Schema vs Snowflake Schema

| Feature | Star Schema | Snowflake Schema |
|---|---|---|
| Structure | Simple | More complex |
| Normalization | Less | More |
| Number of tables | Usually fewer | Usually more |
| Joins | Fewer | More |
| Query complexity | Lower | Higher |

**Olist Project:** Star Schema is a suitable starting point because it is simple and easy to understand and analyse.

---

## 8. SLOWLY CHANGING DIMENSIONS (SCD)

### Definition

Slowly Changing Dimensions are techniques used in Data Warehousing to manage changes in dimension table attributes over time.

Example:

A seller originally belongs to Delhi but later moves to Mumbai.

How should we handle this change?

There are three important SCD types.

### A. SCD Type 1 – Overwrite

Old information is replaced with new information.

Before:

| Seller ID | City |
|---|---|
| S101 | Delhi |

After:

| Seller ID | City |
|---|---|
| S101 | Mumbai |

- Old information is lost.
- No historical record is maintained.

**Use:** When historical changes are not important or incorrect data needs correction.

### B. SCD Type 2 – New Record

Instead of replacing old information, a new record is created.

Before:

| Seller Key | Seller ID | City | Current |
|---:|---|---|---|
| 1 | S101 | Delhi | Yes |

After:

| Seller Key | Seller ID | City | Current |
|---:|---|---|---|
| 1 | S101 | Delhi | No |
| 2 | S101 | Mumbai | Yes |

- Old information is preserved.
- A new surrogate key is generated.
- Historical versions can be maintained.
- Effective start and end dates can be stored.

**Use:** When historical information needs to be preserved.

### C. SCD Type 3 – Previous Value

Stores the current value and a limited previous value in the same record.

Example:

| Seller ID | Current City | Previous City |
|---|---|---|
| S101 | Mumbai | Delhi |

- Stores limited historical information.
- Does not maintain complete historical versions.

**Use:** When only the previous value is required.

### Comparison

| Type | Method | History |
|---|---|---|
| Type 1 | Overwrite | Not preserved |
| Type 2 | Create a new record | Full version history |
| Type 3 | Store previous value | Limited history |

**Olist Project Decision:** Use SCD Type 2 for the seller dimension if historical seller locations need to be maintained.

---

## 9. DEGENERATE DIMENSIONS

### Definition

A Degenerate Dimension is a business identifier stored directly in the fact table without creating a separate dimension table for it.

Example: Order ID.

In an order items fact table, `order_id` can be stored directly in the fact table.

Other examples:
- Invoice Number
- Transaction Number
- Ticket Number

**Why do we use it?**

Because some business identifiers are useful for identifying and grouping transactions but do not require a separate dimension table containing descriptive attributes.

**Remember:** A degenerate dimension has no separate dimension table.

---

## 10. DATE DIMENSION

### Definition

A Date Dimension is a special dimension table that stores calendar-related information and allows time-based analysis.

Example:

| Date Key | Full Date | Month | Quarter | Year |
|---:|---|---:|---:|---:|
| 20261227 | 27-12-2026 | 12 | 4 | 2026 |
| 20261228 | 28-12-2026 | 12 | 4 | 2026 |
| 20270101 | 01-01-2027 | 1 | 1 | 2027 |

### Common Attributes

1. Date Key
2. Full Date
3. Day
4. Month
5. Quarter
6. Year
7. Weekday
8. Weekend Indicator

### Why is a Date Dimension Important?

1. Makes time-based analysis easier.
2. Supports monthly and yearly reporting.
3. Helps compare business performance over time.
4. Provides consistent calendar information.
5. Supports trend analysis.

**Olist Example:** We can analyse monthly revenue, quarterly sales and yearly order trends using the Date Dimension.

---

## 11. QUICK REVISION

| Concept | Meaning |
|---|---|
| Data Warehouse | Centralized analytical data storage |
| OLTP | Handles daily business transactions |
| OLAP | Analyses business data |
| Grain | Meaning of one row |
| Fact Table | Stores business events and measures |
| Dimension Table | Stores descriptive attributes |
| Surrogate Key | Artificial warehouse-generated key |
| Natural Key | Original business identifier |
| Star Schema | Fact table connected directly to dimensions |
| Snowflake Schema | Normalized dimension structure |
| SCD Type 1 | Overwrites old information |
| SCD Type 2 | Creates a new historical version |
| SCD Type 3 | Stores limited previous information |
| Degenerate Dimension | Identifier stored in fact table |
| Date Dimension | Stores calendar information |

---

## 12. IMPORTANT INTERVIEW QUESTIONS

1. What is a Data Warehouse?
2. Explain OLTP vs OLAP with an example.
3. What is grain in dimensional modelling?
4. Why should grain be decided before designing a fact table?
5. What is the difference between a fact table and dimension table?
6. What are transaction fact tables and periodic snapshot fact tables?
7. What is a surrogate key? Why do we need it?
8. Explain Star Schema and Snowflake Schema.
9. What are Slowly Changing Dimensions?
10. Explain SCD Types 1, 2 and 3.
11. What is a degenerate dimension?
12. What is the purpose of a Date Dimension?

---

## KEY TAKEAWAYS

1. OLTP is used for daily operations, whereas OLAP is used for analysis.
2. Grain defines exactly what one row in a fact table represents.
3. Fact tables store measurable business events.
4. Dimension tables store descriptive information.
5. Surrogate keys uniquely identify warehouse dimension records.
6. Star Schema is simpler than Snowflake Schema.
7. SCD Type 2 preserves historical changes by creating new records.
8. Degenerate dimensions are stored directly in fact tables.
9. Date dimensions support time-based analysis.

**Most important concept for today's Olist project:**

The grain of `fact_order_items` is ONE ROW PER ORDER ITEM.

All fact and dimension tables must be designed according to this grain.
