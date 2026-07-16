# Data Dictionary

## Overview
Dokumen ini menjelaskan struktur dan definisi kolom dari seluruh tabel yang digunakan dalam proyek analisis Olist E-Commerce. Sumber data: Brazilian E-Commerce Public Dataset by Olist (Kaggle), terdiri dari 9 tabel mentah.

---

## Table: customers

### Description
Berisi data customer yang melakukan transaksi. Perlu diperhatikan bahwa `customer_id` bersifat unik per order, sedangkan `customer_unique_id` bersifat unik per individu.

| Column Name | Data Type | Description |
|---|---|---|
| customer_id | varchar | ID unik per order (Primary Key tabel ini, tapi BUKAN unik per orang) |
| customer_unique_id | varchar | ID unik per individu customer; digunakan untuk analisis repeat purchase |
| customer_zip_code_prefix | varchar | Kode pos (prefix) tempat tinggal customer |
| customer_city | varchar | Kota tempat tinggal customer |
| customer_state | varchar | Kode negara bagian Brasil (2 huruf), tempat tinggal customer |

---

## Table: orders

### Description
Fact table utama, berisi data order termasuk seluruh timestamp yang melacak perjalanan pengiriman.

| Column Name | Data Type | Description |
|---|---|---|
| order_id | varchar | Primary Key, ID unik order |
| customer_id | varchar | Foreign Key ke tabel customers |
| order_status | varchar | Status order (delivered, shipped, canceled, unavailable, invoiced, processing, created, approved) |
| order_purchase_timestamp | timestamp | Waktu order dibuat oleh customer |
| order_approved_at | timestamp | Waktu pembayaran order disetujui |
| order_delivered_carrier_date | timestamp | Waktu order diserahkan ke jasa kurir |
| order_delivered_customer_date | timestamp | Waktu order diterima customer; NULL jika belum terkirim |
| order_estimated_delivery_date | timestamp | Estimasi waktu pengiriman yang dijanjikan platform |

---

## Table: order_items

### Description
Detail item per order. Satu order dapat memiliki lebih dari satu baris (rata-rata 1,14 item per order).

| Column Name | Data Type | Description |
|---|---|---|
| order_id | varchar | Foreign Key ke tabel orders |
| order_item_id | bigint | Nomor urut item dalam 1 order (bagian dari Composite Key bersama order_id) |
| product_id | varchar | Foreign Key ke tabel products |
| seller_id | varchar | Foreign Key ke tabel sellers |
| shipping_limit_date | timestamp | Batas waktu seller harus menyerahkan barang ke kurir |
| price | double | Harga item (belum termasuk ongkos kirim) |
| freight_value | double | Biaya ongkos kirim untuk item ini |

---

## Table: order_payments

### Description
Metode dan nilai pembayaran per order. Satu order dapat memiliki lebih dari satu baris pembayaran (split payment).

| Column Name | Data Type | Description |
|---|---|---|
| order_id | varchar | Foreign Key ke tabel orders |
| payment_sequential | bigint | Nomor urut pembayaran dalam 1 order (bagian dari Composite Key bersama order_id) |
| payment_type | varchar | Metode pembayaran (credit_card, boleto, voucher, debit_card, not_defined) |
| payment_installments | bigint | Jumlah cicilan pembayaran |
| payment_value | double | Nilai pembayaran pada baris ini |

---

## Table: order_reviews

### Description
Review dan rating dari customer. Terdapat duplikasi by design (checkout multi-seller) dan review susulan/follow-up — lihat `data_quality_report.md` untuk detail. Versi bersih tersedia sebagai `order_reviews_clean` (1 baris per order_id).

| Column Name | Data Type | Description |
|---|---|---|
| review_id | varchar | ID review; tidak selalu unik akibat pola checkout multi-seller |
| order_id | varchar | Foreign Key ke tabel orders |
| review_score | bigint | Rating 1–5 dari customer; tidak pernah NULL |
| review_comment_title | varchar | Judul komentar review; sebagian besar NULL (88,3%) |
| review_comment_message | varchar | Isi komentar review; sebagian besar NULL (58,7%) |
| review_creation_date | timestamp | Waktu review dibuat |
| review_answer_timestamp | timestamp | Waktu review dijawab/diproses sistem |

---

## Table: products

### Description
Detail produk termasuk kategori dan dimensi fisik. Versi bersih tersedia sebagai `products_clean` dengan tambahan kolom flag anomali.

| Column Name | Data Type | Description |
|---|---|---|
| product_id | varchar | Primary Key, ID unik produk |
| product_category_name | varchar | Nama kategori (Bahasa Portugis); 1,85% bernilai NULL |
| product_name_lenght | bigint | Panjang karakter nama produk |
| product_description_lenght | bigint | Panjang karakter deskripsi produk |
| product_photos_qty | bigint | Jumlah foto produk |
| product_weight_g | bigint | Berat produk dalam gram; 4 baris bernilai 0 (anomali) |
| product_length_cm | bigint | Panjang produk (cm) |
| product_height_cm | bigint | Tinggi produk (cm) |
| product_width_cm | bigint | Lebar produk (cm) |

---

## Table: sellers

### Description
Data mitra seller di platform.

| Column Name | Data Type | Description |
|---|---|---|
| seller_id | varchar | Primary Key, ID unik seller |
| seller_zip_code_prefix | varchar | Kode pos (prefix) lokasi seller |
| seller_city | varchar | Kota lokasi seller |
| seller_state | varchar | Kode negara bagian Brasil (2 huruf), lokasi seller |

---

## Table: category_translation

### Description
Tabel referensi terjemahan nama kategori dari Bahasa Portugis ke Bahasa Inggris. Diperbarui dengan 2 entri tambahan pada tahap Data Cleaning.

| Column Name | Data Type | Description |
|---|---|---|
| product_category_name | varchar | Nama kategori dalam Bahasa Portugis (Primary Key) |
| product_category_name_english | varchar | Nama kategori dalam Bahasa Inggris |

---

## Business Rules

- Analisis retensi/repeat purchase **wajib** menggunakan `customer_unique_id`, bukan `customer_id`
- Analisis delivery time **wajib** memfilter `order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL`
- Analisis review **disarankan** menggunakan `order_reviews_clean` (bukan `order_reviews` mentah) untuk menghindari duplikasi baris saat JOIN ke tabel orders

## Notes

Dataset bersifat data real (bukan sintetis), sehingga mengandung karakteristik data quality yang lebih kompleks dibanding dataset uji coba pada umumnya. Seluruh temuan dan penanganannya didokumentasikan secara terpisah di `data_quality_report.md`.
