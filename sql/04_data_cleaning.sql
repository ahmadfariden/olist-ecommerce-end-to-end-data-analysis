-- =====================================
-- Step 4 - Data Cleaning
-- =====================================

-- Tujuan:
-- Menindaklanjuti seluruh temuan data quality dari Step 3 (Data Profiling)
-- dengan tindakan yang sesuai — perbaikan langsung, flagging, atau
-- penetapan standar filter untuk tahap analisis berikutnya.

-- Input:
-- order_payments, products, category_translation (dari Step 2/3)


-- Query 1: Investigasi Konteks Payment Bernilai 0
SELECT order_id, payment_type, payment_installments, payment_value
FROM order_payments
WHERE payment_value = 0;

-- Hasil:
-- Seluruh 9 baris berasal dari payment_type "voucher" (6 baris) atau
-- "not_defined" (3 baris) — tidak ada dari metode pembayaran normal.
-- Pola ini konsisten dengan mekanisme split payment (voucher menutupi
-- 100% porsi pembayaran tersebut). Legitimate, TIDAK PERLU cleaning.


-- Query 2: Investigasi Konteks Produk Berat 0 Gram
SELECT product_id, product_category_name, product_weight_g, 
       product_length_cm, product_height_cm, product_width_cm
FROM products
WHERE product_weight_g = 0;

-- Hasil:
-- Seluruh 4 produk berasal dari kategori yang sama (cama_mesa_banho) dan
-- dimensi identik (30x25x30 cm) — kemungkinan data entry error pada
-- kolom berat. Dampak kecil (0.01% dari total produk).


-- Query 3: Investigasi Kategori Tanpa Terjemahan
SELECT DISTINCT p.product_category_name
FROM products p
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
WHERE ct.product_category_name IS NULL AND p.product_category_name IS NOT NULL;

-- Hasil:
-- 13 baris orphan berasal dari hanya 2 nama kategori unik: "pc_gamer" dan
-- "portateis_cozinha_e_preparadores_de_alimentos". Makna kategori dapat
-- diterjemahkan langsung tanpa ambiguitas.


-- Query 4: Perbaikan — Menambahkan Terjemahan Kategori yang Hilang
INSERT INTO category_translation (product_category_name, product_category_name_english)
VALUES 
    ('pc_gamer', 'pc_gaming'),
    ('portateis_cozinha_e_preparadores_de_alimentos', 'portable_kitchen_food_preparators');

-- Hasil:
-- 2 baris berhasil ditambahkan ke category_translation.


-- Query 5: Verifikasi Perbaikan Kategori
SELECT COUNT(*) AS orphan_products_category
FROM products p
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
WHERE ct.product_category_name IS NULL AND p.product_category_name IS NOT NULL;

-- Hasil:
-- orphan_products_category = 0. Seluruh orphan pada relasi ini berhasil
-- diperbaiki.


-- Query 6: Membuat Tabel Products Bersih dengan Flag Anomali
CREATE TABLE products_clean AS
SELECT *,
    CASE WHEN product_weight_g = 0 THEN TRUE ELSE FALSE END AS is_weight_anomaly,
    CASE WHEN product_category_name IS NULL THEN TRUE ELSE FALSE END AS is_missing_category
FROM products;

-- Hasil:
-- Tabel products_clean berhasil dibuat, seluruh baris asli dipertahankan
-- dengan tambahan 2 kolom flag.


-- Query 7: Verifikasi Flagging
SELECT 
    COUNT(*) FILTER (WHERE is_weight_anomaly) AS jumlah_weight_anomaly,
    COUNT(*) FILTER (WHERE is_missing_category) AS jumlah_missing_category
FROM products_clean;

-- Hasil:
-- jumlah_weight_anomaly = 4, jumlah_missing_category = 610 — konsisten
-- dengan temuan Step 3, flagging berhasil diterapkan dengan benar.


-- Catatan Standar Filter (bukan query eksekusi, digunakan pada tahap
-- Data Transformation/Analytical Dataset Creation):
--
-- Untuk analisis delivery time, WAJIB menggunakan filter ganda berikut
-- agar 8 anomali order "delivered" tanpa tanggal delivery otomatis
-- ter-exclude:
--
-- WHERE order_status = 'delivered' 
--   AND order_delivered_customer_date IS NOT NULL


-- Catatan Metodologis (tidak memerlukan query, keputusan didokumentasikan
-- sebagai referensi):
--
-- Missing review comment (title 88.3% NULL, message 58.7% NULL) TIDAK
-- ditindaklanjuti sebagai error. Analisis berbasis review_score dapat
-- menggunakan 100% data. Analisis berbasis teks komentar dibatasi pada
-- subset ±41.3% data yang memiliki review_comment_message.


-- Output:
-- order_reviews_clean (98673 baris, 1:1 dengan order_id) - dari Step 3
-- category_translation (diperbarui, +2 baris terjemahan kategori)
-- products_clean (seluruh kolom asli + is_weight_anomaly + is_missing_category)
-- Standar filter delivery time untuk digunakan pada Step 6/8

-- Kesimpulan:
-- Seluruh 7 temuan dari Data Profiling telah ditindaklanjuti sesuai
-- konteksnya masing-masing: 2 temuan diperbaiki langsung (kategori
-- tanpa terjemahan), 2 temuan ditandai tanpa dihapus (produk anomali
-- berat dan kategori kosong), dan 3 temuan dikonfirmasi legitimate
-- sehingga tidak memerlukan perubahan data (payment voucher, order_items/
-- order_payments multiple row, missing review comment). Dataset siap
-- dilanjutkan ke Step 5 - Data Modeling.
