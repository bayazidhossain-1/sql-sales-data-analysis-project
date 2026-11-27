/*
===============================================================================
Script: 01_database_exploration.sql
Purpose: Inspect database objects and column metadata.
Platform: MySQL 8.0+ | Database: DataWarehouse
Author: Bayazid Hossain
Prerequisites: Completed Gold dimension and fact views.
Notes: See docs/metric_definitions.md for population and KPI conventions.
===============================================================================
*/

USE DataWarehouse;

--              Data Analysis_ _ _ Database Exploration 

-- explore all objects in the Database
SELECT * FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'DataWarehouse';

-- explore all columns in the Database
SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'gold_dim_customers';
-- to see column & data inside
SELECT *
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'DataWarehouse'
  AND TABLE_NAME = 'gold_dim_customers';
