/*
===============================================================================
Script: 06_ranking_analysis.sql
Purpose: Identify top and bottom performers, with explicit tie behaviour.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

  
-- Which 5 products generate the highest revenue
SELECT 
    p.product_name,
    SUM(s.sales_amount) AS total_revenue
FROM gold_fact_sales AS s
LEFT JOIN gold_dim_products AS p
ON s.product_key = p.product_key
GROUP BY p.product_key, p.product_number, p.product_name
ORDER BY total_revenue DESC, p.product_key
LIMIT 5;

-- Which 5 products are the worst-performing products in terms of sales
SELECT 
    p.product_name,
    SUM(s.sales_amount) AS total_revenue
FROM gold_fact_sales AS s
LEFT JOIN gold_dim_products AS p
ON s.product_key = p.product_key
GROUP BY p.product_key, p.product_number, p.product_name
ORDER BY total_revenue, p.product_key
LIMIT 5;

-- Top 3 customers with the fewest orders placed
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT s.order_number) AS total_order
FROM gold_fact_sales AS s
LEFT JOIN gold_dim_customers AS c
ON s.customer_key = c.customer_key
GROUP BY 
       c.customer_id,
       c.first_name,
       c.last_name
ORDER BY total_order, c.customer_id
LIMIT 3;

-- Alternative: return all customers in the lowest three distinct order-count ranks.
-- This may return more than three customers; it answers a different tie-handling question.
SELECT 
    *
FROM (
        SELECT 
            c.customer_key,
            c.first_name,
            c.last_name,
            c.country,
            COUNT(DISTINCT s.order_number) AS Total_order,           
            DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT s.order_number)) AS Order_rank
        FROM gold_fact_sales AS s
        LEFT JOIN gold_dim_customers AS c
        ON s.customer_key = c.customer_key
        GROUP BY
            c.customer_key,
            c.first_name,
            c.last_name,
            c.country ) t
WHERE Order_rank <= 3;
-- LIMIT returns a fixed number; DENSE_RANK includes ties within selected ranks.
 

