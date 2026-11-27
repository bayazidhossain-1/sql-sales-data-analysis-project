/* Report quality checks. Run after scripts 12 and 13.
   Exception queries should return no rows. Reconciliation totals should match.
   Diagnostic exclusions may return rows: investigate rather than hide them. */
USE DataWarehouse;

-- Why: each report must have one row per dimension key.
SELECT customer_key, COUNT(*) AS occurrences
FROM gold_report_customers GROUP BY customer_key HAVING COUNT(*) > 1;
SELECT product_key, COUNT(*) AS occurrences
FROM gold_report_products GROUP BY product_key HAVING COUNT(*) > 1;

-- Why: identify sales excluded from dated, matched report populations.
SELECT * FROM gold_fact_sales
WHERE order_date IS NULL OR customer_key IS NULL OR product_key IS NULL;

-- Why: reconcile each report to its own eligible fact population.
SELECT
 (SELECT SUM(f.sales_amount) FROM gold_fact_sales AS f
  INNER JOIN gold_dim_customers AS c ON f.customer_key = c.customer_key
  WHERE f.order_date IS NOT NULL) AS eligible_customer_sales,
 (SELECT SUM(total_sales) FROM gold_report_customers) AS reported_customer_sales,
 (SELECT SUM(f.sales_amount) FROM gold_fact_sales AS f
  INNER JOIN gold_dim_products AS p ON f.product_key = p.product_key
  WHERE f.order_date IS NOT NULL) AS eligible_product_sales,
 (SELECT SUM(total_sales) FROM gold_report_products) AS reported_product_sales;

-- Why: future dates distort ages, recency, and period-based metrics.
SELECT * FROM gold_fact_sales WHERE order_date > CURDATE();
SELECT * FROM gold_dim_customers WHERE birthdate > CURDATE();

-- Why: report order counts and lifespans must be valid.
SELECT * FROM gold_report_customers
WHERE customer_key IS NULL OR total_orders <= 0 OR lifespan < 0;
SELECT * FROM gold_report_products
WHERE product_key IS NULL OR total_orders <= 0 OR lifespan < 0;
