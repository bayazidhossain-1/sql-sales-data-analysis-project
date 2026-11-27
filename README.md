# Sales Data Analysis | MySQL

SQL analysis of CRM and ERP sales data from a completed Bronze–Silver–Gold warehouse. Developed by **Bayazid Hossain**, following Data with Baraa’s course and adapting the work to MySQL.

## Prerequisites

MySQL 8.0+ and a populated `DataWarehouse` database containing `gold_dim_customers`, `gold_dim_products`, and `gold_fact_sales`. This repository analyses the existing warehouse; it does not recreate or load it. Source CSVs and warehouse scripts are not included in this package.

## Analysis scripts

| Order | Script | Purpose |
|---|---|---|
| 01 | [01_database_exploration.sql](scripts/01_database_exploration.sql) | Inspect database objects and column metadata. |
| 02 | [02_dimensions_exploration.sql](scripts/02_dimensions_exploration.sql) | Explore countries, categories, subcategories, and products. |
| 03 | [03_date_exploration.sql](scripts/03_date_exploration.sql) | Identify sales date boundaries and customer age extremes. |
| 04 | [04_measures_exploration.sql](scripts/04_measures_exploration.sql) | Calculate sales, quantity, price, order, product, and customer metrics. |
| 05 | [05_magnitude_analysis.sql](scripts/05_magnitude_analysis.sql) | Compare business metrics across customer and product dimensions. |
| 06 | [06_ranking_analysis.sql](scripts/06_ranking_analysis.sql) | Identify top and bottom performers, with explicit tie behaviour. |
| 07 | [07_changes_over_time.sql](scripts/07_changes_over_time.sql) | Summarise sales by year and month in chronological order. |
| 08 | [08_cumulative_analysis.sql](scripts/08_cumulative_analysis.sql) | Calculate cumulative sales and expanding monthly average prices. |
| 09 | [09_performance_analysis.sql](scripts/09_performance_analysis.sql) | Compare product sales with observed-period averages and adjacent calendar periods. |
| 10 | [10_part_to_whole.sql](scripts/10_part_to_whole.sql) | Calculate category contributions to overall sales. |
| 11 | [11_data_segmentation.sql](scripts/11_data_segmentation.sql) | Segment products by cost and purchasing customers by observed purchase span. |
| 12 | [12_customer_report.sql](scripts/12_customer_report.sql) | Create a customer-level reporting view and summary queries. |
| 13 | [13_product_report.sql](scripts/13_product_report.sql) | Create a product-level reporting view for products with dated sales. |

## How to run

1. Complete the warehouse quality checks and confirm unique dimension join keys.
2. Open the numbered scripts in MySQL Workbench and run them in sequence. Scripts 01–11 are read-only.
3. Scripts 12–13 create or replace `gold_report_customers` and `gold_report_products`. They do not modify the source tables.
4. Run [report quality checks](tests/quality_checks_reports.sql) after creating both reports.
5. Export query results if required for further analysis or visualisation.

## Documentation

- [Metric definitions and analytical assumptions](docs/metric_definitions.md)
- [Review changes](docs/review_notes.md)

## Outputs

Customer report: purchasing metrics, age groups, customer segments, recency, average order value, and monthly spend.

Product report: product/category attributes, sales metrics, revenue segments, recency, average order revenue, and monthly revenue.

No numeric findings are claimed here because the scripts have not been executed against the live MySQL database during repository preparation. Actual results and business conclusions should be added after execution.

## Scope

Gold product attributes represent current product versions. Generated dimension keys may change after warehouse refreshes. Currency is unspecified. Customer and product reports include matched records with non-NULL order dates; they exclude customers/products without qualifying sales.

## Acknowledgements

Learning reference: Data with Baraa’s SQL course. SQL Server examples were adapted to MySQL as part of this portfolio project.

## Author

**Bayazid Hossain** — IT student developing practical SQL, data warehousing, and analytics skills.

[GitHub](https://github.com/bayazidhossain-1)
