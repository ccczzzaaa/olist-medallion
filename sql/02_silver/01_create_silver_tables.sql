-- ============================================================
-- OLIST MEDALLION ARCHITECTURE
-- Layer: Silver (cleaned & joined)
-- Schema: olist_silver
-- Rule: Cast types, handle nulls, join related tables,
--       flag business logic (late delivery, etc.)
-- ============================================================

USE olist_silver;

-- ------------------------------------------------------------
-- 1. Orders fact (core table — everything joins here)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS orders_fact (
    order_id                          VARCHAR(50)  PRIMARY KEY,
    customer_id                       VARCHAR(50),
    order_status                      VARCHAR(20),
    order_purchase_timestamp          DATETIME,
    order_approved_at                 DATETIME,
    order_delivered_carrier_date      DATETIME,
    order_delivered_customer_date     DATETIME,
    order_estimated_delivery_date     DATETIME,
    delivery_days                     INT,
    estimated_delivery_days           INT,
    is_late                           TINYINT(1),
    days_late                         INT
);

-- ------------------------------------------------------------
-- 2. Order items (cleaned, with price as DECIMAL)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_items_clean (
    order_id              VARCHAR(50),
    order_item_id         INT,
    product_id            VARCHAR(50),
    seller_id             VARCHAR(50),
    shipping_limit_date   DATETIME,
    price                 DECIMAL(10,2),
    freight_value         DECIMAL(10,2)
);

-- ------------------------------------------------------------
-- 3. Order payments (cleaned)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_payments_clean (
    order_id                VARCHAR(50),
    payment_sequential      INT,
    payment_type            VARCHAR(30),
    payment_installments    INT,
    payment_value           DECIMAL(10,2)
);

-- ------------------------------------------------------------
-- 4. Order reviews (cleaned, trimmed)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_reviews_clean (
    review_id                   VARCHAR(50),
    order_id                    VARCHAR(50),
    review_score                INT,
    review_comment_title        VARCHAR(255),
    review_comment_message      TEXT,
    review_creation_date        DATETIME,
    review_answer_timestamp     DATETIME
);

-- ------------------------------------------------------------
-- 5. Customers (cleaned, with geo joined in)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS customers_clean (
    customer_id               VARCHAR(50) PRIMARY KEY,
    customer_unique_id        VARCHAR(50),
    customer_zip_code_prefix  VARCHAR(10),
    customer_city             VARCHAR(100),
    customer_state            VARCHAR(5),
    geolocation_lat           DECIMAL(18,6),
    geolocation_lng           DECIMAL(18,6)
);

-- ------------------------------------------------------------
-- 6. Sellers (cleaned, with geo joined in)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sellers_clean (
    seller_id                 VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix    VARCHAR(10),
    seller_city               VARCHAR(100),
    seller_state              VARCHAR(5),
    geolocation_lat           DECIMAL(18,6),
    geolocation_lng           DECIMAL(18,6)
);

-- ------------------------------------------------------------
-- 7. Products (cleaned, category translated to English)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS products_clean (
    product_id                      VARCHAR(50) PRIMARY KEY,
    product_category_name_pt        VARCHAR(100),
    product_category_name_en        VARCHAR(100),
    product_name_length             INT,
    product_description_length      INT,
    product_photos_qty              INT,
    product_weight_g                INT,
    product_length_cm               INT,
    product_height_cm               INT,
    product_width_cm                INT
);