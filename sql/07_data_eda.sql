-- =====================================
-- Step 7 - Exploratory Data Analysis (EDA)
-- =====================================

-- Tujuan:
-- Menggali pola tambahan (waktu, geografis, perilaku customer) yang
-- belum tersentuh pada Data Transformation, serta membangkitkan
-- hipotesis baru untuk analisis lebih lanjut.

-- Input:
-- orders, customers, order_payments, order_reviews_clean


-- Query 1: Distribusi Order per Hari dalam Seminggu
SELECT 
    dayname(order_purchase_timestamp) AS hari,
    strftime(order_purchase_timestamp, '%w') AS urutan_hari,
    COUNT(*) AS jumlah_order
FROM orders
WHERE order_status = 'delivered'
GROUP BY hari, urutan_hari
ORDER BY urutan_hari;

-- Hasil:
-- Order lebih ramai pada hari kerja (Senin-Kamis, 14000-15700 order),
-- menurun pada akhir pekan (Sabtu-Minggu, 10500-11600 order).


-- Query 2: Distribusi Order per Jam
SELECT 
    EXTRACT(HOUR FROM order_purchase_timestamp) AS jam,
    COUNT(*) AS jumlah_order
FROM orders
WHERE order_status = 'delivered'
GROUP BY jam
ORDER BY jam;

-- Hasil:
-- Aktivitas rendah dini hari (jam 2-5), meningkat mulai jam 9 pagi
-- hingga jam 10 malam - pola aktivitas harian yang wajar.


-- Query 3: Distribusi Percentile Delivery Time
SELECT 
    MIN(DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date)) AS min_days,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date)) AS p25,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date)) AS median,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date)) AS p75,
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date)) AS p95,
    MAX(DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date)) AS max_days
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- Hasil:
-- median 10 hari, P95 29 hari, max 210 hari - terdapat long tail
-- ekstrem yang memerlukan investigasi lebih lanjut.


-- Query 4: Delivery Performance dan Review Score per State
SELECT 
    c.customer_state,
    COUNT(*) AS jumlah_order,
    ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 1) AS avg_delivery_days,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_reviews_clean r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY jumlah_order DESC
LIMIT 15;

-- Hasil (INSIGHT KUAT):
-- SP (hub logistik utama): delivery tercepat (8.7 hari), review
-- tertinggi (4.25). PA dan MA (wilayah lebih terpencil): delivery
-- terlama (21.5-23.7 hari), review terendah (3.83-3.91). Memperkuat
-- korelasi delivery-review dengan dimensi geografis.


-- Query 5: Frekuensi Repeat Purchase (berbasis customer_unique_id)
SELECT 
    frekuensi_order,
    COUNT(*) AS jumlah_customer
FROM (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS frekuensi_order
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) sub
GROUP BY frekuensi_order
ORDER BY frekuensi_order;

-- Hasil:
-- 90557 customer (94.3%) hanya order 1 kali. Hanya sekitar 5.7% yang
-- melakukan repeat purchase - retention rate rendah.


-- Query 6: Korelasi Installment vs Nilai Transaksi
SELECT 
    CASE 
        WHEN payment_installments = 1 THEN '1x'
        WHEN payment_installments BETWEEN 2 AND 4 THEN '2-4x'
        WHEN payment_installments BETWEEN 5 AND 10 THEN '5-10x'
        ELSE '10x+'
    END AS kelompok_cicilan,
    COUNT(*) AS jumlah_transaksi,
    ROUND(AVG(payment_value), 2) AS avg_nilai_transaksi
FROM order_payments
WHERE payment_type = 'credit_card'
GROUP BY kelompok_cicilan
ORDER BY MIN(payment_installments);

-- Hasil:
-- Pola positif jelas: semakin banyak cicilan, semakin besar nilai
-- transaksi (1x: 95.87, 10x+: 356.81).


-- Query 7: Panjang Komentar Review vs Review Score
SELECT 
    review_score,
    COUNT(*) AS jumlah_review,
    ROUND(AVG(LENGTH(review_comment_message)), 1) AS avg_panjang_komentar
FROM order_reviews_clean
WHERE review_comment_message IS NOT NULL
GROUP BY review_score
ORDER BY review_score DESC;

-- Hasil (INSIGHT MENARIK):
-- Hubungan terbalik konsisten: score 5 -> 51.8 karakter (terpendek),
-- score 1 -> 99.9 karakter (terpanjang, hampir 2x lipat). Customer
-- yang kecewa cenderung menulis penjelasan lebih detail.


-- Output:
-- Daftar pola dan korelasi tambahan yang memperkaya insight utama.
-- Kandidat investigasi lanjutan: outlier delivery time 210 hari.

-- Kesimpulan:
-- EDA memperkuat insight utama (korelasi delivery-review) dengan
-- dimensi geografis, dan menemukan area baru yang signifikan yaitu
-- rendahnya repeat purchase rate. Ditemukan outlier ekstrem pada
-- delivery time yang perlu diinvestigasi sebelum lanjut ke Step 8.
