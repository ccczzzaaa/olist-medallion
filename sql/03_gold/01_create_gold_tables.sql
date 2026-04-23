-- ============================================================
-- OLIST MEDALLION ARCHITECTURE
-- Layer: Gold (business-ready aggregates)
-- Schema: olist_gold
-- Rule: Pre-aggregated, dashboard-ready, no raw data
-- ============================================================

USE olist_gold;

-- ------------------------------------------------------------
-- 1. Monthly revenue
--    Powers: revenue trend line chart
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS monthly_revenue (
    order_year          INT,
    order_month         INT,
    order_year_month    VARCHAR(7),
    total_revenue       DECIMAL(12,2),
    order_count         INT,
    avg_order_value     DECIMAL(10,2),
    unique_customers    INT
);

-- ------------------------------------------------------------
-- 2. Product category sales
--    Powers: category bar chart
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS category_sales (
    product_category_en     VARCHAR(100),
    total_revenue           DECIMAL(12,2),
    units_sold              INT,
    order_count             INT,
    avg_price               DECIMAL(10,2),
    avg_review_score        DECIMAL(4,2)
);

-- ------------------------------------------------------------
-- 3. Seller performance
--    Powers: seller KPI scorecard table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS seller_performance (
    seller_id               VARCHAR(50),
    seller_city             VARCHAR(100),
    seller_state            VARCHAR(5),
    total_revenue           DECIMAL(12,2),
    total_orders            INT,
    avg_review_score        DECIMAL(4,2),
    on_time_delivery_rate   DECIMAL(5,2),
    avg_delivery_days       DECIMAL(6,2)
);

-- ------------------------------------------------------------
-- 4. Delivery performance by state
--    Powers: Brazil geo map
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS delivery_performance (
    customer_state          VARCHAR(5),
    total_orders            INT,
    avg_delivery_days       DECIMAL(6,2),
    avg_estimated_days      DECIMAL(6,2),
    late_order_count        INT,
    late_delivery_rate      DECIMAL(5,2),
    avg_days_late           DECIMAL(6,2)
);

-- ------------------------------------------------------------
-- 5. Customer RFM segmentation
--    Powers: RFM scatter plot
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS customer_rfm (
    customer_unique_id      VARCHAR(50),
    customer_state          VARCHAR(5),
    recency_days            INT,
    frequency               INT,
    monetary                DECIMAL(12,2),
    r_score                 INT,
    f_score                 INT,
    m_score                 INT,
    rfm_score               INT,
    rfm_segment             VARCHAR(20)
);

-- ------------------------------------------------------------
-- 6. Payment methods summary
--    Powers: payment type donut / bar chart
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS payment_summary (
    payment_type            VARCHAR(30),
    total_transactions      INT,
    total_revenue           DECIMAL(12,2),
    avg_installments        DECIMAL(4,2),
    pct_of_total            DECIMAL(5,2)
);