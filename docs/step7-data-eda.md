# Step 7 — Exploratory Data Analysis (EDA)

## Tujuan
Menganalisis tren, distribusi, dan pola tambahan pada data yang belum tersentuh di tahap Data Transformation, mengidentifikasi korelasi dan faktor pendorong (key drivers), mendeteksi perilaku tidak biasa dan outlier, serta membangkitkan hipotesis baru untuk analisis lebih dalam.

## Input
Tabel hasil Step 6: `orders`, `customers`, `order_payments`, `order_reviews_clean`, `seller_performance_full`

## Proses Analisis
- Analisis distribusi order berdasarkan hari dalam seminggu dan jam
- Analisis distribusi percentile delivery time (bukan hanya rata-rata)
- Analisis delivery performance dan review score per negara bagian (state)
- Analisis frekuensi repeat purchase berbasis `customer_unique_id`
- Analisis korelasi jumlah cicilan (installment) terhadap nilai transaksi
- Analisis korelasi panjang komentar review terhadap review score

## Temuan
- **Pola hari:** order lebih ramai pada hari kerja (Senin-Kamis, 14.000–15.700 order), menurun pada akhir pekan (Sabtu-Minggu, 10.500–11.600 order)
- **Pola jam:** aktivitas rendah pada dini hari (jam 2–5), meningkat mulai jam 9 pagi hingga jam 10 malam — pola aktivitas harian yang wajar
- **Distribusi delivery time:** median 10 hari, namun P95 mencapai 29 hari dan nilai maksimum 210 hari — terdapat long tail ekstrem yang memerlukan investigasi lebih lanjut
- **Geographic analysis (insight kuat):** negara bagian SP (São Paulo, hub logistik utama) memiliki delivery tercepat (8,7 hari) sekaligus review score tertinggi (4,25); negara bagian yang lebih jauh dari pusat seperti PA dan MA memiliki delivery terlama (21,5–23,7 hari) dan review score terendah (3,83–3,91) — memperkuat insight korelasi delivery-review dengan dimensi geografis
- **Repeat purchase sangat rendah:** 94,3% customer (90.557 dari total) hanya melakukan 1 kali order; hanya sekitar 5,7% yang melakukan pembelian berulang — mengindikasikan customer retention adalah area yang perlu perhatian
- **Installment vs nilai transaksi:** pola positif yang jelas — semakin banyak cicilan, semakin besar nilai transaksi (1x: rata-rata 95,87; 10x+: rata-rata 356,81)
- **Panjang komentar vs review score (insight menarik):** hubungan terbalik yang konsisten — review score 5 memiliki rata-rata panjang komentar terpendek (51,8 karakter), review score 1 memiliki rata-rata terpanjang (99,9 karakter), hampir 2x lipat — customer yang kecewa cenderung menulis penjelasan lebih detail

## Output
- Daftar pola dan korelasi tambahan yang memperkaya insight utama (delivery vs review, geographic, customer retention)
- Kandidat hipotesis untuk investigasi lanjutan: outlier delivery time 210 hari

## Kesimpulan
EDA menghasilkan beberapa insight pendukung yang memperkuat temuan utama dari Data Transformation, khususnya dimensi geografis pada korelasi delivery-review, serta menemukan area baru yang signifikan yaitu rendahnya repeat purchase rate. Ditemukan pula outlier ekstrem pada delivery time yang memerlukan investigasi sebelum masuk ke tahap Analytical Dataset Creation. Tahap selanjutnya adalah Step 8 — membangun tabel analitis yang siap digunakan untuk dashboard.
