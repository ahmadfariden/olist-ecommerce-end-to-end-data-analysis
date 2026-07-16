-- =====================================
-- Step 8 - Analytical Dataset Creation
-- =====================================

-- Tujuan:
-- Membangun tabel-tabel analitis final yang siap digunakan langsung
-- di Power BI, mencakup level order, bulanan, kategori, geografis,
-- dan customer.

-- Input:
-- orders, customers, order_items, products_clean, category_translation,
-- order_reviews_clean, seller_performance_full (dari Step 6)


-- Query 1: Analytical Table - Order Level (Master Table)
CREATE TABLE analytical_orders AS
SELECT 
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_state,
    c.customer_city,
    o.order_purchase_timestamp,
    DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month,
    dayname(o.order_purchase_timestamp) AS order_day_name,
    o.order_delivered_customer_date,
    DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date) AS delivery_days,
    CASE WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date 
         THEN TRUE ELSE FALSE END AS is_on_time,
    r.review_score,
    r.review_comment_message,
    LENGTH(r.review_comment_message) AS review_comment_length
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_reviews_clean r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL;

-- Hasil:
-- Tabel analytical_orders berhasil dibuat, 1 baris per order delivered
-- (~96470 baris), menjadi tabel master untuk dashboard Executive
-- Summary dan Delivery Performance.


-- Query 2: Analytical Table - Monthly Sales
CREATE TABLE analytical_monthly_sales AS
SELECT 
    DATE_TRUNC('month', o.order_purchase_timestamp) AS bulan,
    COUNT(DISTINCT o.order_id) AS jumlah_order,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(AVG(oi.price + oi.freight_value), 2) AS avg_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY bulan;

-- Hasil:
-- Tabel analytical_monthly_sales berhasil dibuat, digunakan untuk
-- dashboard trend revenue bulanan.


-- Query 3: Analytical Table - Category Performance
CREATE TABLE analytical_category_performance AS
SELECT 
    COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
    COUNT(*) AS jumlah_item,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_price,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM order_items oi
JOIN products_clean p ON oi.product_id = p.product_id
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
JOIN orders o ON oi.order_id = o.order_id
LEFT JOIN order_reviews_clean r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY category;

-- Hasil:
-- Tabel analytical_category_performance berhasil dibuat, digunakan
-- untuk dashboard Product & Category Performance.


-- Query 4: Analytical Table - State/Geographic Performance
CREATE TABLE analytical_state_performance AS
SELECT 
    c.customer_state,
    COUNT(*) AS jumlah_order,
    ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 1) AS avg_delivery_days,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    ROUND(100.0 * COUNT(*) FILTER (WHERE o.order_delivered_customer_date <= o.order_estimated_delivery_date) / COUNT(*), 2) AS on_time_percentage
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_reviews_clean r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state;

-- Hasil:
-- Tabel analytical_state_performance berhasil dibuat, digunakan untuk
-- dashboard Geographic Analysis.


-- Query 5: Analytical Table - Customer Segment
CREATE TABLE analytical_customer AS
SELECT 
    c.customer_unique_id,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS jumlah_order,
    CASE WHEN COUNT(DISTINCT o.order_id) = 1 THEN 'One-time Buyer' ELSE 'Repeat Customer' END AS customer_type,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_spending,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN order_reviews_clean r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id, c.customer_state;

-- Hasil:
-- Tabel analytical_customer berhasil dibuat, digunakan untuk dashboard
-- Customer Segmentation (One-time Buyer vs Repeat Customer).


-- Query 6: Export Seluruh Tabel Analitis ke CSV
COPY analytical_orders TO 'export/analytical_orders.csv' (HEADER, DELIMITER ',');
COPY analytical_monthly_sales TO 'export/analytical_monthly_sales.csv' (HEADER, DELIMITER ',');
COPY analytical_category_performance TO 'export/analytical_category_performance.csv' (HEADER, DELIMITER ',');
COPY analytical_state_performance TO 'export/analytical_state_performance.csv' (HEADER, DELIMITER ',');
COPY analytical_customer TO 'export/analytical_customer.csv' (HEADER, DELIMITER ',');
COPY seller_performance_full TO 'export/seller_performance_full.csv' (HEADER, DELIMITER ',');

-- Hasil:
-- Seluruh 6 file CSV berhasil diekspor ke folder export/, ukuran
-- proporsional terhadap granularitas masing-masing tabel (terbesar:
-- analytical_orders 20913 KB, terkecil: analytical_monthly_sales dan
-- analytical_state_performance masing-masing 1 KB).


-- Output:
-- 6 file CSV siap diimpor ke Power BI: analytical_orders,
-- analytical_monthly_sales, analytical_category_performance,
-- analytical_state_performance, analytical_customer,
-- seller_performance_full.

-- Kesimpulan:
-- Seluruh tabel analitis berhasil dibangun dan diekspor tanpa error.
-- Setiap tabel dirancang agar siap pakai langsung di Power BI tanpa
-- memerlukan transformasi tambahan. Data siap dilanjutkan ke Step 9 -
-- Visualization & Dashboard Development.
