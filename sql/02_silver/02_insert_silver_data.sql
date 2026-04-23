SET SESSION sql_mode = '';
USE olist_silver;

-- ------------------------------------------------------------
-- 1. orders_fact
--    - Cast all timestamps to DATETIME
--    - Compute delivery_days (actual days taken)
--    - Compute estimated_delivery_days (what was promised)
--    - Flag is_late (1 if delivered after estimated date)
--    - Compute days_late (how many days over, 0 if on time)
-- ------------------------------------------------------------
USE olist_silver;

INSERT INTO orders_fact
SELECT
    order_id,
    customer_id,
    order_status,
    NULLIF(STR_TO_DATE(NULLIF(order_purchase_timestamp,''),      '%Y-%m-%d %H:%i:%s'), '0000-00-00 00:00:00'),
    NULLIF(STR_TO_DATE(NULLIF(order_approved_at,''),             '%Y-%m-%d %H:%i:%s'), '0000-00-00 00:00:00'),
    NULLIF(STR_TO_DATE(NULLIF(order_delivered_carrier_date,''),  '%Y-%m-%d %H:%i:%s'), '0000-00-00 00:00:00'),
    NULLIF(STR_TO_DATE(NULLIF(order_delivered_customer_date,''), '%Y-%m-%d %H:%i:%s'), '0000-00-00 00:00:00'),
    NULLIF(STR_TO_DATE(NULLIF(order_estimated_delivery_date,''), '%Y-%m-%d %H:%i:%s'), '0000-00-00 00:00:00'),

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date != ''
        THEN DATEDIFF(
            STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(order_purchase_timestamp,      '%Y-%m-%d %H:%i:%s')
        )
        ELSE NULL
    END,

    CASE
        WHEN order_estimated_delivery_date IS NOT NULL
         AND order_estimated_delivery_date != ''
        THEN DATEDIFF(
            STR_TO_DATE(order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(order_purchase_timestamp,      '%Y-%m-%d %H:%i:%s')
        )
        ELSE NULL
    END,

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date != ''
         AND STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s')
           > STR_TO_DATE(order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s')
        THEN 1
        ELSE 0
    END,

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date != ''
         AND STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s')
           > STR_TO_DATE(order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s')
        THEN DATEDIFF(
            STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s'),
            STR_TO_DATE(order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s')
        )
        ELSE 0
    END

FROM olist_bronze.orders_raw;


-- ------------------------------------------------------------
-- 2. order_items_clean
--    - Cast order_item_id to INT
--    - Cast price and freight_value to DECIMAL
-- ------------------------------------------------------------
INSERT INTO order_items_clean
SELECT
    order_id,
    CAST(order_item_id   AS UNSIGNED),
    product_id,
    seller_id,
    STR_TO_DATE(shipping_limit_date, '%Y-%m-%d %H:%i:%s'),
    CAST(price           AS DECIMAL(10,2)),
    CAST(freight_value   AS DECIMAL(10,2))
FROM olist_bronze.order_items_raw;


-- ------------------------------------------------------------
-- 3. order_payments_clean
--    - Cast numerics to proper types
-- ------------------------------------------------------------
INSERT INTO order_payments_clean
SELECT
    order_id,
    CAST(payment_sequential    AS UNSIGNED),
    payment_type,
    CAST(payment_installments  AS UNSIGNED),
    CAST(payment_value         AS DECIMAL(10,2))
FROM olist_bronze.order_payments_raw;


-- ------------------------------------------------------------
-- 4. order_reviews_clean
--    - Cast review_score to INT
--    - Cast timestamps to DATETIME
--    - TRIM whitespace from text fields
-- ------------------------------------------------------------
INSERT INTO order_reviews_clean
SELECT
    review_id,
    order_id,
    CAST(review_score AS UNSIGNED),
    TRIM(review_comment_title),
    TRIM(review_comment_message),
    STR_TO_DATE(review_creation_date,    '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(review_answer_timestamp, '%Y-%m-%d %H:%i:%s')
FROM olist_bronze.order_reviews_raw;


-- ------------------------------------------------------------
-- 5. customers_clean
--    - Join geolocation on zip code prefix
--    - Use AVG lat/lng per zip (geolocation has duplicates)
-- ------------------------------------------------------------
INSERT INTO customers_clean
SELECT
    c.customer_id,
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,
    g.avg_lat,
    g.avg_lng
FROM olist_bronze.customers_raw c
LEFT JOIN (
    SELECT
        geolocation_zip_code_prefix,
        AVG(CAST(geolocation_lat AS DECIMAL(18,6))) AS avg_lat,
        AVG(CAST(geolocation_lng AS DECIMAL(18,6))) AS avg_lng
    FROM olist_bronze.geolocation_raw
    GROUP BY geolocation_zip_code_prefix
) g ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix;


-- ------------------------------------------------------------
-- 6. sellers_clean
--    - Same geo join as customers
-- ------------------------------------------------------------
INSERT INTO sellers_clean
SELECT
    s.seller_id,
    s.seller_zip_code_prefix,
    s.seller_city,
    s.seller_state,
    g.avg_lat,
    g.avg_lng
FROM olist_bronze.sellers_raw s
LEFT JOIN (
    SELECT
        geolocation_zip_code_prefix,
        AVG(CAST(geolocation_lat AS DECIMAL(18,6))) AS avg_lat,
        AVG(CAST(geolocation_lng AS DECIMAL(18,6))) AS avg_lng
    FROM olist_bronze.geolocation_raw
    GROUP BY geolocation_zip_code_prefix
) g ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix;


-- ------------------------------------------------------------
-- 7. products_clean
--    - Join translation table to get English category name
--    - TRIM \r from English names (Windows line ending artifact)
--    - NULLIF empty strings so they show as NULL not ''
-- ------------------------------------------------------------
INSERT INTO products_clean
SELECT
    p.product_id,
    NULLIF(TRIM(p.product_category_name), '')        AS product_category_name_pt,
    NULLIF(TRIM(REPLACE(
        t.product_category_name_english, '\r', ''
    )), '')                                          AS product_category_name_en,
    NULLIF(p.product_name_length, '')                AS product_name_length,
    NULLIF(p.product_description_length, '')         AS product_description_length,
    NULLIF(p.product_photos_qty, '')                 AS product_photos_qty,
    NULLIF(p.product_weight_g, '')                   AS product_weight_g,
    NULLIF(p.product_length_cm, '')                  AS product_length_cm,
    NULLIF(p.product_height_cm, '')                  AS product_height_cm,
    NULLIF(p.product_width_cm, '')                   AS product_width_cm
FROM olist_bronze.products_raw p
LEFT JOIN olist_bronze.product_category_name_translation_raw t
    ON TRIM(p.product_category_name) = TRIM(t.product_category_name);