/*
===============================================================================
Script: 09_performance_analysis.sql
Purpose: Compare product sales with observed-period averages and adjacent calendar periods.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

-- LAG values/differences refer to the previous observed period.
-- Only adjacent periods qualify as YoY/MoM; gap labels identify exceptions.

          
 
WITH yearly_product_sales AS (
SELECT 
    YEAR(f.order_date) AS order_year,
    p.product_key,
    p.product_name,
    SUM(f.sales_amount) AS current_sales
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_products AS p 
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY 
    YEAR(f.order_date),
    p.product_key, p.product_name
)
SELECT 
    order_year,
    product_name,
    current_sales,
    ROUND(AVG(current_sales) OVER (PARTITION BY product_key),0) AS avg_sales,
    current_sales - AVG(current_sales) OVER (PARTITION BY product_key) AS diff_avg,
    CASE WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_key) > 0 THEN 'Above Avg'
         WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_key) < 0 THEN 'Below Avg'
         ELSE 'Avg'
    END AS avg_change,
    -- Year-over-Year Analysis
    LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_year) AS py_sales,
    current_sales - LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_year) AS diff_py,
    CASE WHEN LAG(order_year) OVER (PARTITION BY product_key ORDER BY order_year) IS NULL THEN 'No Prior Year'
         WHEN order_year - LAG(order_year) OVER (PARTITION BY product_key ORDER BY order_year) <> 1 THEN 'Gap in Years'
         WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_year) > 0 THEN 'Increase'
         WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_year) < 0 THEN 'Decrease'
         ELSE 'No Change'
    END AS py_change
FROM yearly_product_sales 
ORDER BY product_name, order_year;
    
    
-- Month over Month Analysis
WITH monthly_product_sales AS (
SELECT 
    DATE_FORMAT(f.order_date, '%Y-%m-01') AS order_month,
    p.product_key,
    p.product_name,
    SUM(f.sales_amount) AS current_sales
FROM gold_fact_sales AS f
LEFT JOIN gold_dim_products AS p 
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY 
    DATE_FORMAT(f.order_date, '%Y-%m-01'),
    p.product_key, p.product_name
)
SELECT 
    order_month,
    product_name,
    current_sales,
    ROUND(AVG(current_sales) OVER (PARTITION BY product_key),0) AS avg_sales,
    current_sales - AVG(current_sales) OVER (PARTITION BY product_key) AS diff_avg,
    CASE WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_key) > 0 THEN 'Above Avg'
         WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_key) < 0 THEN 'Below Avg'
         ELSE 'Avg'
    END AS avg_change,
    -- Month-over-Month Analysis
    LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_month) AS pm_sales,
    current_sales - LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_month) AS diff_pm,
    CASE WHEN LAG(order_month) OVER (PARTITION BY product_key ORDER BY order_month) IS NULL THEN 'No Prior Month'
         WHEN TIMESTAMPDIFF(MONTH, LAG(order_month) OVER (PARTITION BY product_key ORDER BY order_month), order_month) <> 1 THEN 'Gap in Months'
         WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_month) > 0 THEN 'Increase'
         WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_key ORDER BY order_month) < 0 THEN 'Decrease'
         ELSE 'No Change'
    END AS pm_change
FROM monthly_product_sales 
ORDER BY product_name, order_month;
