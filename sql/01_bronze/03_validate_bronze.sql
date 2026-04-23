USE olist_bronze;

-- Row counts (expected numbers shown in comments)
SELECT 'orders_raw'                         AS table_name, COUNT(*) AS row_count FROM orders_raw
UNION ALL
SELECT 'order_items_raw',                                  COUNT(*) FROM order_items_raw
UNION ALL
SELECT 'order_payments_raw',                               COUNT(*) FROM order_payments_raw
UNION ALL
SELECT 'order_reviews_raw',                                COUNT(*) FROM order_reviews_raw
UNION ALL
SELECT 'customers_raw',                                    COUNT(*) FROM customers_raw
UNION ALL
SELECT 'sellers_raw',                                      COUNT(*) FROM sellers_raw
UNION ALL
SELECT 'products_raw',                                     COUNT(*) FROM products_raw
UNION ALL
SELECT 'geolocation_raw',                                  COUNT(*) FROM geolocation_raw
UNION ALL
SELECT 'product_category_name_translation_raw',            COUNT(*) FROM product_category_name_translation_raw;

-- Quick spot check on orders
SELECT * FROM orders_raw LIMIT 5;

-- Confirm timestamps loaded as text
SELECT order_purchase_timestamp FROM orders_raw LIMIT 3;