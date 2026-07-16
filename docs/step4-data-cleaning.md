# Step 4 — Data Cleaning

## Tujuan
Menindaklanjuti seluruh temuan dari Data Profiling dengan keputusan penanganan yang tepat dan terdokumentasi — baik berupa perbaikan langsung, penandaan (flagging), maupun penetapan standar filter untuk digunakan di tahap analisis selanjutnya. Tahap ini bertujuan menghasilkan dataset yang dapat dipercaya (trustworthy) untuk dianalisis, tanpa kehilangan informasi asli secara tidak perlu.

## Input
- Tabel mentah dari Step 2: `order_payments`, `products`, `category_translation`
- Daftar 7 temuan data quality dari Step 3 (Data Profiling)

## Proses Analisis
- Investigasi konteks 9 baris `payment_value = 0` (pengecekan `payment_type`)
- Investigasi 4 produk dengan `product_weight_g = 0` (pengecekan kategori dan dimensi)
- Investigasi 13 baris orphan pada relasi `products` → `category_translation` (pengelompokan `DISTINCT` nama kategori)
- Penambahan entri baru ke `category_translation` untuk 2 kategori yang belum terdaftar
- Pembuatan tabel `products_clean` dengan kolom flag (`is_weight_anomaly`, `is_missing_category`)
- Penetapan standar filter untuk analisis delivery time (menangani 8 anomali status "delivered" tanpa tanggal)
- Verifikasi hasil setiap tindakan cleaning

## Temuan
- **Payment bernilai 0:** seluruhnya berasal dari `payment_type` "voucher" atau "not_defined" — legitimate (bagian dari mekanisme split payment), bukan error
- **Produk berat 0 gram:** seluruh 4 produk berasal dari kategori dan dimensi yang identik — kemungkinan data entry error, namun berdampak sangat kecil (0,01% dari total produk)
- **Kategori tanpa terjemahan:** hanya berasal dari 2 nama kategori unik, dengan makna yang dapat diterjemahkan secara langsung
- Setelah penambahan 2 entri kategori, orphan record pada relasi `products` → `category_translation` berhasil menjadi 0
- Flagging pada `products_clean` berhasil menandai tepat 4 baris `is_weight_anomaly` dan 610 baris `is_missing_category`, sesuai temuan awal di Step 3

## Output
- `order_reviews_clean` — 98.673 baris, 1:1 dengan `order_id` (dibuat pada Step 3, digunakan sebagai bagian dari cleaning)
- `category_translation` (diperbarui) — ditambahkan 2 baris terjemahan kategori baru
- `products_clean` — seluruh kolom `products` asli ditambah 2 kolom flag (`is_weight_anomaly`, `is_missing_category`)
- Standar filter delivery time: `WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL`
- Catatan metodologis: analisis teks review dibatasi pada subset ±41,3% data yang memiliki `review_comment_message`

## Kesimpulan
Seluruh 7 temuan dari Data Profiling telah ditindaklanjuti dengan pendekatan yang disesuaikan pada masing-masing kasus — sebagian diperbaiki langsung (kategori tanpa terjemahan), sebagian ditandai tanpa dihapus (produk anomali berat dan kategori kosong), dan sebagian dikonfirmasi legitimate sehingga tidak memerlukan perubahan (payment voucher bernilai 0, missing review comment). Prinsip yang diterapkan adalah investigasi sebelum bertindak dan preservasi data sebisa mungkin, dibanding penghapusan langsung. Tahap selanjutnya adalah Data Modeling — merancang struktur relasi antar tabel yang telah bersih ini untuk mendukung proses transformasi dan analisis berikutnya.
