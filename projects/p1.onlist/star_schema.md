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

[Insert fact and dimension column mapping tables]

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
