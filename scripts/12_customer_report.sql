/*
===============================================================================
Script: 12_customer_report.sql
Purpose: Create a customer-level reporting view and summary queries.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

CREATE OR REPLACE VIEW gold_report_customers AS    
WITH base_query AS (

SELECT
    f.order_number,
    f.product_key,
    f.order_date,
    f.sales_amount,
    f.quantity,
    c.customer_number,
    c.customer_key,
    CONCAT_WS(' ', c.first_name, c.last_name) AS customer_name,
    TIMESTAMPDIFF(YEAR, c.birthdate, CURDATE()) AS age
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_customers AS c
ON c.customer_key = f.customer_key
WHERE f.order_date IS NOT NULL
  AND c.customer_key IS NOT NULL )

, customer_aggregation AS (

SELECT 
    customer_key,
    customer_number,
    customer_name,
    age,
    COUNT(DISTINCT order_number) AS total_orders,
    SUM(sales_amount) AS total_sales,
    SUM(quantity) AS total_quantity,
    COUNT(DISTINCT product_key) AS total_products,
    MAX(order_date) AS last_order_date,
    TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
FROM base_query
GROUP BY 
    customer_key,
    customer_number,
    customer_name,
    age
)
SELECT
    customer_key,
    customer_number,
    customer_name,
    age,
    CASE
        WHEN age IS NULL THEN 'Unknown'
        WHEN age < 0 THEN 'Invalid Age'
        WHEN age < 20 THEN 'Under 20'
        WHEN age BETWEEN 20 AND 29 THEN '20-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
    END AS age_group,
    CASE 
        WHEN lifespan >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN lifespan >= 12 AND total_sales <= 5000 THEN 'Regular'
        ELSE 'New'
    END AS customer_segment,
    last_order_date,
    TIMESTAMPDIFF(MONTH, last_order_date, CURDATE()) AS recency,
    total_orders,
    total_sales,
    total_quantity,
    total_products,
    lifespan,
    -- compuate average order value, using CASE statement to avoid division by 0 error
    CASE 
        WHEN total_orders = 0 THEN 0
        ELSE ROUND(total_sales / total_orders,0)
    END AS avg_order_value,
    -- compute average molthly spend
    CASE
        WHEN lifespan = 0 THEN total_sales
        ELSE ROUND(total_sales / lifespan,0)
    END AS avg_monthly_spend
FROM customer_aggregation;

-- checking the Customer Report view
SELECT * FROM gold_report_customers;
-- Find the total customer & sales for each age group
SELECT 
    age_group,
    COUNT(customer_number) AS total_customers,
    SUM(total_sales) AS total_sales
FROM gold_report_customers
GROUP BY age_group;

-- Find the total customer & sales for each customer segments
SELECT 
    customer_segment,
    COUNT(customer_number) AS total_customers,
    SUM(total_sales) AS total_sales
FROM gold_report_customers
GROUP BY customer_segment;
