-- =====================================
-- Step 6 - Data Transformation
-- =====================================

-- Tujuan:
-- Membuat calculated fields dan agregasi bisnis dari data yang sudah
-- bersih dan tervalidasi, mencakup Sales, Delivery, Review, Category,
-- Payment, dan Seller Performance.

-- Input:
-- orders, order_items, order_payments, order_reviews_clean,
-- products_clean, sellers, category_translation


-- Query 1: Sales Performance - KPI Dasar
SELECT 
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customer_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(AVG(oi.price + oi.freight_value), 2) AS avg_item_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

-- Hasil:
-- 96478 order delivered, total_revenue 15419773.75, avg_item_value 139.93.


-- Query 2: Revenue per Bulan (Trend)
SELECT 
    strftime(o.order_purchase_timestamp, '%Y-%m') AS bulan,
    COUNT(DISTINCT o.order_id) AS jumlah_order,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY bulan
ORDER BY bulan;

-- Hasil:
-- Trend naik dari 2016-10 hingga puncak di 2017-11 (7289 order),
-- kemudian relatif stabil di 6000-7000 order/bulan hingga 2018-08.
-- 2016-09 dan 2016-12 hanya memiliki 1 order (data awal platform,
-- tidak representatif untuk analisis tren).


-- Query 3: Delivery Performance
SELECT 
    ROUND(AVG(DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date)), 1) AS avg_delivery_days,
    ROUND(AVG(DATE_DIFF('day', order_delivered_customer_date, order_estimated_delivery_date)), 1) AS avg_days_vs_estimate,
    COUNT(*) FILTER (WHERE order_delivered_customer_date <= order_estimated_delivery_date) AS on_time_count,
    COUNT(*) AS total_delivered,
    ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date <= order_estimated_delivery_date) / COUNT(*), 2) AS on_time_percentage
FROM orders
WHERE order_status = 'delivered' 
  AND order_delivered_customer_date IS NOT NULL;

-- Hasil:
-- avg_delivery_days 12.5, on_time_percentage 91.89% (88644 dari 96470).
-- Catatan: filter ganda (status + tanggal not null) sesuai standar Step 4.


-- Query 4: Korelasi Delivery Time vs Review Score
SELECT 
    r.review_score,
    COUNT(*) AS jumlah_order,
    ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 1) AS avg_delivery_days
FROM orders o
JOIN order_reviews_clean r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY r.review_score
ORDER BY r.review_score DESC;

-- Hasil (INSIGHT UTAMA):
-- Hubungan linear jelas antara delivery time dan review score:
-- score 5 -> 10.6 hari, score 4 -> 12.2 hari, score 3 -> 14.2 hari,
-- score 2 -> 16.6 hari, score 1 -> 21.3 hari. Order dengan rating
-- terendah butuh waktu pengiriman hampir 2x lebih lama dibanding
-- rating tertinggi.


-- Query 5: Revenue per Kategori Produk
SELECT 
    COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
    COUNT(*) AS jumlah_item,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_price
FROM order_items oi
JOIN products_clean p ON oi.product_id = p.product_id
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 15;

-- Hasil:
-- Top 3 kategori: health_beauty (1233131.72), watches_gifts (1166176.98),
-- bed_bath_table (1023434.76). Terdapat variasi signifikan antar kategori,
-- berbeda dari distribusi merata pada dataset sintetis project pertama.


-- Query 6: Payment Behavior
SELECT 
    payment_type,
    COUNT(*) AS jumlah_transaksi,
    ROUND(AVG(payment_installments), 1) AS avg_installments,
    ROUND(SUM(payment_value), 2) AS total_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_value DESC;

-- Hasil:
-- credit_card mendominasi (76795 transaksi, avg 3.5 installments,
-- total 12542084.19), diikuti boleto, voucher, debit_card, not_defined.


-- Query 7: Seller Performance - Metrik Dasar
CREATE TABLE seller_performance AS
SELECT 
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS jumlah_order,
    COUNT(*) AS jumlah_item_terjual,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_price_per_item,
    ROUND(SUM(oi.freight_value), 2) AS total_freight
FROM order_items oi
JOIN sellers s ON oi.seller_id = s.seller_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_city, s.seller_state;

-- Hasil:
-- Tabel seller_performance berhasil dibuat, 1 baris per seller aktif.


-- Query 8: Gabungkan dengan Review Score per Seller
CREATE TABLE seller_performance_full AS
SELECT 
    sp.*,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    COUNT(DISTINCT r.order_id) AS jumlah_review
FROM seller_performance sp
LEFT JOIN order_items oi ON sp.seller_id = oi.seller_id
LEFT JOIN order_reviews_clean r ON oi.order_id = r.order_id
GROUP BY sp.seller_id, sp.seller_city, sp.seller_state, sp.jumlah_order, 
         sp.jumlah_item_terjual, sp.total_revenue, sp.avg_price_per_item, sp.total_freight;

-- Hasil:
-- Tabel seller_performance_full berhasil dibuat dengan tambahan kolom
-- avg_review_score dan jumlah_review per seller.


-- Query 9: Top 10 Seller by Revenue
SELECT seller_id, seller_city, seller_state, jumlah_order, total_revenue, avg_review_score
FROM seller_performance_full
ORDER BY total_revenue DESC
LIMIT 10;

-- Hasil:
-- Seller tertinggi (kota Guariba, SP) memiliki 1124 order dengan revenue
-- 226987.93 - bukan yang order terbanyak, mengindikasikan strategi
-- average price per item lebih tinggi dibanding seller lain.


-- Query 10: Validasi Risk Assumption - Volume Order vs Stabilitas Rating
SELECT 
    CASE 
        WHEN jumlah_order = 1 THEN '1 order'
        WHEN jumlah_order BETWEEN 2 AND 5 THEN '2-5 order'
        WHEN jumlah_order BETWEEN 6 AND 20 THEN '6-20 order'
        WHEN jumlah_order BETWEEN 21 AND 100 THEN '21-100 order'
        ELSE '100+ order'
    END AS kategori_volume,
    COUNT(*) AS jumlah_seller,
    ROUND(AVG(avg_review_score), 2) AS avg_rating_kategori,
    ROUND(STDDEV(avg_review_score), 2) AS std_rating_kategori
FROM seller_performance_full
WHERE avg_review_score IS NOT NULL
GROUP BY kategori_volume
ORDER BY MIN(jumlah_order);

-- Hasil (KONFIRMASI HIPOTESIS dari Business Understanding):
-- Standard deviation rating menurun konsisten seiring naiknya volume
-- order: 1 order -> std 1.38, 2-5 order -> 0.88, 6-20 order -> 0.59,
-- 21-100 order -> 0.36, 100+ order -> 0.29. Penurunan hampir 5x lipat,
-- membuktikan seller bervolume rendah memiliki rating tidak stabil.


-- Query 11: Contoh Konkret Seller Volume Rendah dengan Rating Ekstrem
SELECT seller_id, seller_city, jumlah_order, avg_review_score
FROM seller_performance_full
WHERE jumlah_order <= 3 AND (avg_review_score = 5.0 OR avg_review_score = 1.0)
ORDER BY jumlah_order, avg_review_score
LIMIT 10;

-- Hasil:
-- Ditemukan banyak seller dengan hanya 1 order dan rating 1.0 -
-- mengonfirmasi bahwa 1 pengalaman buruk langsung menjatuhkan rating
-- ke titik terendah tanpa ada "buffer" dari review lain.


-- Output:
-- seller_performance (metrik dasar per seller)
-- seller_performance_full (metrik + rating rata-rata per seller)
-- Ringkasan metrik Sales, Delivery, Category, Payment Performance

-- Kesimpulan:
-- Transformasi menghasilkan insight utama berupa korelasi kuat antara
-- delivery time dan review score, serta validasi statistik terhadap
-- risk assumption soal ketidakstabilan rating seller bervolume rendah.
-- Data siap dilanjutkan ke Step 7 - Exploratory Data Analysis.
