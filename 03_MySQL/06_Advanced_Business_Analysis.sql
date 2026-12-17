USE ecommerce_360;

#State-wise Sales Ranking
WITH state_sales AS (
    SELECT
        c.customer_state,
        SUM(oi.price) AS total_sales
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state
)
SELECT
    customer_state,
    ROUND(total_sales, 2) AS total_sales,
    RANK() OVER (
        ORDER BY total_sales DESC
    ) AS sales_rank
FROM state_sales;

#Product Category Ranking
WITH category_sales AS (
    SELECT
        p.product_category_english AS category,
        SUM(oi.price) AS total_sales
    FROM products p
    JOIN order_items oi
        ON p.product_id = oi.product_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY p.product_category_english
)
SELECT
    category,
    ROUND(total_sales, 2) AS total_sales,
    DENSE_RANK() OVER (
        ORDER BY total_sales DESC
    ) AS category_rank
FROM category_sales;

#Month-over-Month Sales Growth
WITH monthly_sales AS (
    SELECT
        o.purchase_month,
        SUM(oi.price) AS total_sales
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.purchase_month
),
sales_comparison AS (
    SELECT
        purchase_month,
        total_sales,
        LAG(total_sales) OVER (
            ORDER BY purchase_month
        ) AS previous_month_sales
    FROM monthly_sales
)
SELECT
    purchase_month,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(previous_month_sales, 2)
        AS previous_month_sales,
    ROUND(
        (total_sales - previous_month_sales)
        * 100.0 /
        NULLIF(previous_month_sales, 0), 2
    ) AS mom_growth_percentage
FROM sales_comparison
ORDER BY purchase_month;

#Running Total Sales
WITH monthly_sales AS (
    SELECT
        o.purchase_month,
        SUM(oi.price) AS total_sales
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.purchase_month
)
SELECT
    purchase_month,
    ROUND(total_sales, 2) AS monthly_sales,
    ROUND(
        SUM(total_sales) OVER (
            ORDER BY purchase_month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS running_total
FROM monthly_sales
ORDER BY purchase_month;

#Repeat Customer Analysis
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_orders DESC;

#Repeat Customer Percentage
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(
        CASE WHEN total_orders > 1
        THEN 1 ELSE 0 END
    ) AS repeat_customers,
    ROUND(
        SUM(
            CASE WHEN total_orders > 1
            THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(*), 2
    ) AS repeat_customer_percentage
FROM customer_orders;

#State-wise Late Delivery Percentage
SELECT
    c.customer_state,
    COUNT(*) AS evaluated_orders,
    SUM(
        CASE WHEN o.delivery_performance = 'Late'
        THEN 1 ELSE 0 END
    ) AS late_orders,
    ROUND(
        SUM(
            CASE WHEN o.delivery_performance = 'Late'
            THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
AND o.delivery_performance IN ('On time', 'Late')
GROUP BY c.customer_state
ORDER BY late_delivery_percentage DESC;

#Customer Segmentation
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
customer_segments AS (
    SELECT
        customer_unique_id,
        CASE
            WHEN total_orders >= 5 THEN 'Loyal Customer'
            WHEN total_orders >= 2 THEN 'Repeat Customer'
            ELSE 'One-Time Customer'
        END AS customer_segment
    FROM customer_orders
)
SELECT
    customer_segment,
    COUNT(*) AS total_customers
FROM customer_segments
GROUP BY customer_segment
ORDER BY total_customers DESC;

#Create SQL Views
#Create Sales Analysis View

CREATE OR REPLACE VIEW vw_sales_analysis AS
SELECT
    o.order_id,
    o.purchase_date,
    o.purchase_month,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    oi.order_item_id,
    oi.product_id,
    p.product_category_english,
    oi.seller_id,
    oi.price,
    oi.freight_value,
    o.delivery_days,
    o.delivery_performance
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered';

#Verify view:
SELECT * FROM vw_sales_analysis
LIMIT 10;

#Create Delivery Analysis View
CREATE OR REPLACE VIEW vw_delivery_analysis AS
SELECT
    o.order_id,
    o.purchase_date,
    c.customer_state,
    c.customer_city,
    o.delivery_days,
    o.delivery_delay_days,
    o.delivery_performance,
    r.average_rating
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN (
    SELECT
        order_id,
        AVG(review_score) AS average_rating
    FROM reviews
    GROUP BY order_id
) r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered';

#Verify:
SELECT * FROM vw_delivery_analysis
LIMIT 10;

#Verify both Views
SHOW FULL TABLES
WHERE Table_type = 'VIEW';