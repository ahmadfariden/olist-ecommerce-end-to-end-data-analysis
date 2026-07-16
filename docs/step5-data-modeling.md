# Step 5 — Data Modeling

## Tujuan
Merancang struktur relasi antar tabel (data model) yang jelas dan efisien untuk mendukung proses query dan analisis. Tahap ini bertujuan mendefinisikan primary key, foreign key, serta hubungan antar entitas (fact dan dimension), sehingga proses JOIN antar tabel pada tahap Data Transformation dapat dilakukan dengan akurat, konsisten, dan optimal dari sisi performa.

## Input
Tabel hasil Step 3 dan 4: `orders`, `customers`, `order_items`, `order_payments`, `order_reviews_clean`, `products_clean`, `sellers`, `category_translation`, `geolocation`

## Proses Analisis
- Validasi kandidat primary key pada setiap tabel (memastikan total baris = jumlah nilai unik)
- Identifikasi tabel fact vs dimension berdasarkan sifat data (transaksional vs referensial)
- Pemetaan foreign key antar tabel berdasarkan hasil referential integrity check di Step 3
- Penentuan jenis skema (star vs snowflake) berdasarkan kompleksitas relasi yang ditemukan
- Penyusunan diagram ERD menggunakan notasi crow's foot

## Temuan
- Seluruh 5 tabel utama (`orders`, `customers`, `products`, `sellers`, `order_reviews_clean`) memiliki primary key yang valid (total rows = unique count)
- Skema yang terbentuk adalah **snowflake schema**, bukan star schema murni, karena:
  - Terdapat 2 fact table: `orders` (fact utama, granularitas per order) dan `order_items` (fact granular, granularitas per item dalam order)
  - `order_payments` bersifat 1-to-many terhadap `orders` (bukan 1:1)
  - `order_reviews_clean` bersifat 1-to-0-or-1 terhadap `orders` (setelah cleaning di Step 3)
  - `products` memiliki relasi tambahan ke `category_translation` (snowflake branch)
- `geolocation` tidak memiliki foreign key langsung ke `orders` — keterhubungannya bersifat tidak langsung melalui `customer_zip_code_prefix` (di `customers`) dan `seller_zip_code_prefix` (di `sellers`), sehingga diperlakukan sebagai tabel referensi terpisah, bukan bagian dari relasi utama

## Output
- Diagram ERD (star/snowflake schema) dalam format Mermaid
- Pemetaan lengkap primary key dan foreign key seluruh tabel

## Kesimpulan
Struktur data model telah dirancang dengan jelas, mencerminkan kompleksitas data e-commerce nyata yang lebih tinggi dibanding project pertama (star schema murni). Seluruh relasi kunci telah divalidasi bersih pada tahap Data Profiling, sehingga proses JOIN pada tahap Data Transformation dapat dilakukan dengan percaya diri. Tahap selanjutnya adalah Data Transformation — membuat calculated fields dan agregasi bisnis dari struktur data model ini.
