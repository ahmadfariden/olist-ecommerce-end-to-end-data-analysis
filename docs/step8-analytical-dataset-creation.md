# Step 8 — Analytical Dataset Creation

## Tujuan
Membangun tabel-tabel analitis yang siap digunakan untuk pelaporan dan visualisasi (business-ready), berfokus pada kebutuhan KPI, serta mengembangkan dataset pada level customer, produk, seller, dan geografis yang telah dioptimalkan sehingga dapat langsung diimpor ke Power BI tanpa transformasi tambahan.

## Input
Tabel hasil Step 6 dan 7: `orders`, `customers`, `order_items`, `products_clean`, `category_translation`, `order_reviews_clean`, `seller_performance_full`

## Proses Analisis
- Membangun tabel master level order (`analytical_orders`) yang menggabungkan data delivery, review, dan geografis dalam satu baris per order
- Membangun tabel agregasi penjualan bulanan (`analytical_monthly_sales`)
- Membangun tabel performa kategori produk (`analytical_category_performance`)
- Membangun tabel performa geografis per negara bagian (`analytical_state_performance`)
- Membangun tabel segmentasi customer one-time vs repeat (`analytical_customer`)
- Mengekspor seluruh tabel analitis ke format CSV untuk diimpor ke Power BI

## Temuan
- Tabel `analytical_orders` menjadi tabel terbesar (20.913 KB) karena granularitasnya 1 baris per order (~96.470 baris), mencakup seluruh dimensi kunci: delivery days, on-time flag, review score, dan panjang komentar
- Seluruh 6 tabel berhasil dibuat dan diekspor tanpa error, dengan ukuran file yang proporsional terhadap granularitas masing-masing tabel
- `seller_performance_full` dari Step 6 tidak perlu dibuat ulang — langsung digunakan sebagai tabel analitis karena strukturnya sudah sesuai kebutuhan dashboard

## Output
CSV hasil ekspor, siap diimpor ke Power BI:
- `analytical_orders.csv` — tabel master level order
- `analytical_monthly_sales.csv` — agregasi penjualan bulanan
- `analytical_category_performance.csv` — performa kategori produk
- `analytical_state_performance.csv` — performa geografis per state
- `analytical_customer.csv` — segmentasi customer (one-time vs repeat)
- `seller_performance_full.csv` — performa seller (dari Step 6)

## Kesimpulan
Seluruh tabel analitis yang dibutuhkan untuk membangun dashboard telah berhasil dibuat dan diekspor. Setiap tabel dirancang agar dapat langsung digunakan di Power BI tanpa memerlukan kalkulasi tambahan (DAX) yang berat, karena seluruh metrik penting sudah dihitung di tingkat SQL. Tahap selanjutnya adalah Step 9 — Visualization & Dashboard Development, membangun dashboard interaktif berdasarkan tabel-tabel ini.
