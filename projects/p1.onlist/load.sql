

-- =====================================
-- OLIST DATA CLEANING - POSTGRESQL
-- =====================================

-- 1. Remove exact duplicate geolocation records

DELETE FROM geolocation a
USING geolocation b
WHERE a.ctid > b.ctid
AND a.geolocation_zip_code_prefix = b.geolocation_zip_code_prefix
AND a.geolocation_lat = b.geolocation_lat
AND a.geolocation_lng = b.geolocation_lng
AND a.geolocation_city = b.geolocation_city
AND a.geolocation_state = b.geolocation_state;


-- 2. Remove duplicate review IDs
-- Keep the row with the latest answer timestamp

DELETE FROM order_reviews a
USING order_reviews b
WHERE a.review_id = b.review_id
AND a.ctid < b.ctid;


-- 3. Check duplicate customers

SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- 4. Check missing customer IDs

SELECT *
FROM customers
WHERE customer_id IS NULL;


-- 5. Check missing order IDs

SELECT *
FROM orders
WHERE order_id IS NULL
OR customer_id IS NULL;


-- 6. Check invalid prices

SELECT *
FROM order_items
WHERE price < 0 OR price IS NULL;


-- 7. Check invalid review scores

SELECT *
FROM order_reviews
WHERE review_score NOT BETWEEN 1 AND 5;


-- 8. Check orders without customers

SELECT o.*
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 9. Check final row counts

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;
