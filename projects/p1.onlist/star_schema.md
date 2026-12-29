# Olist Star Schema Design

## 1. Objective
Design a dimensional model for analyzing
Olist e-commerce sales.

## 2. Business Process
Product sales / order items.

## 3. Grain
One row in fact_order_items represents
one individual product item within a
particular customer order.

## 4. Fact Table
fact_order_items

Columns:
- order_id
- order_item_id
- customer_key
- product_key
- seller_key
- order_date_key
- price
- freight_value

## 5. Dimension Tables

### dim_customer
- customer_key (PK)
- customer_id
- customer_unique_id
- customer_zip_code_prefix
- customer_city
- customer_state

### dim_product
- product_key (PK)
- product_id
- product_category_name
- product_name_length
- product_description_length
- product_photos_qty
- product_weight_g
- product_length_cm
- product_height_cm
- product_width_cm

### dim_seller
- seller_key (PK)
- seller_id
- seller_zip_code_prefix
- seller_city
- seller_state
- start_date
- end_date
- is_current

### dim_date
- date_key (PK)
- full_date
- day
- month
- month_name
- quarter
- year
- day_name
- is_weekend

## 6. Schema Diagram

<img width="1764" height="716" alt="image" src="https://github.com/user-attachments/assets/15dab3fe-0353-42cd-a617-cc97cebb81ca" />


## 7. Grain Explanation
One row represents one order item.
This allows product-level and seller-level
sales analysis.

## 8. Column Mapping


### 1. fact_order_items

| Target Column | Source Table | Source Column / Transformation |
|---|---|---|
| order_id | order_items | order_id |
| order_item_id | order_items | order_item_id |
| customer_key | customers | Lookup using orders.customer_id |
| product_key | products | Lookup using order_items.product_id |
| seller_key | sellers | Lookup using order_items.seller_id |
| order_date_key | orders | DATE(order_purchase_timestamp), then date_key lookup |
| price | order_items | price |
| freight_value | order_items | freight_value |

### 2. dim_customer

| Target Column | Source Table | Source Column |
|---|---|---|
| customer_key (PK) | Generated | Warehouse-generated |
| customer_id | customers | customer_id |
| customer_unique_id | customers | customer_unique_id |
| customer_zip_code_prefix | customers | customer_zip_code_prefix |
| customer_city | customers | customer_city |
| customer_state | customers | customer_state |

### 3. dim_product

| Target Column | Source Table | Source Column |
|---|---|---|
| product_key (PK) | Generated | Warehouse-generated |
| product_id | products | product_id |
| product_category_name | products | product_category_name |
| product_name_length | products | product_name_length |
| product_description_length | products | product_description_length |
| product_photos_qty | products | product_photos_qty |
| product_weight_g | products | product_weight_g |
| product_length_cm | products | product_length_cm |
| product_height_cm | products | product_height_cm |
| product_width_cm | products | product_width_cm |

### 4. dim_seller

| Target Column | Source Table | Source Column / Transformation |
|---|---|---|
| seller_key (PK) | Generated | Warehouse-generated |
| seller_id | sellers | seller_id |
| seller_zip_code_prefix | sellers | seller_zip_code_prefix |
| seller_city | sellers | seller_city |
| seller_state | sellers | seller_state |
| start_date | Generated | SCD Type 2 effective date |
| end_date | Generated | SCD Type 2 expiry date |
| is_current | Generated | Current-record indicator |

### 5. dim_date

| Target Column | Source Table | Source Column / Transformation |
|---|---|---|
| date_key (PK) | Generated | YYYYMMDD |
| full_date | orders | DATE(order_purchase_timestamp) |
| day | Derived | Day of month |
| month | Derived | Month number |
| month_name | Derived | Month name |
| quarter | Derived | Quarter number |
| year | Derived | Year |
| day_name | Derived | Weekday name |
| is_weekend | Derived | Saturday/Sunday check |

### Design Notes

- Surrogate keys are generated in the data warehouse.
- order_id is a degenerate dimension.
- order_item_id identifies the individual order line.
- fact_order_items has one row per order item.
- dim_date is generated using order_purchase_timestamp.
- SCD Type 2 is selected for seller location changes.
- Fact foreign keys must reference the appropriate dimension versions.


## 9. SCD Decision

Use SCD Type 2 for seller location changes.

Reason:
Historical seller locations should be
preserved for historical reporting.

No implementation in this exercise.

## 10. Design Notes
- order_id is a degenerate dimension.
- Surrogate keys identify dimension records.
- fact_order_items is a transaction fact table.
- dim_date uses the order purchase date.
