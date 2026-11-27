/*
===============================================================================
Script: 03_date_exploration.sql
Purpose: Identify sales date boundaries and customer age extremes.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

-- Find the date of the first & last order, and how many years of sales are available
SELECT 
   MIN(order_date) AS first_order_date,
   MAX(order_date) AS last_order_date,
   TIMESTAMPDIFF(YEAR,MIN(order_date),MAX(order_date)) AS order_range_year
FROM gold_fact_sales;

-- Find the youngest & the oldest customer
SELECT
    MIN(birthdate) AS oldest_birthdate,
    TIMESTAMPDIFF(YEAR, MIN(birthdate), CURDATE()) AS oldest_customer,
    MAX(birthdate) AS youngest_birthdate,
    TIMESTAMPDIFF(YEAR, MAX(birthdate), CURDATE()) AS youngest_customer
FROM gold_dim_customers;
