#Create a new SQL file
USE ecommerce_360;

#Total Orders
SELECT COUNT(*) AS total_orders
FROM orders;

#Total Delivered Orders
SELECT COUNT(*) AS delivered_orders
FROM orders
WHERE order_status = 'delivered';

#Total Product Sales
SELECT ROUND(SUM(oi.price), 2) AS total_sales
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

#Total Products Sold
SELECT COUNT(*) AS total_items_sold
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

#Total Unique Customers
SELECT COUNT(DISTINCT c.customer_unique_id)
       AS total_customers
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered';

#Order Status Analysis
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

#Average Order Value (AOV)
SELECT
    ROUND(
        SUM(oi.price) /
        COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

