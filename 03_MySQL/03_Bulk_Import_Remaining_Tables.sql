-- E-Commerce 360: bulk import remaining seven tables (MySQL 8.0).
-- Run on the project connection. Copy original cleaned CSVs into MySQL Uploads.
-- Import via temporary staging tables; no existing permanent rows are deleted or overwritten.
-- Existing primary keys are skipped, so this script can be resumed after a successful import.
-- If an error occurs, stop execution and run ROLLBACK; inspect the error before retrying.
USE ecommerce_360;
SET NAMES utf8mb4;

-- customers: expected 99,441 records
DROP TEMPORARY TABLE IF EXISTS tmp_e360_customers;
CREATE TEMPORARY TABLE tmp_e360_customers LIKE customers;
START TRANSACTION;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customers.csv'
INTO TABLE tmp_e360_customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`customer_id`, `customer_unique_id`, `customer_zip_code_prefix`, `customer_city`, `customer_state`, `geo_key`);
SHOW WARNINGS;
INSERT INTO customers (`customer_id`, `customer_unique_id`, `customer_zip_code_prefix`, `customer_city`, `customer_state`, `geo_key`)
SELECT s.`customer_id`, s.`customer_unique_id`, s.`customer_zip_code_prefix`, s.`customer_city`, s.`customer_state`, s.`geo_key` FROM tmp_e360_customers AS s
WHERE NOT EXISTS (SELECT 1 FROM customers AS d WHERE d.`customer_id` = s.`customer_id`);
COMMIT;
DROP TEMPORARY TABLE tmp_e360_customers;

-- sellers: expected 3,095 records
DROP TEMPORARY TABLE IF EXISTS tmp_e360_sellers;
CREATE TEMPORARY TABLE tmp_e360_sellers LIKE sellers;
START TRANSACTION;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/sellers.csv'
INTO TABLE tmp_e360_sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`seller_id`, `seller_zip_code_prefix`, `seller_city`, `seller_state`, `geo_key`);
SHOW WARNINGS;
INSERT INTO sellers (`seller_id`, `seller_zip_code_prefix`, `seller_city`, `seller_state`, `geo_key`)
SELECT s.`seller_id`, s.`seller_zip_code_prefix`, s.`seller_city`, s.`seller_state`, s.`geo_key` FROM tmp_e360_sellers AS s
WHERE NOT EXISTS (SELECT 1 FROM sellers AS d WHERE d.`seller_id` = s.`seller_id`);
COMMIT;
DROP TEMPORARY TABLE tmp_e360_sellers;

-- products: expected 32,951 records
DROP TEMPORARY TABLE IF EXISTS tmp_e360_products;
CREATE TEMPORARY TABLE tmp_e360_products LIKE products;
START TRANSACTION;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products.csv'
INTO TABLE tmp_e360_products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`product_id`, @v_product_category_name, @v_product_photos_qty, @v_product_weight_g, @v_product_length_cm, @v_product_height_cm, @v_product_width_cm, @v_product_name_length, @v_product_description_length, `product_category_english`)
SET `product_category_name` = NULLIF(@v_product_category_name, ''),
    `product_photos_qty` = NULLIF(@v_product_photos_qty, ''),
    `product_weight_g` = NULLIF(@v_product_weight_g, ''),
    `product_length_cm` = NULLIF(@v_product_length_cm, ''),
    `product_height_cm` = NULLIF(@v_product_height_cm, ''),
    `product_width_cm` = NULLIF(@v_product_width_cm, ''),
    `product_name_length` = NULLIF(@v_product_name_length, ''),
    `product_description_length` = NULLIF(@v_product_description_length, '');
SHOW WARNINGS;
INSERT INTO products (`product_id`, `product_category_name`, `product_photos_qty`, `product_weight_g`, `product_length_cm`, `product_height_cm`, `product_width_cm`, `product_name_length`, `product_description_length`, `product_category_english`)
SELECT s.`product_id`, s.`product_category_name`, s.`product_photos_qty`, s.`product_weight_g`, s.`product_length_cm`, s.`product_height_cm`, s.`product_width_cm`, s.`product_name_length`, s.`product_description_length`, s.`product_category_english` FROM tmp_e360_products AS s
WHERE NOT EXISTS (SELECT 1 FROM products AS d WHERE d.`product_id` = s.`product_id`);
COMMIT;
DROP TEMPORARY TABLE tmp_e360_products;

-- orders: expected 99,441 records
DROP TEMPORARY TABLE IF EXISTS tmp_e360_orders;
CREATE TEMPORARY TABLE tmp_e360_orders LIKE orders;
START TRANSACTION;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders.csv'
INTO TABLE tmp_e360_orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`order_id`, `customer_id`, `order_status`, `order_purchase_timestamp`, @v_order_approved_at, @v_order_delivered_carrier_date, @v_order_delivered_customer_date, `order_estimated_delivery_date`, `purchase_date`, `purchase_month`, @v_delivery_days, @v_delivery_delay_days, `delivery_performance`)
SET `order_approved_at` = NULLIF(@v_order_approved_at, ''),
    `order_delivered_carrier_date` = NULLIF(@v_order_delivered_carrier_date, ''),
    `order_delivered_customer_date` = NULLIF(@v_order_delivered_customer_date, ''),
    `delivery_days` = NULLIF(@v_delivery_days, ''),
    `delivery_delay_days` = NULLIF(@v_delivery_delay_days, '');
SHOW WARNINGS;
INSERT INTO orders (`order_id`, `customer_id`, `order_status`, `order_purchase_timestamp`, `order_approved_at`, `order_delivered_carrier_date`, `order_delivered_customer_date`, `order_estimated_delivery_date`, `purchase_date`, `purchase_month`, `delivery_days`, `delivery_delay_days`, `delivery_performance`)
SELECT s.`order_id`, s.`customer_id`, s.`order_status`, s.`order_purchase_timestamp`, s.`order_approved_at`, s.`order_delivered_carrier_date`, s.`order_delivered_customer_date`, s.`order_estimated_delivery_date`, s.`purchase_date`, s.`purchase_month`, s.`delivery_days`, s.`delivery_delay_days`, s.`delivery_performance` FROM tmp_e360_orders AS s
WHERE NOT EXISTS (SELECT 1 FROM orders AS d WHERE d.`order_id` = s.`order_id`);
COMMIT;
DROP TEMPORARY TABLE tmp_e360_orders;

-- order_items: expected 112,650 records
DROP TEMPORARY TABLE IF EXISTS tmp_e360_order_items;
CREATE TEMPORARY TABLE tmp_e360_order_items LIKE order_items;
START TRANSACTION;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_items.csv'
INTO TABLE tmp_e360_order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`order_id`, `order_item_id`, `product_id`, `seller_id`, `shipping_limit_date`, `price`, `freight_value`);
SHOW WARNINGS;
INSERT INTO order_items (`order_id`, `order_item_id`, `product_id`, `seller_id`, `shipping_limit_date`, `price`, `freight_value`)
SELECT s.`order_id`, s.`order_item_id`, s.`product_id`, s.`seller_id`, s.`shipping_limit_date`, s.`price`, s.`freight_value` FROM tmp_e360_order_items AS s
WHERE NOT EXISTS (SELECT 1 FROM order_items AS d WHERE d.`order_id` = s.`order_id` AND d.`order_item_id` = s.`order_item_id`);
COMMIT;
DROP TEMPORARY TABLE tmp_e360_order_items;

-- payments: expected 103,886 records
DROP TEMPORARY TABLE IF EXISTS tmp_e360_payments;
CREATE TEMPORARY TABLE tmp_e360_payments LIKE payments;
START TRANSACTION;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/payments.csv'
INTO TABLE tmp_e360_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`order_id`, `payment_sequential`, `payment_type`, `payment_installments`, `payment_value`);
SHOW WARNINGS;
INSERT INTO payments (`order_id`, `payment_sequential`, `payment_type`, `payment_installments`, `payment_value`)
SELECT s.`order_id`, s.`payment_sequential`, s.`payment_type`, s.`payment_installments`, s.`payment_value` FROM tmp_e360_payments AS s
WHERE NOT EXISTS (SELECT 1 FROM payments AS d WHERE d.`order_id` = s.`order_id` AND d.`payment_sequential` = s.`payment_sequential`);
COMMIT;
DROP TEMPORARY TABLE tmp_e360_payments;

-- reviews: expected 99,224 records
DROP TEMPORARY TABLE IF EXISTS tmp_e360_reviews;
CREATE TEMPORARY TABLE tmp_e360_reviews LIKE reviews;
START TRANSACTION;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/reviews.csv'
INTO TABLE tmp_e360_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`review_id`, `order_id`, `review_score`, @v_review_comment_title, @v_review_comment_message, `review_creation_date`, `review_answer_timestamp`)
SET `review_comment_title` = NULLIF(@v_review_comment_title, ''),
    `review_comment_message` = NULLIF(@v_review_comment_message, '');
SHOW WARNINGS;
INSERT INTO reviews (`review_id`, `order_id`, `review_score`, `review_comment_title`, `review_comment_message`, `review_creation_date`, `review_answer_timestamp`)
SELECT s.`review_id`, s.`order_id`, s.`review_score`, s.`review_comment_title`, s.`review_comment_message`, s.`review_creation_date`, s.`review_answer_timestamp` FROM tmp_e360_reviews AS s
WHERE NOT EXISTS (SELECT 1 FROM reviews AS d WHERE d.`review_id` = s.`review_id` AND d.`order_id` = s.`order_id`);
COMMIT;
DROP TEMPORARY TABLE tmp_e360_reviews;

-- Final validation: every row should show MATCH.
SELECT table_name, expected_rows, actual_rows,
       CASE WHEN actual_rows = expected_rows THEN 'MATCH' ELSE 'CHECK' END AS status
FROM (
SELECT 'category_translation' AS table_name, 71 AS expected_rows, COUNT(*) AS actual_rows FROM category_translation
UNION ALL
SELECT 'geolocation_lookup' AS table_name, 19019 AS expected_rows, COUNT(*) AS actual_rows FROM geolocation_lookup
UNION ALL
SELECT 'customers' AS table_name, 99441 AS expected_rows, COUNT(*) AS actual_rows FROM customers
UNION ALL
SELECT 'sellers' AS table_name, 3095 AS expected_rows, COUNT(*) AS actual_rows FROM sellers
UNION ALL
SELECT 'products' AS table_name, 32951 AS expected_rows, COUNT(*) AS actual_rows FROM products
UNION ALL
SELECT 'orders' AS table_name, 99441 AS expected_rows, COUNT(*) AS actual_rows FROM orders
UNION ALL
SELECT 'order_items' AS table_name, 112650 AS expected_rows, COUNT(*) AS actual_rows FROM order_items
UNION ALL
SELECT 'payments' AS table_name, 103886 AS expected_rows, COUNT(*) AS actual_rows FROM payments
UNION ALL
SELECT 'reviews' AS table_name, 99224 AS expected_rows, COUNT(*) AS actual_rows FROM reviews
) AS counts;
