-- ============================================================
-- OLIST MEDALLION ARCHITECTURE
-- Layer: Bronze (raw ingestion)
-- Schema: olist_bronze
-- Rule: No transformations. All columns stored as-received.
-- ============================================================

USE olist_bronze;

-- ------------------------------------------------------------
-- 1. Orders
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS orders_raw (
    order_id                          VARCHAR(50),
    customer_id                       VARCHAR(50),
    order_status                      VARCHAR(20),
    order_purchase_timestamp          VARCHAR(30),
    order_approved_at                 VARCHAR(30),
    order_delivered_carrier_date      VARCHAR(30),
    order_delivered_customer_date     VARCHAR(30),
    order_estimated_delivery_date     VARCHAR(30)
);

-- ------------------------------------------------------------
-- 2. Order items
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_items_raw (
    order_id               VARCHAR(50),
    order_item_id          VARCHAR(10),
    product_id             VARCHAR(50),
    seller_id              VARCHAR(50),
    shipping_limit_date    VARCHAR(30),
    price                  VARCHAR(20),
    freight_value          VARCHAR(20)
);

-- ------------------------------------------------------------
-- 3. Order payments
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_payments_raw (
    order_id                VARCHAR(50),
    payment_sequential      VARCHAR(10),
    payment_type            VARCHAR(30),
    payment_installments    VARCHAR(10),
    payment_value           VARCHAR(20)
);

-- ------------------------------------------------------------
-- 4. Order reviews
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_reviews_raw (
    review_id                   VARCHAR(50),
    order_id                    VARCHAR(50),
    review_score                VARCHAR(5),
    review_comment_title        VARCHAR(255),
    review_comment_message      TEXT,
    review_creation_date        VARCHAR(30),
    review_answer_timestamp     VARCHAR(30)
);

-- ------------------------------------------------------------
-- 5. Customers
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS customers_raw (
    customer_id                    VARCHAR(50),
    customer_unique_id             VARCHAR(50),
    customer_zip_code_prefix       VARCHAR(10),
    customer_city                  VARCHAR(100),
    customer_state                 VARCHAR(5)
);

-- ------------------------------------------------------------
-- 6. Sellers
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sellers_raw (
    seller_id                  VARCHAR(50),
    seller_zip_code_prefix     VARCHAR(10),
    seller_city                VARCHAR(100),
    seller_state               VARCHAR(5)
);

-- ------------------------------------------------------------
-- 7. Products
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS products_raw (
    product_id                      VARCHAR(50),
    product_category_name           VARCHAR(100),
    product_name_length             VARCHAR(10),
    product_description_length      VARCHAR(10),
    product_photos_qty              VARCHAR(10),
    product_weight_g                VARCHAR(10),
    product_length_cm               VARCHAR(10),
    product_height_cm               VARCHAR(10),
    product_width_cm                VARCHAR(10)
);

-- ------------------------------------------------------------
-- 8. Geolocation
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS geolocation_raw (
    geolocation_zip_code_prefix    VARCHAR(10),
    geolocation_lat                VARCHAR(20),
    geolocation_lng                VARCHAR(20),
    geolocation_city               VARCHAR(100),
    geolocation_state              VARCHAR(5)
);

-- ------------------------------------------------------------
-- 9. Product category name translation
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS product_category_name_translation_raw (
    product_category_name            VARCHAR(100),
    product_category_name_english    VARCHAR(100)
);