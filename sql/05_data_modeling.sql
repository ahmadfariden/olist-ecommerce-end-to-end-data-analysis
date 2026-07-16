-- =====================================
-- Step 5 - Data Modeling
-- =====================================

-- Tujuan:
-- Memvalidasi primary key setiap tabel dan memetakan foreign key untuk
-- membentuk struktur data model (snowflake schema) yang siap digunakan
-- pada tahap Data Transformation.

-- Input:
-- orders, customers, order_items, order_payments, order_reviews_clean,
-- products_clean, sellers, category_translation


-- Query 1: Validasi Primary Key Seluruh Tabel Utama
SELECT 'orders' AS tabel, COUNT(*) AS total, COUNT(DISTINCT order_id) AS unique_pk FROM orders
UNION ALL SELECT 'customers', COUNT(*), COUNT(DISTINCT customer_id) FROM customers
UNION ALL SELECT 'products', COUNT(*), COUNT(DISTINCT product_id) FROM products_clean
UNION ALL SELECT 'sellers', COUNT(*), COUNT(DISTINCT seller_id) FROM sellers
UNION ALL SELECT 'order_reviews_clean', COUNT(*), COUNT(DISTINCT order_id) FROM order_reviews_clean;

-- Hasil:
-- Seluruh 5 tabel memiliki primary key valid (total = unique_pk):
-- orders (99441), customers (99441), products (32951), sellers (3095),
-- order_reviews_clean (98673).


-- Query 2: Validasi Composite Key pada order_items
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id || '-' || order_item_id) AS unique_composite_pk
FROM order_items;

-- Hasil:
-- Composite key (order_id + order_item_id) valid sebagai primary key
-- untuk order_items, karena 1 order dapat memiliki lebih dari 1 item.


-- Query 3: Validasi Composite Key pada order_payments
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT order_id || '-' || payment_sequential) AS unique_composite_pk
FROM order_payments;

-- Hasil:
-- Composite key (order_id + payment_sequential) valid sebagai primary
-- key untuk order_payments, karena 1 order dapat memiliki lebih dari 1
-- baris payment (split payment).


-- Query 4: Pemetaan Foreign Key — Ringkasan Relasi
-- (Hasil referensi dari pemeriksaan referential integrity Step 3,
-- ditampilkan ulang di sini sebagai dokumentasi data model)
SELECT 'order_items -> orders' AS relasi,
       (SELECT COUNT(*) FROM order_items oi LEFT JOIN orders o ON oi.order_id = o.order_id WHERE o.order_id IS NULL) AS orphan
UNION ALL
SELECT 'orders -> customers',
       (SELECT COUNT(*) FROM orders o LEFT JOIN customers c ON o.customer_id = c.customer_id WHERE c.customer_id IS NULL)
UNION ALL
SELECT 'order_items -> products',
       (SELECT COUNT(*) FROM order_items oi LEFT JOIN products_clean p ON oi.product_id = p.product_id WHERE p.product_id IS NULL)
UNION ALL
SELECT 'order_items -> sellers',
       (SELECT COUNT(*) FROM order_items oi LEFT JOIN sellers s ON oi.seller_id = s.seller_id WHERE s.seller_id IS NULL)
UNION ALL
SELECT 'order_payments -> orders',
       (SELECT COUNT(*) FROM order_payments op LEFT JOIN orders o ON op.order_id = o.order_id WHERE o.order_id IS NULL)
UNION ALL
SELECT 'order_reviews_clean -> orders',
       (SELECT COUNT(*) FROM order_reviews_clean r LEFT JOIN orders o ON r.order_id = o.order_id WHERE o.order_id IS NULL)
UNION ALL
SELECT 'products -> category_translation',
       (SELECT COUNT(*) FROM products_clean p LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name WHERE ct.product_category_name IS NULL AND p.product_category_name IS NOT NULL);

-- Hasil:
-- Seluruh 7 relasi menunjukkan 0 orphan (setelah cleaning di Step 4),
-- mengonfirmasi seluruh foreign key valid dan siap digunakan untuk JOIN.


-- Output:
-- Struktur data model tervalidasi: 2 fact table (orders, order_items),
-- 6 dimension/reference table (customers, products_clean, sellers,
-- order_payments, order_reviews_clean, category_translation).
-- Diagram ERD didokumentasikan terpisah dalam format Mermaid (lihat
-- dokumentasi_bisnis_atau_proses/step5-data-modeling.md).

-- Kesimpulan:
-- Skema snowflake dengan 7 relasi foreign key seluruhnya tervalidasi
-- bersih (0 orphan record). Data model siap digunakan sebagai fondasi
-- query JOIN pada Step 6 - Data Transformation.
