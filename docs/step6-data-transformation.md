# Step 6 — Data Transformation

## Tujuan
Membuat calculated fields dan metrik turunan, mengagregasi data transaksional menjadi tampilan analitis, serta menstandarkan atribut bisnis untuk mempersiapkan data sebelum digunakan pada tahap EDA dan Analytical Dataset Creation.

## Input
Tabel hasil Step 5: `orders`, `order_items`, `order_payments`, `order_reviews_clean`, `products_clean`, `sellers`, `category_translation`

## Proses Analisis
- Menghitung KPI dasar Sales Performance (total order, total revenue, rata-rata nilai item)
- Membuat agregasi revenue bulanan (trend)
- Menghitung metrik Delivery Performance (rata-rata hari pengiriman, on-time delivery rate)
- Menganalisis korelasi antara delivery time dan review score
- Menghitung revenue per kategori produk (dengan terjemahan nama kategori)
- Menganalisis payment behavior per metode pembayaran
- Membuat tabel agregasi Seller Performance (revenue, jumlah order, rating rata-rata per seller)
- Memvalidasi hipotesis risk dari Business Understanding — hubungan antara volume order seller dan stabilitas rating

## Temuan
- **Sales:** 96.478 order delivered menghasilkan total revenue 15.419.773,75 dengan rata-rata nilai item 139,93
- **Delivery:** rata-rata waktu pengiriman 12,5 hari; on-time delivery rate 91,89% (88.644 dari 96.470 order)
- **Korelasi delivery vs review (insight utama):** hubungan linear yang jelas — review 5 bintang rata-rata 10,6 hari pengiriman, review 1 bintang rata-rata 21,3 hari (2x lebih lama). Keterlambatan pengiriman berkorelasi langsung dengan penurunan kepuasan customer
- **Kategori produk:** `health_beauty`, `watches_gifts`, dan `bed_bath_table` menjadi 3 kategori dengan revenue tertinggi — terdapat variasi signifikan antar kategori (berbeda dari pola merata pada project pertama)
- **Payment:** `credit_card` mendominasi 81% transaksi dengan rata-rata 3,5 kali cicilan; `boleto` di posisi kedua
- **Seller performance:** seller dengan revenue tertinggi belum tentu memiliki jumlah order terbanyak — mengindikasikan perbedaan strategi (volume tinggi harga rendah vs volume rendah harga tinggi)
- **Validasi risk assumption (konfirmasi):** standard deviation rating seller menurun konsisten seiring naiknya volume order — dari 1,38 (seller dengan 1 order) menjadi 0,29 (seller dengan 100+ order), penurunan hampir 5 kali lipat. Seller bervolume order rendah (532 seller dengan hanya 1 order) rentan mendapat rating ekstrem hanya dari 1 pengalaman customer

## Output
- `seller_performance` — metrik dasar (revenue, jumlah order, freight) per seller
- `seller_performance_full` — `seller_performance` + rata-rata review score dan jumlah review per seller
- Ringkasan metrik: Sales Performance, Delivery Performance, Revenue per Kategori, Payment Behavior

## Kesimpulan
Data transformation menghasilkan sejumlah insight kunci yang siap dikuantifikasi lebih lanjut, terutama korelasi delivery time terhadap review score dan validasi risiko ketidakstabilan rating pada seller bervolume rendah — keduanya berpotensi menjadi rekomendasi bisnis yang actionable. Tahap selanjutnya adalah Exploratory Data Analysis (EDA) untuk menggali pola tambahan sebelum data dirangkum menjadi Analytical Dataset.
