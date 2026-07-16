# Step 11 — Documentation

## Tujuan
Mendokumentasikan seluruh proses analisis agar mudah dipahami, direproduksi, dan dipelajari oleh pihak lain.

## Input
- Business Understanding (Step 1)
- SQL Scripts (Step 3–8)
- Analytical Dataset (Step 8)
- Dashboard (Step 9)
- Insights & Recommendations (Step 10)

---

## Project Overview

Project ini menganalisis **Brazilian E-Commerce Public Dataset by Olist**, mencakup ±96.470 order yang berhasil terkirim (delivered) di sepanjang periode data yang tersedia. Analisis dilakukan secara end-to-end mengikuti 12 tahap pipeline data analyst, mulai dari pemahaman bisnis hingga publikasi. Tujuan utama proyek adalah memahami performa penjualan, efektivitas pengiriman dan dampaknya terhadap kepuasan customer, performa produk dan seller, perilaku pembayaran, serta pengaruh faktor geografis — dengan cakupan 7 dari 17 fungsi bisnis yang dipetakan (Sales, Product, Customer/CRM, Supplier/Partner, Keuangan, Customer Service, GPS/Logistik).

Berbeda dari project pertama (Retail Analytics, data sintetis), project ini menggunakan **data transaksi nyata**, sehingga proses profiling dan cleaning menghasilkan sejumlah temuan data quality genuine yang memerlukan investigasi dan keputusan metodologis.

---

## Dataset Documentation

**Sumber:** Brazilian E-Commerce Public Dataset by Olist (Kaggle)

| Tabel Sumber | Isi | Jumlah Baris (Raw) |
|---|---|---|
| `customers` | Data customer (ID, kota, negara bagian) | 99.441 |
| `geolocation` | Koordinat lokasi berbasis zip code | 1.000.163 |
| `order_items` | Detail item per order (produk, harga, ongkir) | 112.650 |
| `order_payments` | Metode pembayaran & nilai transaksi | 103.886 |
| `order_reviews` | Review & rating dari customer | 99.224 |
| `orders` | Data order (status, timestamp perjalanan order) | 99.441 |
| `products` | Detail produk (kategori, dimensi, berat) | 32.951 |
| `sellers` | Data seller (ID, kota, negara bagian) | 3.095 |
| `category_translation` | Terjemahan nama kategori (Portugis → Inggris) | 71 |

**Periode data:** transaksi mencakup rentang multi-tahun (2016–2018 berdasarkan `order_purchase_timestamp`), dengan bulan-bulan awal dan akhir yang tidak lengkap secara representatif (dicatat sebagai keterbatasan pada tahap EDA).

---

## Data Dictionary

| Kolom | Tabel | Tipe | Definisi |
|---|---|---|---|
| `order_id` | orders, order_items, order_payments, order_reviews | varchar | ID unik per order |
| `customer_id` | customers, orders | varchar | ID unik **per order** (bukan per orang) |
| `customer_unique_id` | customers | varchar | ID unik **per individu customer**; digunakan untuk analisis repeat purchase |
| `order_status` | orders | varchar | Status order (delivered, shipped, canceled, dll) |
| `order_purchase_timestamp` | orders | timestamp | Waktu order dibuat |
| `order_delivered_customer_date` | orders | timestamp | Waktu order diterima customer; NULL jika belum terkirim |
| `order_estimated_delivery_date` | orders | timestamp | Estimasi waktu pengiriman yang dijanjikan platform |
| `delivery_days` | analytical_orders (turunan) | integer | Selisih hari antara purchase dan delivered_customer_date |
| `is_on_time` | analytical_orders (turunan) | boolean/integer | TRUE jika delivered_customer_date ≤ estimated_delivery_date |
| `review_score` | order_reviews | integer | Rating 1–5 dari customer |
| `review_comment_length` | analytical_orders (turunan) | integer | Panjang karakter `review_comment_message` |
| `price` | order_items | double | Harga item (belum termasuk ongkir) |
| `freight_value` | order_items | double | Biaya ongkos kirim per item |
| `payment_type` | order_payments | varchar | Metode pembayaran (credit_card, boleto, voucher, dll) |
| `payment_installments` | order_payments | integer | Jumlah cicilan pembayaran |
| `product_category_name` | products | varchar | Nama kategori produk (Bahasa Portugis) |
| `customer_state` / `seller_state` | customers / sellers | varchar | Kode negara bagian Brasil (2 huruf) |

---

## KPI Definitions

| KPI | Rumus / Definisi |
|---|---|
| **Total Revenue** | `SUM(price + freight_value)` dari `order_items`, difilter `order_status = 'delivered'` |
| **Average Order Value** | `AVG(price + freight_value)` per item pada order delivered |
| **Average Delivery Days** | `AVG(DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date))`, difilter `order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL` |
| **On-Time Delivery Rate** | `COUNT(order_delivered_customer_date <= order_estimated_delivery_date) / COUNT(total delivered order)` |
| **Average Review Score** | `AVG(review_score)` dari `order_reviews_clean` |
| **Repeat Purchase Rate** | `COUNT(customer_unique_id dengan >1 order) / COUNT(total customer_unique_id)` |
| **Seller Rating Stability** | `STDDEV(avg_review_score)` dikelompokkan per kategori volume order seller |

---

## Data Model Documentation

Struktur data model berbentuk **snowflake schema**, dengan `orders` sebagai fact table utama dan `order_items` sebagai fact table granular (per item). Detail lengkap relasi dan diagram ERD didokumentasikan di [`step5-data-modeling.md`](./step5-data-modeling.md).

**Ringkasan relasi utama:**
- `customers` (1) → `orders` (banyak)
- `orders` (1) → `order_items` (banyak)
- `orders` (1) → `order_payments` (banyak)
- `orders` (1) → `order_reviews_clean` (0 atau 1, setelah cleaning)
- `order_items` (banyak) → `products` (1), `sellers` (1)
- `products` (banyak) → `category_translation` (1)
- `geolocation` terhubung secara tidak langsung melalui zip code prefix pada `customers` dan `sellers` (bukan foreign key langsung)

---

## Transformation Logic

Seluruh logika transformasi didokumentasikan lengkap dengan query di [`06_data_transformation.sql`](../dokumentasi_teknis_sql/06_data_transformation.sql) dan [`08_analytical_dataset_creation.sql`](../dokumentasi_teknis_sql/08_analytical_dataset_creation.sql). Ringkasan logika kunci:

- **Filter delivery time**: wajib menggunakan kombinasi `order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL` untuk menghindari anomali (8 order dengan status delivered namun tanggal kosong)
- **Deduplikasi review**: menggunakan `ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC)`, mengambil review terbaru per order
- **Kategori tanpa terjemahan**: menggunakan `COALESCE(english_name, original_name, 'Uncategorized')` sebagai fallback bertingkat
- **Customer type**: `CASE WHEN COUNT(DISTINCT order_id) = 1 THEN 'One-time Buyer' ELSE 'Repeat Customer' END`, dihitung berbasis `customer_unique_id`

---

## Business Assumptions

- Review score dianggap merepresentasikan kepuasan customer
- Delivery timestamp tercatat secara akurat oleh sistem Olist
- Revenue dihitung dari `price + freight_value` (bukan hanya harga barang)
- Data yang tersedia bersifat representatif terhadap keseluruhan populasi transaksi Olist pada periode yang dicakup

---

## Data Quality Summary

Ringkasan lengkap tersedia di [`step3-data-profiling.md`](./step3-data-profiling.md) dan [`step4-data-cleaning.md`](./step4-data-cleaning.md). Poin utama:

| Temuan | Jumlah | Tindakan |
|---|---|---|
| Order "delivered" tanpa tanggal delivery | 8 | Filter standar pada query delivery time |
| Duplikat review (2 pola berbeda) | 814 review_id / 551 order_id | Dibersihkan menjadi `order_reviews_clean` |
| Produk tanpa terjemahan kategori | 13 (2 kategori unik) | Ditambahkan manual ke `category_translation` |
| Payment bernilai 0 | 9 | Dikonfirmasi legitimate (voucher/not_defined) |
| Produk berat 0 gram | 4 | Ditandai (flag), tidak dihapus |
| Missing category_name | 610 (1,85%) | Ditandai (flag) |
| Missing review comment | 88,3% (title) / 58,7% (message) | Bukan error, dicatat sebagai keterbatasan analisis teks |

Seluruh 7 relasi foreign key tervalidasi bersih (0 orphan record) setelah proses cleaning.

---

## Dashboard User Guide

Dashboard terdiri dari 5 halaman, dapat dinavigasi melalui tab di bagian bawah Power BI:

1. **Executive Summary** — mulai dari sini untuk gambaran umum performa bisnis
2. **Delivery & Review Analysis** — untuk memahami hubungan pengiriman dan kepuasan customer, termasuk tabel outlier delay ekstrem
3. **Product & Category Performance** — untuk analisis kategori produk mana yang perlu diprioritaskan
4. **Geographic Analysis** — untuk melihat kesenjangan performa antar wilayah
5. **Customer & Seller Insights** — untuk memahami segmentasi customer dan evaluasi seller

Setiap visual dapat di-hover untuk melihat detail angka (tooltip), dan tabel dapat di-scroll untuk melihat data lengkap di luar baris yang tampil. Filter dapat ditambahkan melalui panel Filters di sisi kanan halaman.

---

## Reproducibility Guide

1. Download dataset dari [Kaggle — Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
2. Install DuckDB CLI, buka database baru: `duckdb olist_analytics.duckdb`
3. Jalankan query loading data (Step 2) — load 9 CSV menjadi tabel
4. Jalankan seluruh query pada [`03_data_profiling.sql`](../dokumentasi_teknis_sql/03_data_profiling.sql) hingga [`08_analytical_dataset_creation.sql`](../dokumentasi_teknis_sql/08_analytical_dataset_creation.sql) secara berurutan
5. Pastikan folder `export/` sudah dibuat sebelum menjalankan perintah `COPY ... TO`
6. Import seluruh file CSV hasil export ke Power BI (gunakan **Text/CSV**, bukan Excel)
7. Pastikan tipe data kolom numerik desimal (seperti `avg_review_score`, `avg_price`) diatur sebagai **Decimal Number** dengan locale **English (United States)** agar tidak terjadi kesalahan pembacaan angka
8. Bangun visual sesuai spesifikasi pada [`step9-visualization-dashboard-development.md`](./step9-visualization-dashboard-development.md)

---

## Output
Dokumentasi lengkap proyek, mencakup gambaran umum, struktur data, definisi KPI, model data, logika transformasi, asumsi bisnis, ringkasan kualitas data, panduan dashboard, dan panduan reproduksi.

## Kesimpulan
Seluruh proses analisis telah terdokumentasi dengan baik dan dapat direproduksi. Dokumentasi ini melengkapi 10 tahap sebelumnya (Business Understanding hingga Insight & Recommendation) menjadi satu kesatuan yang dapat dipahami dan dipelajari oleh pihak lain tanpa perlu mengulang seluruh proses eksplorasi dari awal. Tahap selanjutnya adalah Step 12 — Version Control & Publishing, mempublikasikan seluruh kode, dokumentasi, dan dashboard ke repository publik.
