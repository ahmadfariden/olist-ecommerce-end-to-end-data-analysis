-- =====================================
-- Step 3 - Data Profiling
-- =====================================

-- Tujuan:
-- Mengidentifikasi permasalahan kualitas data (missing values, duplikat,
-- inkonsistensi, outlier, dan referential integrity) pada seluruh tabel
-- Olist sebelum data digunakan untuk analisis.

-- Input:
-- customers, geolocation, order_items, order_payments, order_reviews,
-- orders, products, sellers, category_translation


-- Query 1: Struktur Tabel
DESCRIBE customers;
DESCRIBE geolocation;
DESCRIBE order_items;
DESCRIBE order_payments;
DESCRIBE order_reviews;
DESCRIBE orders;
DESCRIBE products;
DESCRIBE sellers;
DESCRIBE category_translation;

-- Hasil:
-- 9 tabel teridentifikasi strukturnya. Kolom customer_id dan customer_unique_id
-- di tabel customers memiliki makna berbeda (perlu divalidasi lebih lanjut).
-- Tabel orders memiliki 5 kolom timestamp bertingkat untuk melacak status
-- pengiriman.


-- Query 2: Distribusi Order Status
SELECT order_status, COUNT(*) AS jumlah, 
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS persentase
FROM orders
GROUP BY order_status
ORDER BY jumlah DESC;

-- Hasil:
-- 97.02% order berstatus "delivered". Sisanya tersebar di 7 status lain
-- (shipped, canceled, unavailable, invoiced, processing, created, approved).


-- Query 3: Validasi customer_id vs customer_unique_id
SELECT COUNT(*) AS total_rows, 
       COUNT(DISTINCT customer_id) AS unique_customer_id,
       COUNT(DISTINCT customer_unique_id) AS unique_customer_unique_id
FROM customers;

-- Hasil:
-- total_rows = unique_customer_id (99441), namun unique_customer_unique_id
-- lebih kecil (96096). Selisih 3345 mengindikasikan repeat purchase —
-- customer_unique_id merepresentasikan orang, customer_id merepresentasikan
-- order individual.


-- Query 4: Missing Values pada Kolom Timestamp Orders
SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(order_approved_at) AS null_approved_at,
    COUNT(*) - COUNT(order_delivered_carrier_date) AS null_delivered_carrier,
    COUNT(*) - COUNT(order_delivered_customer_date) AS null_delivered_customer,
    COUNT(*) - COUNT(order_estimated_delivery_date) AS null_estimated_delivery
FROM orders;

-- Hasil:
-- null_delivered_customer = 2965. Perlu divalidasi apakah berkorelasi
-- dengan order_status non-delivered.


-- Query 5: Validasi Silang NULL Delivery Date dengan Order Status
SELECT order_status, 
       COUNT(*) AS total,
       COUNT(*) - COUNT(order_delivered_customer_date) AS null_delivered_date
FROM orders
GROUP BY order_status
ORDER BY total DESC;

-- Hasil:
-- Mayoritas NULL (2957 dari 2965) berkorelasi logis dengan status
-- non-delivered. Ditemukan ANOMALI: 8 baris berstatus "delivered" namun
-- order_delivered_customer_date bernilai NULL.


-- Query 6: Missing Values pada Products
SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(product_category_name) AS null_category,
    COUNT(*) - COUNT(product_weight_g) AS null_weight,
    COUNT(*) - COUNT(product_length_cm) AS null_length
FROM products;

-- Hasil:
-- null_category = 610 (1.85%), null_weight dan null_length masing-masing 2
-- baris. Proporsi kecil, tidak signifikan.


-- Query 7: Missing Values pada Order Reviews
SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(review_score) AS null_score,
    COUNT(*) - COUNT(review_comment_title) AS null_title,
    COUNT(*) - COUNT(review_comment_message) AS null_message
FROM order_reviews;

-- Hasil:
-- null_score = 0 (rating selalu diisi). null_title = 87656 (88.3%),
-- null_message = 58247 (58.7%) — wajar, customer jarang menulis komentar
-- teks meski selalu memberi rating.


-- Query 8: Duplicate Check pada Tabel Kunci
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_order_id FROM orders;
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT product_id) AS unique_product_id FROM products;
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT seller_id) AS unique_seller_id FROM sellers;
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT review_id) AS unique_review_id FROM order_reviews;

-- Hasil:
-- orders, products, sellers bersih (total = unique). order_reviews memiliki
-- duplikat: 99224 total rows vs 98410 unique review_id (814 duplikat).


-- Query 9: Investigasi Duplikat order_reviews — Pola 1 (review_id sama)
SELECT review_id, COUNT(*) AS jumlah_muncul
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY jumlah_muncul DESC
LIMIT 10;

SELECT *
FROM order_reviews
WHERE review_id IN (
    SELECT review_id FROM order_reviews
    GROUP BY review_id HAVING COUNT(*) > 1
)
ORDER BY review_id
LIMIT 20;

-- Hasil:
-- review_id yang sama muncul untuk order_id berbeda, dengan konten dan
-- tanggal review identik. Pola ini konsisten dengan checkout multi-seller
-- (1 review untuk seluruh order dalam 1 transaksi checkout).


-- Query 10: Validasi Keunikan order_id di order_reviews
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_order_id
FROM order_reviews;

-- Hasil:
-- total_rows 99224 vs unique_order_id 98673 (selisih 551). Ditemukan pola
-- kedua yang berbeda dari pola pertama — perlu investigasi lanjutan.


-- Query 11: Investigasi Duplikat order_reviews — Pola 2 (order_id sama)
SELECT order_id, COUNT(*) AS jumlah_review, COUNT(DISTINCT review_id) AS review_berbeda
FROM order_reviews
GROUP BY order_id
HAVING COUNT(DISTINCT review_id) > 1
ORDER BY jumlah_review DESC
LIMIT 10;

SELECT *
FROM order_reviews
WHERE order_id IN (
    SELECT order_id FROM order_reviews
    GROUP BY order_id HAVING COUNT(DISTINCT review_id) > 1
)
ORDER BY order_id, review_creation_date
LIMIT 20;

-- Hasil:
-- Untuk order_id yang sama, ditemukan beberapa review_id dengan tanggal
-- berbeda (selisih beberapa hari) dan isi komentar yang berbeda (bukan
-- copy-paste). Pola ini mengindikasikan review susulan/follow-up dari
-- customer, bukan checkout multi-seller.


-- Query 12: Referential Integrity — Relasi Utama
SELECT COUNT(*) AS orphan_order_items
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS orphan_orders_customer
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT COUNT(*) AS orphan_order_items_product
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Hasil:
-- Seluruh 3 relasi bersih (0 orphan record).


-- Query 13: Referential Integrity — Relasi Tambahan
SELECT COUNT(*) AS orphan_payments
FROM order_payments op
LEFT JOIN orders o ON op.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS orphan_reviews
FROM order_reviews r
LEFT JOIN orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS orphan_order_items_seller
FROM order_items oi
LEFT JOIN sellers s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

SELECT COUNT(*) AS orphan_products_category
FROM products p
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
WHERE ct.product_category_name IS NULL AND p.product_category_name IS NOT NULL;

-- Hasil:
-- order_payments, order_reviews, order_items->sellers bersih (0 orphan).
-- products -> category_translation memiliki 13 orphan record.


-- Query 14: Outlier Check — Order Items
SELECT 
    MIN(price) AS min_price, MAX(price) AS max_price, AVG(price) AS avg_price,
    MIN(freight_value) AS min_freight, MAX(freight_value) AS max_freight,
    COUNT(*) FILTER (WHERE price <= 0) AS price_invalid
FROM order_items;

-- Hasil:
-- Rentang harga 0.85 - 6735.00, tidak ada harga invalid (<=0).


-- Query 15: Outlier Check — Order Payments
SELECT 
    MIN(payment_value) AS min_payment, MAX(payment_value) AS max_payment,
    MIN(payment_installments) AS min_installment, MAX(payment_installments) AS max_installment,
    COUNT(*) FILTER (WHERE payment_value <= 0) AS payment_invalid
FROM order_payments;

-- Hasil:
-- Ditemukan 9 baris dengan payment_value = 0.


-- Query 16: Outlier Check — Products (Dimensi)
SELECT 
    MIN(product_weight_g) AS min_weight, MAX(product_weight_g) AS max_weight,
    MIN(product_length_cm) AS min_length, MAX(product_length_cm) AS max_length,
    COUNT(*) FILTER (WHERE product_weight_g <= 0) AS weight_invalid
FROM products;

-- Hasil:
-- Ditemukan 4 produk dengan product_weight_g = 0.


-- Query 17: Validasi Pola Multiple Row per Order
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_orders,
       ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT order_id), 2) AS avg_item_per_order
FROM order_items;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_orders,
       ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT order_id), 2) AS avg_payment_per_order
FROM order_payments;

-- Hasil:
-- order_items rata-rata 1.14 item/order, order_payments rata-rata 1.04
-- payment/order. Keduanya legitimate by design (multiple item/payment
-- per order adalah wajar), bukan anomali.


-- Query 18: Membuat Tabel Review Bersih (1:1 dengan Order)
CREATE TABLE order_reviews_clean AS
SELECT * FROM (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC) AS rn
    FROM order_reviews
) t
WHERE rn = 1;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_order_id
FROM order_reviews_clean;

-- Hasil:
-- order_reviews_clean: 98673 baris, 98673 unique order_id — berhasil 1:1.


-- Output:
-- Tabel order_reviews_clean (98673 baris, 1:1 dengan order_id).
-- Daftar 7 item temuan data quality yang memerlukan tindakan di Step 4.

-- Kesimpulan:
-- Ditemukan sejumlah data quality issue genuine: 8 anomali status delivered
-- tanpa tanggal, 814 duplikat review_id (2 pola berbeda), 13 orphan record
-- pada relasi kategori, 9 payment bernilai 0, dan 4 produk berat 0 gram.
-- Seluruh temuan didokumentasikan untuk ditindaklanjuti pada Step 4 -
-- Data Cleaning.
