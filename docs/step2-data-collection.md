# Step 2 — Data Collection

## Tujuan
Mengumpulkan seluruh data mentah dari sumber (Kaggle) dan memuatnya ke dalam sistem database (DuckDB) agar dapat diolah secara efisien menggunakan SQL. Tahap ini memastikan seluruh sumber data yang relevan dengan scope analisis sudah tersedia, lengkap, dan siap divalidasi pada tahap berikutnya — tanpa melakukan pembersihan atau transformasi apapun terlebih dahulu.

## Input
9 file CSV mentah dari dataset Brazilian E-Commerce Public Dataset by Olist (Kaggle):
`olist_customers_dataset.csv`, `olist_geolocation_dataset.csv`, `olist_order_items_dataset.csv`, `olist_order_payments_dataset.csv`, `olist_order_reviews_dataset.csv`, `olist_orders_dataset.csv`, `olist_products_dataset.csv`, `olist_sellers_dataset.csv`, `product_category_name_translation.csv`

## Proses Analisis
- Membuat database DuckDB permanen (`olist_analytics.duckdb`) khusus untuk project ini
- Memverifikasi keberadaan file CSV di working directory menggunakan `SELECT * FROM glob('*.csv')`
- Memuat seluruh 9 file CSV ke dalam tabel menggunakan `CREATE TABLE ... AS SELECT * FROM read_csv_auto(...)`
- Memverifikasi seluruh tabel berhasil dibuat dengan `SHOW TABLES`
- Menghitung jumlah baris tiap tabel menggunakan `UNION ALL` untuk validasi cepat

## Temuan
- Seluruh 9 tabel berhasil dimuat tanpa error setelah working directory disesuaikan dengan lokasi file CSV
- Jumlah baris terbesar: `geolocation` (1.000.163 baris), terkecil: `category_translation` (71 baris, tabel referensi)
- Jumlah `orders` dan `customers` identik (99.441), mengindikasikan kemungkinan struktur one-to-one antara keduanya — perlu divalidasi lebih lanjut di Data Profiling
- Ditemukan kendala teknis: struktur folder bertingkat menyebabkan DuckDB awalnya tidak menemukan file CSV (working directory tidak sesuai lokasi file)

## Output
Database `olist_analytics.duckdb` berisi 9 tabel mentah:
`customers`, `geolocation`, `order_items`, `order_payments`, `order_reviews`, `orders`, `products`, `sellers`, `category_translation`

## Kesimpulan
Seluruh data sumber berhasil dikumpulkan dan dimuat ke dalam database tanpa kehilangan baris (row count sesuai file asli). Data pada tahap ini masih dalam kondisi mentah, belum diperiksa kualitasnya. Tahap selanjutnya adalah Data Profiling — memeriksa struktur, missing values, duplikat, dan validitas relasi antar tabel.
