# Metric definitions

| Metric | Definition / limitation |
|---|---|
| Sales | SUM(sales_amount); no currency is assumed. |
| Orders | COUNT(DISTINCT order_number), not sales-row count. NULL order numbers are ignored. |
| Products | Count dimension keys or distinct business numbers, not names. |
| Average price in exploration | Unweighted average of source line prices. |
| Product report average selling price | Unweighted average of each line’s sales_amount / quantity, rounded to one decimal; zero quantities yield NULL. Not SUM(sales)/SUM(quantity). |
| Lifespan | Completed months between first and last dated purchase, not time since customer registration. |
| Monthly spend / revenue | Total sales / lifespan; when lifespan is zero, use total sales. This course convention is not a count of active months or inclusive calendar months. |
| Recency | Completed months from last sale to CURDATE(); changes with execution date and can be negative for future dates. |
| Age | Completed years from birthdate to CURDATE(); unknown and negative ages have separate groups. |
| Customer segment | VIP: lifespan >= 12 and sales > 5000; Regular: lifespan >= 12 and sales <= 5000; otherwise New. “New” reflects purchase span, not acquisition date. |
| Product segment | High-Performer: sales > 50000; Mid-Range: sales >= 10000 through 50000; otherwise Low Performer. |
| Product cost ranges | Below 100; 100–500; above 500–1000; above 1000; unknown/negative handled separately. |
| Expanding monthly price average | Equal-weight average of observed monthly line-price averages from first available month through current row. Missing months are absent. |
| YoY / MoM | LAG compares previous observed periods; labels flag missing baseline and calendar gaps. Difference columns still refer to previous observed rows. |
| Category share | Category sales / overall sales * 100, guarded against zero denominator. |

Reports exclude NULL order dates and unmatched dimension records. Review excluded populations using the test script before interpreting report totals. Invalid zero dates and future dates require source validation; a non-NULL filter alone does not validate a calendar date.

Distinct dimension values are descriptive attributes, including dates and numeric identifiers; a dimension is not necessarily non-numeric. Measures are metrics whose aggregation must have a meaningful business interpretation.
