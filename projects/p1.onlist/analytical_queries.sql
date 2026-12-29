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



