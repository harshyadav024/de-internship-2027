--Top 10 product categories by revenue
select p.product_category_name as "name", sum(oi.price) as "price"
from order_items oi
join products p
on p.product_id = oi.product_id 
join category_translation ct 
on p.product_category_name = ct.product_category_name 
group by name
order by price desc 
limit 10;


---Orders per month
SELECT DATE_TRUNC('month', order_purchase_timestamp)::date AS month, COUNT(*) AS total_orders
FROM orders
GROUP BY month
order by month;


---Average delivery days
SELECT 
    AVG(order_delivered_customer_date - order_purchase_timestamp) AS avg_delivery_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;


---Late delivery share
select 
(100 * count(*) filter( where order_delivered_customer_date > order_estimated_delivery_date)/count(*)) as delay_percent
from orders 
where order_delivered_customer_date is not null;


---Payment type split
select payment_type,
count(distinct order_id) as orders,
(100* count( distinct order_id )/ (select distinct count(order_id) from order_payments)) as percentage
from order_payments
group by payment_type
order by percentage desc;



---Repeat customer rate
select
count(*) filter(where orders>1)*100/count(*) as repeat_percentage
from
(select customer_unique_id, count(*) as orders
from customers
group by customer_unique_id
) as reapeated;


---top 5 seller by revenue
select 
      seller_id,
      sum(price) as revenue
from order_items 
group by order_items.seller_id 
order by revenue desc
limit 5;


----Review score distribution
select  
       review_score, COUNT(review_score) AS total_reviews
from order_reviews 
group by review_score
order by review_score 
;


----Cancelled order share
select 
      100.0* count(*) filter(where order_status = 'canceled')/count(*) as percent_cancelled_orders
from orders;



---Average basket size
select avg(order_total) as "Average basket size"
from(

select 
      order_id,
      sum(price) as order_total
from order_items
group by order_id
) as basket

