--- for duplicate records
SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

---test for missing values
SELECT COUNT(*)
FROM orders
WHERE order_id IS NULL;

---Test referential integrity
---We want to find orders whose customer IDs don't exist in the customers table.
SELECT COUNT(*)
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

---Test revenue consistency
SELECT SUM(price + freight_value)
FROM order_items;
---Compare this with the corresponding total in your fact table.

