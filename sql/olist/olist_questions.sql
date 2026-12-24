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


---Rank sellers by revenue within each state
select seller_id, seller_state, revenue,
       rank() over(partition by seller_state
                   order by revenue) as revenue_rank

from (
select 
      s.seller_id,
      s.seller_state,
      sum(oi.price) as revenue
from 
     sellers s
join order_items oi on
s.seller_id = oi.seller_id
group by s.seller_state , s.seller_id) t



----Top 3 products per category
select * 
from (
select p.product_id,
       p.product_category_name,
     sum ( oi.price) as price,
     dense_rank() over(partition by p.product_category_name
                       order by  sum (oi.price) desc) as product_rank
       from products p
join order_items oi on
oi.product_id = p.product_id
group by p.product_category_name,
         p.product_id) t 
where product_rank<4;
       

---Keep only the latest review per order
select *
from(
select 
      order_id, 
      review_score,
      review_creation_date,
      
      row_number() over(partition by order_id
                        order by review_creation_date) as rn
from order_reviews)t
where rn=1;


-- Change date columns from VARCHAR to TIMESTAMP

ALTER TABLE orders
    ALTER COLUMN order_purchase_timestamp
        TYPE TIMESTAMP USING NULLIF(order_purchase_timestamp, '')::timestamp,
    ALTER COLUMN order_approved_at
        TYPE TIMESTAMP USING NULLIF(order_approved_at, '')::timestamp,
    ALTER COLUMN order_delivered_carrier_date
        TYPE TIMESTAMP USING NULLIF(order_delivered_carrier_date, '')::timestamp,
    ALTER COLUMN order_delivered_customer_date
        TYPE TIMESTAMP USING NULLIF(order_delivered_customer_date, '')::timestamp,
    ALTER COLUMN order_estimated_delivery_date
        TYPE TIMESTAMP USING NULLIF(order_estimated_delivery_date, '')::timestamp;


---Monthly Revenue with Month-over-Month (MoM) Growth %
select 
      order_month,
      total_revenue,
      LAG(total_revenue) over(order by order_month) as prev_month_revenue,
      (total_revenue- lag(total_revenue) over(order by order_month) )* 100.0 / NULLIF(LAG(total_revenue)OVER (ORDER BY order_month), 0)as mom_growth_pct
from(

select 
       DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_month,
       sum(oi.price) as total_revenue
from orders o
join order_items oi on
oi.order_id = o.order_id
where o.order_status = 'delivered'
group by order_month)t
;



---3-Month Moving Average of Orders
select order_month,
       total_orders,
       avg(total_orders) over(ORDER BY order_month 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) as moving_avg_3_month
from(
select 
      date_trunc('month', o.order_purchase_timestamp)::DATE as order_month,
      count(distinct o.order_id) as total_orders
from orders o
where o.order_status = 'delivered'
group by order_month)t
order by order_month;


---Running Total of Revenue per Seller
select seller_id,
       order_month,
       monthly_revenue,
       sum(monthly_revenue)over (partition by seller_id
                                 order by order_month) as  running_total_revenue
from(
select 
      oi.seller_id,
      date_trunc('month', o.order_purchase_timestamp)::DATE as order_month,
      sum(oi.price) as monthly_revenue
from orders o
join order_items oi on
oi.order_id = o.order_id 
group by seller_id, order_month
)
ORDER BY seller_id, order_month;


---Customers Whose Second Order Came Within 30 Days of the First
select customer_unique_id,
       previous_order_date as first_order_date,
       current_order_date as second_order_date,
       EXTRACT(EPOCH FROM (current_order_date - previous_order_date))  AS days_between
from(

SELECT 
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp AS current_order_date,
        LAG(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id 
            ORDER BY o.order_purchase_timestamp
        ) AS previous_order_date,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id 
            ORDER BY o.order_purchase_timestamp
        ) AS order_num
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
)t
WHERE order_num = 2
  AND current_order_date <= previous_order_date + INTERVAL '30 days'
ORDER BY days_between;



---Orders by weekday
select 
      extract(dow from order_purchase_timestamp) as week_day_num,
          TRIM(TO_CHAR(order_purchase_timestamp, 'Day')) AS weekday_name,
      count(*)as total_orders
      
from orders
group by order_purchase_timestamp
order by 1
;


---Delivery time buckets
select 
      case 
      	when extract(epoch from (order_delivered_customer_date - order_purchase_timestamp))/86400 <= 3 then '0-3 days'
      		when extract(epoch from (order_delivered_customer_date - order_purchase_timestamp))/86400 <= 7 then '4-7 days'
      		when extract(epoch from (order_delivered_customer_date - order_purchase_timestamp))/86400 <= 10 then '8-10 days'
      else '10+ days'
      END AS delivery_bucket,
      count(*)as total_orders
from orders
where order_delivered_customer_date is not null
group by 1
order by total_orders;



---Anti-join #1: Customers with no orders in the last 90 days
SELECT c.customer_id
FROM customers c
left join orders o on 
c.customer_id = o.customer_id
AND o.order_purchase_timestamp >= (SELECT MAX(order_purchase_timestamp) - INTERVAL '90 days' FROM orders)
WHERE o.customer_id IS NULL;



-- Safe version: filtering out NULLs inside the subquery
SELECT c.customer_id
FROM customers c
WHERE c.customer_id NOT IN (
    SELECT o.customer_id
    FROM orders o
    WHERE o.customer_id IS NOT NULL
      AND o.order_purchase_timestamp >= (SELECT MAX(order_purchase_timestamp) - INTERVAL '90 days' FROM orders)
);



---Find duplicated geolocation rows
select geolocation_zip_code_prefix,
       geolocation_lat,
       geolocation_lng,
       geolocation_city,
       geolocation_state,
       count(*) as duplicates
from geolocation 
group by geolocation_zip_code_prefix,
       geolocation_lat,
       geolocation_lng,
       geolocation_city,
       geolocation_state
having count(*)>1
order by duplicates desc



---Removing duplicates
select geolocation_zip_code_prefix,
       geolocation_lat,
       geolocation_lng,
       geolocation_city,
       geolocation_state
from(
 
select geolocation_zip_code_prefix,
       geolocation_lat,
       geolocation_lng,
       geolocation_city,
       geolocation_state,
       row_number() over(partition by geolocation_zip_code_prefix,
       geolocation_lat,
       geolocation_lng,
       geolocation_city,
       geolocation_state 
       order by geolocation_zip_code_prefix )as rn
       
from geolocation )t
where rn=1


