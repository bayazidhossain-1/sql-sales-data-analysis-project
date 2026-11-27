/*
===============================================================================
Script: 11_data_segmentation.sql
Purpose: Segment products by cost and purchasing customers by observed purchase span.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

-- Segment products into cost range and count how many products fall into eacg segment 
WITH product_segments AS (
SELECT
    product_key,
    product_name,
    cost,
    CASE WHEN cost IS NULL THEN 'Unknown'
         WHEN cost < 0 THEN 'Invalid Cost'
         WHEN cost < 100 THEN 'Below 100'
         WHEN cost BETWEEN 100 AND 500 THEN '100-500'
         WHEN cost > 500 AND cost <= 1000 THEN 'Above 500-1000'
         ELSE 'Above 1000'
    END AS cost_range
FROM gold_dim_products )

SELECT 
    cost_range,
    COUNT(product_key) AS total_products
FROM product_segments
GROUP BY cost_range
ORDER BY total_products DESC;

WITH customer_spending AS (
SELECT 
    c.customer_key,
    SUM(f.sales_amount) AS total_spending,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order,
    TIMESTAMPDIFF(month,MIN(order_date),MAX(order_date)) AS lifespan  
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_customers AS c
ON f.customer_key = c.customer_key
WHERE f.order_date IS NOT NULL
  AND c.customer_key IS NOT NULL
GROUP BY c.customer_key )

SELECT 
    customer_segment,
    COUNT(customer_key) AS total_customers
FROM (
        SELECT 
            customer_key,
            CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
                 WHEN lifespan >= 12 AND total_spending <= 5000 THEN 'Regular'
                 ELSE 'New'
            END AS customer_segment
        FROM customer_spending ) t
GROUP BY customer_segment
ORDER BY total_customers DESC;
