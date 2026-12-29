---Create the monthly revenue materialized view


CREATE MATERIALIZED VIEW dw.mv_monthly_revenue AS

SELECT
    d.year,
    d.month,
    d.month_name,

    SUM(f.price) AS monthly_revenue,

    COUNT(DISTINCT f.order_id) AS total_orders,

    COUNT(*) AS total_order_items

FROM dw.fact_order_items f

JOIN dw.dim_date d
    ON f.order_date_key = d.date_key

GROUP BY
    d.year,
    d.month,
    d.month_name;


SELECT *
FROM dw.mv_monthly_revenue
ORDER BY year, month;



---total revenue

select sum(price) as total_revenue
from dw.fact_order_items



---What is the monthly revenue?
SELECT
    year,
    month,
    month_name,
    monthly_revenue
FROM dw.mv_monthly_revenue
ORDER BY year, month;


---Which product categories generate the highest revenue?
select p.product_category_name,
       sum(f.price) as revenue
from dw.fact_order_items f
join dw.dim_product p on
f.product_key =p.product_key 
group by p.product_category_name
order by revenue desc
limit 10;


---Who are the top 10 sellers?
select 
       s.seller_id,
       s.seller_city,
       s.seller_state,
       sum(f.price) as total_revenue,
       COUNT(DISTINCT f.order_id) AS total_orders
from
    dw.fact_order_items f

JOIN dw.dim_seller s
    ON f.seller_key = s.seller_key

GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state

ORDER BY total_revenue DESC

LIMIT 10;




---What is the average order value (AOV)?
select 
      sum(price)/count(distinct order_id) as average_order_value
from  dw.fact_order_items
















