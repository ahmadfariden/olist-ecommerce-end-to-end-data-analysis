# Step 3 — Data Profiling / Data Quality Assessment

## Tujuan
Memahami karakteristik, struktur, dan kualitas data secara menyeluruh sebelum data digunakan untuk analisis. Tahap ini bertujuan mengidentifikasi missing values, duplikat, inkonsistensi, outlier, serta memvalidasi relasi antar tabel (referential integrity) — sehingga setiap potensi masalah data dapat ditemukan dan didokumentasikan lebih dulu, alih-alih ditemukan secara tidak sengaja di tengah proses analisis nanti.

## Input
9 tabel mentah dari `olist_analytics.duckdb` (hasil Step 2): `customers`, `geolocation`, `order_items`, `order_payments`, `order_reviews`, `orders`, `products`, `sellers`, `category_translation`

## Proses Analisis
- Pemeriksaan struktur tabel dan tipe data (`DESCRIBE`)
- Analisis distribusi `order_status`
- Klarifikasi perbedaan `customer_id` vs `customer_unique_id`
- Identifikasi missing values pada kolom timestamp `orders`, kolom `products`, dan kolom `order_reviews`
- Validasi silang missing values dengan `order_status`
- Pemeriksaan duplicate record pada `orders`, `products`, `sellers`, `order_reviews`
- Investigasi mendalam terhadap pola duplikasi pada `order_reviews` (2 pola berbeda)
- Pembersihan awal `order_reviews` menggunakan `ROW_NUMBER()` (menghasilkan `order_reviews_clean`)
- Pemeriksaan referential integrity pada 7 relasi antar tabel
- Pemeriksaan outlier pada kolom numerik (`price`, `freight_value`, `payment_value`, dimensi produk)
- Validasi pola multiple row per order pada `order_items` dan `order_payments`

## Temuan
- **Order status:** 97,02% berstatus "delivered" — dasar data kuat untuk analisis delivery performance
- **customer_id vs customer_unique_id:** `customer_id` unik per order (99.441), `customer_unique_id` unik per orang (96.096) — terdapat 3.345 kasus repeat purchase
- **Missing values orders:** 2.965 NULL pada `order_delivered_customer_date`, mayoritas berkorelasi dengan status non-delivered; ditemukan 8 anomali (status "delivered" namun tanggal NULL)
- **Missing values products:** 610 baris (1,85%) tanpa `product_category_name`; 2 baris tanpa dimensi
- **Missing values order_reviews:** `review_score` 0% NULL; `review_comment_title` 88,3% NULL; `review_comment_message` 58,7% NULL — pola wajar (rating diisi, komentar sering dilewati)
- **Duplicate:** `orders`, `products`, `sellers` bersih; `order_reviews` memiliki 814 duplikat `review_id` dan 551 duplikat `order_id`, disebabkan oleh 2 pola berbeda — checkout multi-seller (1 review untuk banyak order) dan review susulan/follow-up (1 order dengan banyak review pada waktu berbeda)
- **Referential integrity:** 6 dari 7 relasi bersih (0 orphan); relasi `products` → `category_translation` memiliki 13 baris orphan, berasal dari 2 kategori (`pc_gamer`, `portateis_cozinha_e_preparadores_de_alimentos`)
- **Outlier order_items:** tidak ditemukan harga invalid (rentang 0,85 – 6.735)
- **Outlier order_payments:** ditemukan 9 baris dengan `payment_value = 0`
- **Outlier products:** ditemukan 4 produk dengan `product_weight_g = 0`, seluruhnya dari kategori dan dimensi yang sama
- **Pola multiple row:** `order_items` rata-rata 1,14 item/order, `order_payments` rata-rata 1,04 payment/order — keduanya legitimate by design, bukan anomali

## Output
- Tabel `order_reviews_clean` (98.673 baris, 1:1 dengan `order_id`)
- Daftar 7 item temuan yang memerlukan tindakan pada tahap Data Cleaning

## Kesimpulan
Data profiling menemukan sejumlah data quality issue yang genuine (berbeda dari project pertama yang menggunakan data sintetis bersih), meliputi anomali NULL, duplikat dengan 2 pola berbeda, orphan record pada relasi kategori, serta outlier pada payment dan berat produk. Sebagian besar temuan bersifat kecil secara proporsi namun tetap signifikan untuk didokumentasikan agar tidak mendistorsi analisis di tahap berikutnya. Tahap selanjutnya adalah Data Cleaning — menindaklanjuti seluruh temuan ini dengan keputusan penanganan yang tepat.
