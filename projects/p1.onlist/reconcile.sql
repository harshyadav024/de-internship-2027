SELECT
    COUNT(*) AS total_records,

    ROUND(SUM(ROUND(s.price::numeric, 2)), 2)
        AS source_price,

    ROUND(SUM(ROUND(f.price::numeric, 2)), 2)
        AS warehouse_price,

    ROUND(
        SUM(ROUND(s.price::numeric, 2)) -
        SUM(ROUND(f.price::numeric, 2)), 2
    ) AS price_difference,

    ROUND(SUM(ROUND(s.freight_value::numeric, 2)), 2)
        AS source_freight,

    ROUND(SUM(ROUND(f.freight_value::numeric, 2)), 2)
        AS warehouse_freight,

    ROUND(
        SUM(ROUND(s.freight_value::numeric, 2)) -
        SUM(ROUND(f.freight_value::numeric, 2)), 2
    ) AS freight_difference

FROM public.v_order_items_clean s

JOIN dw.fact_order_items f
    ON s.order_id = f.order_id
    AND s.order_item_id = f.order_item_id;








---- data qulaity checks

--missing foreign keys
SELECT
    COUNT(*) FILTER (WHERE customer_key IS NULL) AS missing_customer,
    COUNT(*) FILTER (WHERE product_key IS NULL) AS missing_product,
    COUNT(*) FILTER (WHERE seller_key IS NULL) AS missing_seller,
    COUNT(*) FILTER (WHERE order_date_key IS NULL) AS missing_date
FROM dw.fact_order_items;


---- duplicate records 
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM dw.fact_order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

--negative prices or fright
SELECT *
FROM dw.fact_order_items
WHERE price < 0
   OR freight_value < 0;

--null values in imo columns
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE order_item_id IS NULL) AS missing_item_id,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE freight_value IS NULL) AS missing_freight
FROM dw.fact_order_items;


---verify dimensional refrences

SELECT COUNT(*) AS invalid_customer_keys
FROM dw.fact_order_items f
LEFT JOIN dw.dim_customer d
    ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL;

SELECT COUNT(*) AS invalid_product_keys
FROM dw.fact_order_items f
LEFT JOIN dw.dim_product d
    ON f.product_key = d.product_key
WHERE d.product_key IS NULL;

SELECT COUNT(*) AS invalid_seller_keys
FROM dw.fact_order_items f
LEFT JOIN dw.dim_seller d
    ON f.seller_key = d.seller_key
WHERE d.seller_key IS NULL;




