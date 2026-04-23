USE olist_gold;

-- ------------------------------------------------------------
-- 1. Monthly revenue
-- ------------------------------------------------------------
INSERT INTO monthly_revenue
SELECT
    YEAR(o.order_purchase_timestamp)                        AS order_year,
    MONTH(o.order_purchase_timestamp)                       AS order_month,
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')        AS order_year_month,
    ROUND(SUM(i.price + i.freight_value), 2)                AS total_revenue,
    COUNT(DISTINCT o.order_id)                              AS order_count,
    ROUND(SUM(i.price + i.freight_value)
          / COUNT(DISTINCT o.order_id), 2)                  AS avg_order_value,
    COUNT(DISTINCT o.customer_id)                           AS unique_customers
FROM olist_silver.orders_fact o
JOIN olist_silver.order_items_clean i
    ON o.order_id = i.order_id
WHERE o.order_status NOT IN ('cancelled', 'unavailable')
  AND o.order_purchase_timestamp IS NOT NULL
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp),
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY order_year, order_month;


-- ------------------------------------------------------------
-- 2. Category sales
-- ------------------------------------------------------------
INSERT INTO category_sales
SELECT
    COALESCE(p.product_category_name_en, 'uncategorized')  AS product_category_en,
    ROUND(SUM(i.price + i.freight_value), 2)               AS total_revenue,
    COUNT(i.order_item_id)                                 AS units_sold,
    COUNT(DISTINCT i.order_id)                             AS order_count,
    ROUND(AVG(i.price), 2)                                 AS avg_price,
    ROUND(AVG(r.review_score), 2)                          AS avg_review_score
FROM olist_silver.order_items_clean i
JOIN olist_silver.products_clean p
    ON i.product_id = p.product_id
JOIN olist_silver.orders_fact o
    ON i.order_id = o.order_id
LEFT JOIN olist_silver.order_reviews_clean r
    ON o.order_id = r.order_id
WHERE o.order_status NOT IN ('cancelled', 'unavailable')
GROUP BY COALESCE(p.product_category_name_en, 'uncategorized')
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 3. Seller performance
-- ------------------------------------------------------------
INSERT INTO seller_performance
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(SUM(i.price + i.freight_value), 2)               AS total_revenue,
    COUNT(DISTINCT i.order_id)                             AS total_orders,
    ROUND(AVG(r.review_score), 2)                          AS avg_review_score,
    ROUND(
        SUM(CASE WHEN o.is_late = 0 THEN 1 ELSE 0 END)
        / COUNT(DISTINCT o.order_id) * 100, 2
    )                                                      AS on_time_delivery_rate,
    ROUND(AVG(o.delivery_days), 2)                         AS avg_delivery_days
FROM olist_silver.order_items_clean i
JOIN olist_silver.sellers_clean s
    ON i.seller_id = s.seller_id
JOIN olist_silver.orders_fact o
    ON i.order_id = o.order_id
LEFT JOIN olist_silver.order_reviews_clean r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 4. Delivery performance by state
-- ------------------------------------------------------------
INSERT INTO delivery_performance
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id)                             AS total_orders,
    ROUND(AVG(o.delivery_days), 2)                         AS avg_delivery_days,
    ROUND(AVG(o.estimated_delivery_days), 2)               AS avg_estimated_days,
    SUM(o.is_late)                                         AS late_order_count,
    ROUND(SUM(o.is_late)
          / COUNT(DISTINCT o.order_id) * 100, 2)           AS late_delivery_rate,
    ROUND(AVG(CASE WHEN o.is_late = 1
                   THEN o.days_late ELSE 0 END), 2)        AS avg_days_late
FROM olist_silver.orders_fact o
JOIN olist_silver.customers_clean c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.delivery_days IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_delivery_rate DESC;


-- ------------------------------------------------------------
-- 5. Customer RFM segmentation
--    Reference date: 2018-10-17 (day after last order in dataset)
-- ------------------------------------------------------------
INSERT INTO customer_rfm
WITH rfm_base AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        DATEDIFF('2018-10-17', MAX(o.order_purchase_timestamp)) AS recency_days,
        COUNT(DISTINCT o.order_id)                              AS frequency,
        ROUND(SUM(i.price + i.freight_value), 2)               AS monetary
    FROM olist_silver.orders_fact o
    JOIN olist_silver.customers_clean c
        ON o.customer_id = c.customer_id
    JOIN olist_silver.order_items_clean i
        ON o.order_id = i.order_id
    WHERE o.order_status NOT IN ('cancelled', 'unavailable')
    GROUP BY c.customer_unique_id, c.customer_state
),
rfm_scored AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC)      AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)       AS m_score
    FROM rfm_base
)
SELECT
    customer_unique_id,
    customer_state,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score)                   AS rfm_score,
    CASE
        WHEN (r_score + f_score + m_score) >= 13
            THEN 'Champions'
        WHEN (r_score + f_score + m_score) >= 10
            THEN 'Loyal'
        WHEN r_score >= 4
         AND (f_score + m_score) <= 4
            THEN 'New customers'
        WHEN r_score <= 2
         AND f_score >= 3
            THEN 'At risk'
        WHEN (r_score + f_score + m_score) <= 5
            THEN 'Lost'
        ELSE 'Potential'
    END                                             AS rfm_segment
FROM rfm_scored;


-- ------------------------------------------------------------
-- 6. Payment summary
-- ------------------------------------------------------------
INSERT INTO payment_summary
WITH totals AS (
    SELECT SUM(payment_value) AS grand_total
    FROM olist_silver.order_payments_clean
)
SELECT
    p.payment_type,
    COUNT(*)                                               AS total_transactions,
    ROUND(SUM(p.payment_value), 2)                        AS total_revenue,
    ROUND(AVG(p.payment_installments), 2)                 AS avg_installments,
    ROUND(SUM(p.payment_value)
          / t.grand_total * 100, 2)                       AS pct_of_total
FROM olist_silver.order_payments_clean p
CROSS JOIN totals t
GROUP BY p.payment_type, t.grand_total
ORDER BY total_revenue DESC;