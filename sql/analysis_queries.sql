-- Supply Chain Delivery Performance: SQL queries (SQLite)
-- Database: supply_chain.db (created by notebooks/01_supply_chain_etl_eda.ipynb)
-- Tables: fact_orders (one row per order item), dim_products, dim_customers
-- Note: late_delivery_risk = 1 means the item was delivered late.
-- Each block starts with "-- name: <query_name>" so the notebook can run them one by one.


-- name: kpis
-- Headline numbers. One order can contain several order items.
SELECT
    COUNT(DISTINCT order_id)                                        AS orders,
    COUNT(order_item_id)                                            AS order_items,
    COUNT(DISTINCT customer_id)                                     AS customers,
    ROUND(SUM(sales), 2)                                            AS total_sales,
    ROUND(SUM(order_item_total), 2)                                 AS net_revenue,
    SUM(late_delivery_risk)                                         AS late_items,
    ROUND(100.0 * SUM(late_delivery_risk) / COUNT(order_item_id), 1) AS late_pct
FROM fact_orders;


-- name: shipping_mode_performance
-- Which shipping modes deliver late most often?
SELECT
    shipping_mode,
    COUNT(order_item_id)                                             AS order_items,
    SUM(late_delivery_risk)                                          AS late_items,
    ROUND(100.0 * SUM(late_delivery_risk) / COUNT(order_item_id), 1) AS late_pct,
    ROUND(AVG(shipping_days_real - shipping_days_scheduled), 2)      AS avg_days_over_schedule
FROM fact_orders
GROUP BY shipping_mode
ORDER BY late_pct DESC;


-- name: market_late_rate
-- Late delivery rate by market.
SELECT
    market,
    COUNT(order_item_id)                                             AS order_items,
    SUM(late_delivery_risk)                                          AS late_items,
    ROUND(100.0 * SUM(late_delivery_risk) / COUNT(order_item_id), 1) AS late_pct
FROM fact_orders
GROUP BY market
ORDER BY late_pct DESC;


-- name: region_revenue_at_risk
-- Where is the most revenue tied up in late deliveries? Top 10 regions.
SELECT
    market,
    order_region,
    COUNT(order_item_id)                                             AS late_items,
    ROUND(SUM(order_item_total), 2)                                  AS revenue_at_risk,
    ROUND(100.0 * SUM(order_item_total)
          / (SELECT SUM(order_item_total) FROM fact_orders WHERE late_delivery_risk = 1), 1) AS pct_of_late_revenue
FROM fact_orders
WHERE late_delivery_risk = 1
GROUP BY market, order_region
ORDER BY revenue_at_risk DESC
LIMIT 10;


-- name: monthly_trend
-- Orders, sales and late delivery rate by month, in calendar order.
SELECT
    strftime('%Y-%m', order_date)                                    AS month,
    COUNT(DISTINCT order_id)                                         AS orders,
    ROUND(SUM(sales), 2)                                             AS total_sales,
    ROUND(100.0 * SUM(late_delivery_risk) / COUNT(order_item_id), 1) AS late_pct
FROM fact_orders
GROUP BY month
ORDER BY month;


-- name: product_sales_velocity
-- Which products sell fastest? Top 10 by units sold, with their late delivery rate.
SELECT
    p.product_name,
    SUM(f.order_item_quantity)                                         AS units_sold,
    COUNT(DISTINCT f.order_id)                                         AS orders,
    ROUND(SUM(f.order_item_total), 2)                                  AS revenue,
    ROUND(100.0 * SUM(f.late_delivery_risk) / COUNT(f.order_item_id), 1) AS late_pct
FROM fact_orders f
JOIN dim_products p ON f.product_card_id = p.product_card_id
GROUP BY p.product_name
ORDER BY units_sold DESC
LIMIT 10;


-- name: category_late_rate
-- Late delivery rate and revenue tied up in late deliveries by product category.
SELECT
    p.category_name,
    COUNT(f.order_item_id)                                             AS order_items,
    ROUND(100.0 * SUM(f.late_delivery_risk) / COUNT(f.order_item_id), 1) AS late_pct,
    ROUND(SUM(CASE WHEN f.late_delivery_risk = 1 THEN f.order_item_total ELSE 0 END), 2) AS revenue_at_risk
FROM fact_orders f
JOIN dim_products p ON f.product_card_id = p.product_card_id
GROUP BY p.category_name
ORDER BY revenue_at_risk DESC
LIMIT 10;
