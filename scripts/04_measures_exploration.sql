/*
===============================================================================
Script: 04_measures_exploration.sql
Purpose: Calculate sales, quantity, price, order, product, and customer metrics.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

          
-- Find the Total sales
SELECT SUM(sales_amount) AS total_sales FROM gold_fact_sales;

-- Find how many items are sold
SELECT SUM(quantity) AS total_quantity FROM gold_fact_sales;

-- Find the average selling price
SELECT ROUND(AVG(price),0) AS avg_price FROM gold_fact_sales;

-- Find the total number of orders
SELECT COUNT(order_number) AS sales_records_with_order_number FROM gold_fact_sales;
SELECT COUNT(DISTINCT order_number) AS total_distinct_orders FROM gold_fact_sales;
-- COUNT(DISTINCT order_number) counts orders; COUNT(*) counts sales records.
 
-- Find the total number of products
SELECT COUNT(product_key) AS total_products FROM gold_dim_products;
SELECT COUNT(DISTINCT product_number) AS total_products FROM gold_dim_products;

-- Find the total number of customers
SELECT COUNT(customer_key) AS total_customer FROM gold_dim_customers;
SELECT COUNT(customer_id) AS total_customer FROM gold_dim_customers;

-- Find the total number of customers that has placed an order
SELECT COUNT(DISTINCT customer_key) AS total_customers FROM gold_fact_sales;
SELECT * FROM gold_fact_sales
ORDER BY customer_key;
 
 
-- Generate a Report that shows all key metrics of the business      ------ { Important }
SELECT 'Total Sales' AS measure_name, ROUND(SUM(sales_amount),0) AS measure_value FROM gold_fact_sales
UNION ALL
SELECT 'Total Quantity', SUM(quantity)  FROM gold_fact_sales
UNION ALL
SELECT 'Average Price', AVG(price)  FROM gold_fact_sales
UNION ALL
SELECT 'Total Nr. Orders', COUNT(DISTINCT order_number)  FROM gold_fact_sales
UNION ALL
SELECT 'Total Nr. Products', COUNT(product_key)  FROM gold_dim_products
UNION ALL
SELECT 'Total Nr. Customers', COUNT(customer_id)  FROM gold_dim_customers;
