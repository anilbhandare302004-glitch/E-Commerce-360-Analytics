# E-Commerce 360° — Business Insights & Recommendations

## Executive summary

This portfolio analysis examines historical Brazilian e-commerce transactions from Olist between 2016 and 2018. It connects sales, geographic performance, product demand, delivery and customer behavior to support business decision-making.

The key opportunities are improving delivery reliability, investigating repeat purchasing, and planning product inventory and fulfillment according to regional demand.

## 1. Key performance indicators

Baseline values with report filters cleared.

| Metric | Result |
|---|---:|
| Total orders (all statuses) | 99,441 |
| Delivered orders | 96,478 |
| Merchandise sales (delivered orders; freight excluded) | R$ 13,221,498.11 |
| Customers with delivered orders (unique customer IDs) | 93,358 |
| Average merchandise order value | R$ 137.04 |
| Items sold | 110,197 |
| Unique products sold | 32,216 |
| On-time delivery | 93.23% |
| Late delivery | 6.77% |
| Average delivery duration | 12.50 days |
| Repeat customer rate | 3.00% |
| Average review score | 4.16/5 |
| Positive review rate | 78.93% |

## 2. Sales and geographical performance

**Finding:** São Paulo recorded approximately R$ 5.1 million in merchandise sales, followed by Rio de Janeiro (R$ 1.8M) and Minas Gerais (R$ 1.6M). São Paulo represents roughly 39% of overall merchandise sales based on rounded chart values.

**Business implication:** Demand is concentrated in a small number of states. High-demand regions may need greater stock availability and fulfillment capacity.

**Recommended actions:**

- Plan inventory and fulfillment capacity using historical regional demand.
- Investigate delivery duration, shipping charges and satisfaction across regions before allocating additional resources.
- Compare sales per order and per customer as well as absolute sales to avoid confusing a large customer base with stronger individual demand.

**Monitor:** State sales share, delivered orders, average order value, on-time delivery rate.

## 3. Product category performance

**Finding:** Health & Beauty (R$ 1.23M), Watches & Gifts (R$ 1.17M), and Bed Bath & Table (R$ 1.02M) lead merchandise sales. Together they account for approximately R$ 3.42M, or about 26% of baseline sales.

**Business implication:** Leading categories are important for product availability, merchandising and demand planning. High sales do not necessarily indicate high profit margins.

**Recommended actions:**

- Prioritize stock monitoring for leading categories.
- Investigate sales trends and order volumes before expanding the product range.
- Obtain product costs, margins, stockout data and return information before deciding which categories are most profitable.

**Monitor:** Category sales, items sold, category order count, contribution and rank.

## 4. Logistics and delivery

**Finding:** Of 96,470 delivered orders with evaluable timing, 89,936 were on time and 6,534 were late. Average delivery duration was 12.50 days. Eight delivered orders lack evaluable timing and are excluded from the rate denominator.

The delivery-time chart shows longer average delivery times in states such as Roraima (approximately 29.3 days), Amapá (27.2 days) and Amazonas (26.4 days).

**Business implication:** Delivery reliability varies across regions. Slow fulfillment may create a poor customer experience, even when the overall on-time rate is high.

**Recommended actions:**

- Investigate seller processing times, transit routes and carrier performance for late orders.
- Evaluate regional fulfillment arrangements and carrier options.
- Use delivery commitments that reflect actual regional performance.
- Track shipping costs together with delivery times; do not assume the scatter chart establishes cause and effect.

**Monitor:** Late orders, on-time rate, average delivery days and average shipping charge.

## 5. Customer loyalty

**Finding:** Of 93,358 customers with delivered orders, 2,801 placed more than one delivered order and 90,557 placed exactly one. The repeat customer rate is 3.00% within the observed period.

**Business implication:** Repeat purchasing is relatively uncommon in the available dataset. This is an opportunity to investigate retention, not proof that the remaining customers permanently left.

**Recommended actions:**

- Analyze first-order categories and customer cohorts to identify patterns associated with subsequent purchases.
- Test post-purchase communication, relevant recommendations and repeat-purchase offers where appropriate.
- Measure repeat rates over comparable observation windows so new customers have sufficient time to return.

**Monitor:** Repeat customer rate, repeat order count, time to second purchase and cohort retention.

## 6. Customer satisfaction and delivery experience

**Finding:** The average review score is 4.16/5. Of 96,361 reviews associated with delivered orders, 76,053 are positive (4–5), 7,961 are neutral (3), and 12,347 are negative (1–2).

| Delivery group | Average review score |
|---|---:|
| On time | 4.29/5 |
| Late | 2.27/5 |
| Observed difference | 2.02 points |

**Business implication:** Late deliveries are associated with substantially lower review scores. This finding supports investigating delivery reliability as a customer-experience priority, but does not establish causation.

**Recommended actions:**

- Investigate negative reviews and delivery exceptions by region and seller.
- Improve proactive communication when delivery delays occur.
- Compare similar products, regions and seller groups to assess whether other factors explain part of the rating difference.

**Monitor:** Average review score, positive review rate and rating gap between delivery groups.

## 7. Payment behavior

**Finding:** Credit cards account for 74,586 of 100,756 payment transactions associated with delivered orders (74.03%). Other observed payment types are boleto, voucher and debit card.

**Business implication:** Credit cards are the dominant payment method by transaction count. However, multiple payment rows can belong to one order; this is not a unique-customer percentage.

**Recommended actions:**

- Maintain reliable credit card payment processing.
- Preserve other payment methods to support customer preferences.
- Investigate payment failure and conversion metrics using additional checkout data if available.

**Monitor:** Payment transaction mix, payment failures and checkout conversion (where additional data is available).

## 8. Recommended priority order

| Priority | Opportunity | Suggested first step | Success measure |
|---|---|---|---|
| 1 | Delivery reliability | Diagnose late deliveries by region and seller | Late delivery rate |
| 2 | Customer retention | Perform comparable customer-cohort analysis | Repeat customer rate |
| 3 | Regional planning | Compare demand and fulfillment capacity | Regional sales and on-time rate |
| 4 | Product strategy | Combine category demand with margin and stock data | Category sales and margin (if available) |
| 5 | Payment experience | Review payment reliability by payment type | Payment failure rate (if available) |

These are proposed business actions, not measured results of interventions.

## 9. Limitations

- The dataset covers historical transactions from 2016–2018, not current operations.
- Merchandise sales exclude freight; sales are not equivalent to profit.
- Total orders include all statuses, while merchandise sales and several customer metrics focus on delivered orders.
- Repeat purchasing is limited by the observation window.
- Reviews represent available review records; not all customers necessarily submitted a review.
- Product margins, acquisition costs, inventory levels and live payment failures are not established by this dataset.
- Observed comparisons and associations should not be described as causal effects.

## Source and supporting material

- Original dataset: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
- [Project documentation and KPI definitions](../07_Documentation/PROJECT_DOCUMENTATION.md)
- [Executive Overview](../06_Screenshots/02_Executive_Overview.png)
- [Geographical Intelligence](../06_Screenshots/03_Geographical_Intelligence.png)
- [Product Intelligence](../06_Screenshots/04_Product_Intelligence.png)
- [Logistics Intelligence](../06_Screenshots/05_Logistics_Intelligence.png)
- [Customer Intelligence](../06_Screenshots/06_Customer_Intelligence.png)
