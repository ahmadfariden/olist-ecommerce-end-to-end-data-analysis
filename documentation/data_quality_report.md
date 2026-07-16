# Data Quality Report

## Overview
Laporan ini merangkum hasil Data Profiling (Step 3) dan tindakan Data Cleaning (Step 4) yang dilakukan terhadap 9 tabel sumber dataset Olist E-Commerce.

---

## Ringkasan Eksekutif

Secara umum, dataset memiliki kualitas yang **baik hingga sangat baik**, dengan seluruh relasi foreign key utama tervalidasi bersih setelah proses cleaning. Ditemukan sejumlah data quality issue genuine (khas data transaksi nyata), namun proporsinya kecil terhadap keseluruhan dataset dan seluruhnya berhasil ditangani dengan pendekatan yang sesuai konteks masing-masing.

---

## Struktur & Volume Data

| Tabel | Jumlah Baris (Raw) |
|---|---|
| customers | 99.441 |
| geolocation | 1.000.163 |
| order_items | 112.650 |
| order_payments | 103.886 |
| order_reviews | 99.224 |
| orders | 99.441 |
| products | 32.951 |
| sellers | 3.095 |
| category_translation | 71 |

---

## Missing Values Summary

| Tabel | Kolom | Jumlah NULL | Persentase | Status |
|---|---|---|---|---|
| orders | order_delivered_customer_date | 2.965 | 2,98% | Mayoritas valid (order belum terkirim); 8 baris anomali (status delivered) |
| orders | order_delivered_carrier_date | 1.783 | 1,79% | Valid, terkait status non-delivered |
| orders | order_approved_at | 160 | 0,16% | Valid, minor |
| products | product_category_name | 610 | 1,85% | Ditandai (flag), tidak dihapus |
| products | product_weight_g | 2 | 0,01% | Minor |
| order_reviews | review_score | 0 | 0% | Bersih sempurna |
| order_reviews | review_comment_title | 87.656 | 88,3% | Wajar (user behavior), bukan error |
| order_reviews | review_comment_message | 58.247 | 58,7% | Wajar (user behavior), bukan error |

---

## Duplicate Records Summary

| Tabel | Status | Detail |
|---|---|---|
| orders | Bersih | 99.441 total = 99.441 unique order_id |
| products | Bersih | 32.951 total = 32.951 unique product_id |
| sellers | Bersih | 3.095 total = 3.095 unique seller_id |
| order_reviews | Ditemukan duplikat | 99.224 total vs 98.410 unique review_id (814 duplikat); 98.673 unique order_id (551 duplikat) |

**Investigasi duplikat order_reviews** mengungkap 2 pola berbeda:
1. **1 review_id → banyak order_id**: disebabkan checkout multi-seller, 1 review dibagikan ke beberapa order sekaligus (legitimate by design)
2. **1 order_id → banyak review_id**: disebabkan review susulan/follow-up dari customer pada waktu berbeda (memerlukan cleaning)

**Tindakan**: dibuat tabel `order_reviews_clean` menggunakan `ROW_NUMBER()` untuk mengambil review terbaru per order_id, menghasilkan 98.673 baris yang 1:1 dengan order_id.

---

## Referential Integrity Summary

| Relasi | Orphan Record | Status |
|---|---|---|
| order_items → orders | 0 | Bersih |
| orders → customers | 0 | Bersih |
| order_items → products | 0 | Bersih |
| order_payments → orders | 0 | Bersih |
| order_reviews → orders | 0 | Bersih |
| order_items → sellers | 0 | Bersih |
| products → category_translation | 13 (sebelum cleaning) | Diperbaiki menjadi 0 |

**Tindakan**: 13 baris orphan pada relasi products → category_translation berasal dari 2 kategori unik (`pc_gamer`, `portateis_cozinha_e_preparadores_de_alimentos`) yang belum terdaftar terjemahannya. Ditambahkan secara manual ke tabel `category_translation`.

---

## Outlier Detection Summary

| Tabel | Kolom | Temuan | Tindakan |
|---|---|---|---|
| order_items | price, freight_value | Tidak ada anomali (rentang 0,85 – 6.735, freight 0 – 409,68) | Tidak perlu tindakan |
| order_payments | payment_value | 9 baris bernilai 0 | Dikonfirmasi legitimate (payment_type voucher/not_defined), tidak diubah |
| products | product_weight_g | 4 produk bernilai 0 gram, seluruhnya dari kategori & dimensi identik | Ditandai (flag `is_weight_anomaly`), tidak dihapus |
| orders | delivery time | Distribusi wajar dengan long tail: median 10 hari, P95 29 hari, maksimum 210 hari | Dicatat sebagai kandidat investigasi lanjutan |

---

## Multiple Row per Order Validation

| Tabel | Rata-rata Baris per Order | Kesimpulan |
|---|---|---|
| order_items | 1,14 | Legitimate — mayoritas order 1 item, sebagian membeli >1 item |
| order_payments | 1,04 | Legitimate — mayoritas 1 metode pembayaran, sebagian split payment |

---

## Data Cleaning Actions Summary

| No | Temuan | Tindakan | Tabel Hasil |
|---|---|---|---|
| 1 | Order delivered tanpa tanggal delivery (8) | Standar filter query, tidak mengubah data | — |
| 2 | Review duplikat follow-up (551) | Dibersihkan via ROW_NUMBER() | `order_reviews_clean` |
| 3 | Kategori tanpa terjemahan (13 baris/2 kategori) | Ditambahkan manual | `category_translation` (updated) |
| 4 | Payment bernilai 0 (9) | Dikonfirmasi legitimate, tidak diubah | — |
| 5 | Produk berat 0 gram (4) | Ditandai (flag) | `products_clean` |
| 6 | Missing category_name (610) | Ditandai (flag) | `products_clean` |
| 7 | Missing review comment (wajar) | Dicatat sebagai keterbatasan | — |

---

## Kesimpulan

Setelah proses profiling dan cleaning, dataset dinyatakan **siap digunakan** untuk tahap Data Modeling dan Data Transformation. Seluruh relasi foreign key tervalidasi bersih (0 orphan record), dan seluruh anomali yang ditemukan telah ditangani dengan pendekatan yang terdokumentasi — mengutamakan investigasi konteks sebelum bertindak, dan preservasi data (flagging) dibanding penghapusan langsung, kecuali pada kasus dengan solusi yang jelas tanpa ambiguitas (kategori tanpa terjemahan).
