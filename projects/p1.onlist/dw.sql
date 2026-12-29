---putting values in tables

INSERT INTO dw.dim_customer (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)

SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state

FROM public.customers

ON CONFLICT (customer_id)
DO NOTHING;






INSERT INTO dw.dim_product (
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)

SELECT
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm

FROM public.products;






INSERT INTO dw.dim_seller (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state,
    start_date,
    end_date,
    is_current
)

SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state,
    NULL,
    NULL,
    TRUE

FROM public.sellers;






----making dim_date 

INSERT INTO dw.dim_date (
    date_key,
    full_date,
    day,
    month,
    month_name,
    quarter,
    year,
    day_name,
    is_weekend
)

SELECT
    TO_CHAR(d::DATE, 'YYYYMMDD')::INTEGER,

    d::DATE,

    EXTRACT(DAY FROM d)::INTEGER,

    EXTRACT(MONTH FROM d)::INTEGER,

    TRIM(TO_CHAR(d, 'Month')),

    EXTRACT(QUARTER FROM d)::INTEGER,

    EXTRACT(YEAR FROM d)::INTEGER,

    TRIM(TO_CHAR(d, 'Day')),

    EXTRACT(ISODOW FROM d) IN (6, 7)

FROM generate_series(

    (SELECT MIN(order_purchase_timestamp)::DATE
     FROM public.orders),

    (SELECT MAX(order_purchase_timestamp)::DATE
     FROM public.orders),

    INTERVAL '1 day'

) AS dates(d);





----creating fact table

CREATE TABLE dw.fact_order_items (

    order_id VARCHAR(50) NOT NULL,

    order_item_id INTEGER NOT NULL,

    customer_key BIGINT NOT NULL,

    product_key BIGINT NOT NULL,

    seller_key BIGINT NOT NULL,

    order_date_key INTEGER NOT NULL,

    price NUMERIC(12,2),

    freight_value NUMERIC(12,2),

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (customer_key)
        REFERENCES dw.dim_customer(customer_key),

    FOREIGN KEY (product_key)
        REFERENCES dw.dim_product(product_key),

    FOREIGN KEY (seller_key)
        REFERENCES dw.dim_seller(seller_key),

    FOREIGN KEY (order_date_key)
        REFERENCES dw.dim_date(date_key)

);




INSERT INTO dw.fact_order_items (
    order_id,
    order_item_id,
    customer_key,
    product_key,
    seller_key,
    order_date_key,
    price,
    freight_value
)

SELECT
    oi.order_id,
    oi.order_item_id,
    c.customer_key,
    p.product_key,
    s.seller_key,
    d.date_key,
    oi.price,
    oi.freight_value

FROM public.order_items oi

JOIN public.orders o
    ON oi.order_id = o.order_id

JOIN dw.dim_customer c
    ON o.customer_id = c.customer_id

JOIN dw.dim_product p
    ON oi.product_id = p.product_id

JOIN dw.dim_seller s
    ON oi.seller_id = s.seller_id
    AND s.is_current = TRUE

JOIN dw.dim_date d
    ON o.order_purchase_timestamp::DATE = d.full_date

ON CONFLICT (order_id, order_item_id)
DO NOTHING;






