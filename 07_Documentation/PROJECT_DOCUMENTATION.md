# E-Commerce 360° — Project Documentation

## 1. Project overview

The project analyzes anonymized historical Brazilian e-commerce data (2016–2018) to understand sales, demand, products, delivery and customer behavior. Excel supports data preparation and quality checks, MySQL stores and analyzes relational data, and Power BI provides the interactive reporting layer. Canva supplies the visual backgrounds.

## 2. Data preparation and SQL

Nine prepared tables were loaded into MySQL: customers, orders, order_items, payments, reviews, products, sellers, geolocation_lookup and category_translation. The prepared tables contain 569,778 rows altogether, including 99,441 orders. Geography was prepared as a lookup to support geographic filtering, while English category descriptions support readable category reports.

SQL analysis uses joins and aggregation across related tables. An order can have multiple order items, payment entries or review rows, so measures must be computed at the appropriate grain. Directly joining all of these many-row tables before summing monetary values could multiply the amounts.

## 3. Power BI model

| Relationship | Cardinality / purpose |
| --- | --- |
| Calendar[Date] → orders[purchase_date] | 1:*; reporting date |
| customers[customer_id] ↔ orders[customer_id] | 1:1; order-specific customer identity |
| orders → order_items | 1:*; sales and items |
| orders → payments | 1:*; payment transactions |
| orders → reviews | 1:*; review data |
| products → order_items | 1:*; category and product filtering |
| sellers → order_items | 1:*; seller filtering |
| geolocation_lookup → customers | 1:*; customer geography using geo_key |
| category_translation | Disconnected reference; translated category available in products |

The model uses single-direction filtering for the one-to-many relationships and a linked date table; the one-to-one customer/order relationship filters both ways. Category filters flow to item-level measures, while payments or reviews do not automatically filter upstream order/customer measures. Use explicit DAX filter logic only when needed; avoid indiscriminate bidirectional filtering.

## 4. KPI definitions

| KPI | Definition | Baseline |
| --- | --- | ---: |
| Total Orders | Distinct orders, all statuses | 99,441 |
| Delivered Orders | Orders with delivered status | 96,478 |
| Total Sales | Sum of price for delivered order items; excludes freight | R$ 13,221,498.11 |
| Total Items Sold | Count of delivered item rows | 110,197 |
| Total Customers | Distinct persistent customer_unique_id for delivered orders | 93,358 |
| Average Order Value | Delivered merchandise sales / distinct delivered orders represented in order items | R$ 137.04 |
| Unique Products Sold | Distinct product IDs sold in delivered orders | 32,216 |
| On Time Orders | Evaluable delivered orders delivered on or before the estimated date | 89,936 |
| Late Orders | Evaluable delivered orders delivered after the estimated date | 6,534 |
| Evaluated Delivery Orders | On-time + late orders; excludes unavailable timing | 96,470 |
| On Time Delivery Rate | On Time Orders / Evaluated Delivery Orders | 93.23% |
| Late Delivery Rate | Late Orders / Evaluated Delivery Orders | 6.77% |
| Average Delivery Days | Average delivery duration for delivered orders with valid durations | 12.50 |
| Repeat Customers | Delivered-order customers with more than one order in the selected context | 2,801 |
| One Time Customers | Delivered-order customers with exactly one order in the selected context | 90,557 |
| Repeat Customer Rate | Repeat Customers / Total Customers | 3.00% |
| Total Reviews | Review records associated with delivered orders | 96,361 |
| Average Customer Rating | Mean review score | 4.16 / 5 |
| Positive Reviews | Review scores 4–5 | 76,053 |
| Neutral Reviews | Review score 3 | 7,961 |
| Negative Reviews | Review scores 1–2 | 12,347 |
| Customer Satisfaction Rate | Positive Reviews / Total Reviews | 78.93% |
| Total Payment Value | Payment amounts associated with delivered orders | R$ 15,422,461.77 |
| Total Freight Value | Freight amounts for delivered order items | R$ 2,198,275.64 |
| Average Shipping Charge | Total freight / distinct delivered orders represented in order items | R$ 22.79 |
| Total Payment Transactions | Payment rows associated with delivered orders | 100,756 |
| Credit Card Transactions | Delivered-order payment rows with credit card as payment type | 74,586 |
| Credit Card Usage Rate | Credit Card Transactions / Total Payment Transactions | 74.03% |
| Category Sales Contribution | Category sales / sales across the selected category scope | Varies |
| Category Sales Rank | Sales ranking of categories within the selected scope | Varies |

Note: these definitions describe the measures used in the project. Consult the DAX expressions in the .pbix file for exact filter logic.

## 5. Validation checks

- Repeat Customers + One Time Customers = 2,801 + 90,557 = 93,358.
- Positive + Neutral + Negative Reviews = 76,053 + 7,961 + 12,347 = 96,361.
- On Time Orders + Late Orders = 89,936 + 6,534 = 96,470 evaluated deliveries.
- Delivered Orders - Evaluated Delivery Orders = 8 delivered orders without evaluable timing.
- On Time Delivery Rate + Late Delivery Rate = 100% after rounding.
- Credit card, boleto, voucher and debit card transaction counts total 100,756 in the unfiltered dashboard.
- Verify that Year and State slicers update the appropriate visuals and that clearing selections restores baseline values.

The validation pages are retained in Power BI and hidden from the normal report navigation. Hidden pages are a design convenience, not a security boundary.

## 6. Report design

The 1920 × 1080 layout uses dark navy panels, cyan accents, consistent navigation, Year and State slicers, and reset-filter controls. The six user-facing pages cover the landing page, executive summary, geography, products, logistics and customers. Analytical visual types include line charts, bars, donut charts, a shape map, treemap, matrix and scatter/bubble chart.

The 2016–2018 coverage is historical, and product imagery represents categories rather than individual source products.

## 7. Findings and recommendations

- São Paulo leads sales: investigate regional demand when planning stock and delivery resources.
- Health & Beauty, Watches & Gifts and Bed Bath & Table lead category sales: monitor these segments, while accounting for product costs before making profitability decisions.
- Repeat buying was observed for 3% of delivered-order customers: investigate retention campaigns and validate with a longer observation window.
- On-time orders scored 4.29/5 versus 2.27/5 for late orders: investigate late-delivery root causes and their association with lower satisfaction.
- Credit card accounts for 74.03% of payment transactions: maintain reliable card payment processing while supporting other payment methods.
- Review the shipping cost versus delivery time chart by state; associations should be investigated further rather than treated as causal conclusions.

## 8. Reproduction and limitations

Obtain the original Olist dataset, apply the cleaning and preparation workflow, load the prepared tables into MySQL using the project SQL scripts, and connect Power BI Desktop to your local database. Configure your own server and database credentials. Imported data can be explored in the saved report without a live refresh, provided the report uses Import mode.

The dataset does not establish profit margins, costs of goods, lifetime retention, or the causal impact of delivery delays. The report describes observed historical performance.

## 9. Source and attribution

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), released under CC BY-NC-SA 4.0 according to the Kaggle listing. This is an educational portfolio project; respect the original dataset's attribution, noncommercial and share-alike terms.
