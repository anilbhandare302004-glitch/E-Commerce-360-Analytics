# E-Commerce 360° — Sales, Logistics & Customer Intelligence

An end-to-end data analytics portfolio project built with **Excel, MySQL and Power BI**, using historical Brazilian e-commerce transactions from Olist. The project transforms nine related datasets into a six-page interactive business intelligence report that helps explain sales performance, regional demand, product performance, delivery efficiency and customer behavior.
## 🌐 Live Interactive Dashboard

[Explore E-Commerce 360° Dashboard](https://anilbhandare302004-glitch.github.io/E-Commerce-360-Analytics/)

Explore sales, geographical performance, product analytics, logistics and customer intelligence with interactive filters directly in your browser.

## Download Power BI Dashboard

[Download the Power BI Dashboard (.pbix)](https://github.com/anilbhandare302004-glitch/E-Commerce-360-Analytics/releases/tag/v1.0.0)

Open the downloaded file using Power BI Desktop to explore all six interactive dashboard pages.

## Dashboard preview

![Executive Overview](06_Screenshots/02_Executive_Overview.png)

## Business objectives

- Monitor merchandise sales, orders, customers and average order value.
- Identify high-performing states, cities and product categories.
- Evaluate delivery timeliness, delivery duration and shipping costs.
- Analyze repeat purchasing, review scores and payment preferences.
- Compare customer ratings for on-time and late deliveries.

## Tools and workflow

| Tool | Role |
| --- | --- |
| Microsoft Excel | Data profiling, cleaning, preparation and validation of source files |
| MySQL / MySQL Workbench | Relational database creation, CSV imports, joins and analytical queries |
| Power BI Desktop | Data model, relationships, DAX measures, interactive charts and report navigation |
| Canva | Custom report backgrounds, layout, icons and illustrative category imagery |

**Workflow:** Olist CSVs → Excel preparation and validation → MySQL database and SQL analysis → Power BI model and DAX → Interactive dashboards → Business insights.

## Dataset

Source: [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

- Reporting period: 2016–2018
- Market: Brazil
- Orders: 99,441
- Nine related source datasets; 569,778 rows across the prepared tables (not 569,778 independent orders).

| Prepared table | Rows | Purpose |
| --- | ---: | --- |
| customers | 99,441 | Customer identifiers and locations |
| orders | 99,441 | Order status, purchase and delivery dates |
| order_items | 112,650 | Item-level prices, freight, products and sellers |
| payments | 103,886 | Payment method, installments and transaction values |
| reviews | 99,224 | Customer review scores |
| products | 32,951 | Product attributes and categories |
| sellers | 3,095 | Seller identifiers and locations |
| geolocation_lookup | 19,019 | Prepared geographic lookup |
| category_translation | 71 | English product category translations |
| **Total** | **569,778** | |

## Key performance indicators

These are baseline values with all report slicers cleared.

| Metric | Result |
| --- | ---: |
| Total merchandise sales | R$ 13.22M |
| Total orders | 99,441 |
| Delivered orders | 96,478 |
| Unique customers with delivered orders | 93,358 |
| Items sold | 110,197 |
| Unique products sold | 32,216 |
| Average merchandise order value | R$ 137.04 |
| On-time delivery rate | 93.23% |
| Late delivery rate | 6.77% |
| Average delivery time | 12.50 days |
| Repeat customer rate | 3.00% |
| Average customer rating | 4.16 / 5 |
| Positive review rate (satisfaction) | 78.93% |

Sales are calculated from delivered order-item prices, excluding freight. The total order count includes orders of all statuses. Delivery rates use only delivered orders with evaluable delivery data. Repeat buying is measured within the observed reporting period.

## Report pages

### 1. Home

Report landing page with dataset summary and navigation to all analytical sections.

![Home](06_Screenshots/01_Home.png)

### 2. Executive Overview

Sales and order KPIs, monthly sales trend, delivery performance, top product categories and a Brazil state map.

### 3. Geographical Intelligence

Regional sales distribution, leading states and cities, and geographic filtering.

![Geographical Intelligence](06_Screenshots/03_Geographical_Intelligence.png)

### 4. Product Intelligence

Top ten categories by merchandise sales, a sales contribution treemap, a category performance matrix with conditional formatting, and representative product-category imagery.

![Product Intelligence](06_Screenshots/04_Product_Intelligence.png)

### 5. Logistics Intelligence

Monthly on-time delivery trend, on-time versus late deliveries, states with the longest average delivery times, and a bubble chart comparing average shipping charges with delivery duration by state.

![Logistics Intelligence](06_Screenshots/05_Logistics_Intelligence.png)

### 6. Customer Intelligence

Review score distribution, repeat versus one-time customers, payment transaction preferences and customer ratings by delivery performance.

![Customer Intelligence](06_Screenshots/06_Customer_Intelligence.png)

## Key business insights

1. **Regional sales concentration:** São Paulo leads state sales at approximately R$ 5.1M. Regional demand can inform inventory and logistics planning.
2. **Leading categories:** Health & Beauty (R$ 1.23M), Watches & Gifts (R$ 1.17M) and Bed Bath & Table (R$ 1.02M) are the leading merchandise categories by sales.
3. **Customer retention:** Only 2,801 of 93,358 delivered-order customers made repeat purchases during the observed period. Investigate acquisition and retention opportunities.
4. **Delivery experience:** On-time orders average 4.29/5 in customer rating, compared with 2.27/5 for late orders. The 2.02-point difference suggests prioritizing delivery reliability; this is an observed association, not proof of causation.
5. **Review outcomes:** 76,053 of 96,361 evaluated delivered-order reviews are positive (scores 4–5), equivalent to 78.93%.
6. **Payment preferences:** Credit card transactions account for 74.03% of payment transactions associated with delivered orders (74,586 of 100,756). This is a transaction share, not a unique-customer share.

## Data modeling and analysis

- Relational model linking customers, orders, items, payments, reviews, products, sellers and geography.
- Calendar table for date filters and time intelligence.
- DAX measures for sales, customers, repeat buying, product contribution, delivery, payments and review metrics.
- Validation pages for baseline checks and reconciliation.
- Interactive slicers, navigation, tooltips, conditional formatting and reset-filter controls.

For technical details and KPI definitions, see [Project Documentation](07_Documentation/PROJECT_DOCUMENTATION.md).

## How to explore the project

1. Download the Power BI report and open it with Power BI Desktop.
2. Start from the Home page and navigate to the analytical sections.
3. Use the Year and State slicers to explore the data.
4. To refresh or rebuild the report, obtain the source dataset, prepare the source tables, run the supplied MySQL scripts and configure your own database connection. Do not use or publish anyone else's database credentials.

## Scope and limitations

- Historical data for Brazil (2016–2018); not a live commercial dashboard.
- Revenue figures represent delivered merchandise sales, not profit or payment totals. Cost of goods and marketing spend are unavailable.
- Repeat customer rate is limited to the observation window and should not be interpreted as lifetime retention.
- Category images are illustrations of full-dataset categories, not photographs of the actual products in the source data.
- Some cross-table interactions are intentionally limited by relationship direction.

## Attribution

The original dataset is provided by Olist via Kaggle under CC BY-NC-SA 4.0, as listed on its data page. Credit Olist when using the data, respect its noncommercial and share-alike terms, and use the dataset link rather than re-uploading raw files unnecessarily. This project is an educational portfolio analysis, not an official Olist product.
