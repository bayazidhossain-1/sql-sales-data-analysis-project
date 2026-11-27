/*
===============================================================================
Script: 08_cumulative_analysis.sql
Purpose: Calculate cumulative sales and expanding monthly average prices.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

-- Calculate the total sales per month, and the running total of sales over time
SELECT 
    order_month,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_sales
FROM (                                    -- Explicit frame accumulates observed months through the current month.
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        SUM(sales_amount) AS total_sales
    FROM gold_fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE_FORMAT(order_date, '%Y-%m') 
) t
ORDER BY order_month;

-- Expanding, unweighted average of observed monthly average line prices.
-- This is not a fixed-width moving average or a unit-weighted selling price.
SELECT 
    order_month,
    ROUND(AVG(avg_price) OVER (ORDER BY order_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW),0) AS expanding_avg_monthly_price
FROM (                                    -- Explicit frame accumulates observed months through the current month.
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        AVG(price) AS avg_price
    FROM gold_fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE_FORMAT(order_date, '%Y-%m') 
) t
ORDER BY order_month;

