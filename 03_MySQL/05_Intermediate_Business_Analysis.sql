USE ecommerce_360;

#Monthly Sales Analysis
SELECT
    o.purchase_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY o.purchase_month
ORDER BY o.purchase_month;

#State-wise Sales Analysis
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_sales DESC;

#Product Category Performance
SELECT
    p.product_category_english AS category,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_english
ORDER BY total_sales DESC
LIMIT 10;

#Top 10 Sellers
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_sales DESC
LIMIT 10;

#Payment Method Analysis
SELECT
    p.payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(p.payment_value), 2)
        AS total_payment_value
FROM payments p
JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_transactions DESC;

#Delivery Performance Analysis
SELECT
    delivery_performance,
    COUNT(*) AS total_orders,
    ROUND(AVG(delivery_days), 2)
        AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
GROUP BY delivery_performance
ORDER BY total_orders DESC;

#Delivery Delay vs Customer Satisfaction
SELECT
    o.delivery_performance,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2)
        AS average_rating
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
AND o.delivery_performance IN ('On time', 'Late')
GROUP BY o.delivery_performance
ORDER BY average_rating DESC;

#On-Time Delivery Percentage
SELECT
    COUNT(*) AS evaluated_orders,
    SUM(
        CASE
            WHEN delivery_performance = 'On time'
            THEN 1
            ELSE 0
        END
    ) AS on_time_orders,
    ROUND(
        SUM(
            CASE
                WHEN delivery_performance = 'On time'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS on_time_percentage
FROM orders
WHERE order_status = 'delivered'
AND delivery_performance IN ('On time', 'Late');