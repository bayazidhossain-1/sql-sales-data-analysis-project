/*
===============================================================================
Script: 02_dimensions_exploration.sql
Purpose: Explore countries, categories, subcategories, and products.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

-- explore all countries our customers come from
SELECT DISTINCT
    country
FROM gold_dim_customers;

-- explore all categories "The major Divisions"
SELECT DISTINCT 
    category
FROM gold_dim_products;

SELECT DISTINCT 
    category,
    subcategory,
    product_name
FROM gold_dim_products
ORDER BY 1,2,3;          -- ORDER BY 1, 2, 3 → Sort by the 1st, 2nd, and 3rd selected columns, in that priority order.
