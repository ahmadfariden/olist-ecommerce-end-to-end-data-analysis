# Step 10 — Insight & Recommendation

## Tujuan
Mengubah hasil analisis menjadi rekomendasi bisnis yang dapat ditindaklanjuti, dengan mengidentifikasi insight actionable, mengkuantifikasi peluang dan risiko, mengembangkan rekomendasi berbasis data, serta mengestimasi potensi dampak bisnis.

## Input
- Dashboard KPI (5 halaman: Executive Summary, Delivery & Review Analysis, Product & Category Performance, Geographic Analysis, Customer & Seller Insights)
- Hasil EDA (Step 7)
- Analytical Dataset (Step 8): `analytical_orders`, `analytical_category_performance`, `analytical_state_performance`, `analytical_customer`, `seller_performance_full`
- Business Questions dan KPI dari Business Understanding (Step 1)

---

## Key Findings

1. **Korelasi kuat antara delivery time dan review score** — order dengan rating 5 bintang rata-rata dikirim dalam 10,6 hari, sedangkan rating 1 bintang rata-rata 21,3 hari (2x lebih lama)
2. **Disparitas geografis yang signifikan** — negara bagian SP (hub logistik utama) memiliki delivery tercepat (8,7 hari) dan rating tertinggi (4,25); wilayah utara/terpencil seperti RR, AP, PA memiliki delivery 2-3x lebih lama dengan rating lebih rendah
3. **Repeat purchase rate sangat rendah** — 94,3% customer (90.557 dari 96.037) hanya melakukan 1 kali pembelian
4. **Rating seller tidak stabil pada volume order rendah** — standard deviation rating menurun dari 1,38 (seller dengan 1 order) menjadi 0,29 (seller dengan 100+ order); 532 seller hanya memiliki 1 order dan berisiko besar mendapat rating ekstrem
5. **Panjang komentar review berkorelasi terbalik dengan rating** — review 1 bintang rata-rata 99,9 karakter, review 5 bintang rata-rata 51,8 karakter
6. **Distribusi revenue kategori tidak merata** — kategori `health_beauty`, `watches_gifts`, dan `bed_bath_table` mendominasi revenue, berbeda dari kategori dengan rating tertinggi
7. **On-time delivery rate 91,89%**, dengan outlier ekstrem hingga 210 hari pengiriman pada sejumlah kecil order

---

## Business Impact Analysis

| Temuan | Dampak Bisnis |
|---|---|
| Korelasi delivery-review | Setiap keterlambatan pengiriman berpotensi langsung menurunkan rating platform secara agregat, yang pada gilirannya mempengaruhi kepercayaan calon customer baru (rating menjadi social proof di marketplace) |
| Disparitas geografis | Customer di wilayah utara/terpencil mengalami pengalaman belanja yang jauh lebih buruk, berisiko churn lebih tinggi dan berpotensi merusak ekspansi pasar di wilayah tersebut |
| Repeat purchase rendah | Akuisisi customer baru menjadi beban biaya berulang tanpa cukup kompensasi dari customer lifetime value — model bisnis bergantung pada customer acquisition yang mahal dan berkelanjutan |
| Rating seller tidak stabil | Keputusan bisnis (partnership, promosi, penalti) yang menggunakan rating mentah tanpa mempertimbangkan volume berisiko salah menilai seller kecil yang sebenarnya baik, atau sebaliknya |
| Panjang komentar vs rating | Sumber daya customer service dapat diprioritaskan berdasarkan estimasi tingkat urgensi keluhan, bukan hanya rating angka semata |
| Distribusi kategori tidak merata | Strategi marketing dan inventory yang seragam untuk semua kategori berpotensi tidak efisien, mengingat kontribusi revenue yang timpang |

---

## Root Cause Analysis

- **Delivery-review correlation:** kemungkinan besar disebabkan oleh keterbatasan infrastruktur logistik yang belum merata di seluruh wilayah Brasil, bukan oleh kualitas produk atau seller
- **Disparitas geografis:** SP sebagai hub logistik utama memiliki jaringan distribusi yang lebih matang; wilayah utara secara geografis lebih terpencil dan kemungkinan bergantung pada rute pengiriman yang lebih panjang/terbatas
- **Repeat purchase rendah:** dapat disebabkan oleh kurangnya program retensi customer, pengalaman pengiriman yang tidak konsisten (temuan #1 dan #2), atau sifat marketplace yang memang didominasi pembelian sekali pakai untuk kategori tertentu (misal barang tahan lama)
- **Rating seller tidak stabil:** merupakan konsekuensi statistik alami (hukum bilangan besar) — bukan kesalahan seller itu sendiri, melainkan keterbatasan jumlah sampel review yang tersedia

---

## Recommendations

1. **Prioritaskan perbaikan logistik di wilayah dengan delivery time tertinggi** (RR, AP, AM, PA, MA) — evaluasi kemitraan dengan jasa kurir lokal atau regional hub tambahan di luar SP
2. **Terapkan sistem monitoring proaktif untuk order berisiko delay** — order dengan estimasi delivery time di atas rata-rata wilayah dapat diberi perhatian khusus (misal notifikasi progres tambahan ke customer) untuk memitigasi dampak terhadap rating
3. **Bangun program retensi customer** (loyalty program, diskon pembelian kedua, reminder pasca-pembelian) untuk meningkatkan repeat purchase rate, khususnya menyasar 90.557 customer one-time buyer
4. **Gunakan Bayesian averaging atau minimum threshold** (contoh: minimal 5-10 order) dalam kalkulasi rating seller yang digunakan untuk keputusan bisnis, agar tidak keliru menilai seller bervolume rendah
5. **Terapkan sistem flagging otomatis pada review dengan komentar panjang** sebagai indikator prioritas tinggi untuk ditinjau tim customer service, terlepas dari rating numeriknya
6. **Evaluasi strategi kategori produk** — kategori dengan revenue tinggi namun rating rendah (jika ditemukan) perlu audit kualitas produk/seller; kategori dengan rating tinggi namun revenue rendah berpotensi untuk ekspansi marketing

---

## Expected Business Impact

| Rekomendasi | Estimasi Dampak |
|---|---|
| Perbaikan logistik wilayah tertinggal | Berpotensi meningkatkan rata-rata review score di wilayah RR/AP/AM/PA/MA mendekati rata-rata nasional (dari ~3,8-3,9 menuju ~4,1-4,2), berdasarkan pola korelasi delivery-review yang ditemukan |
| Program retensi customer | Peningkatan repeat purchase rate sebesar beberapa poin persentase berpotensi menurunkan average customer acquisition cost secara signifikan, mengingat basis one-time buyer saat ini mencapai 90.557 orang |
| Rating seller berbobot volume | Mengurangi risiko keputusan bisnis yang salah terhadap 532 seller bervolume order 1 yang rentan mendapat rating ekstrem tidak representatif |
| Monitoring delivery proaktif | Berpotensi mengurangi proporsi order dengan delay ekstrem (P95: 29 hari, maksimum: 210 hari) yang berkontribusi besar terhadap rating rendah |

## Priority Matrix

| Rekomendasi | Dampak Bisnis | Kompleksitas Implementasi | Prioritas |
|---|---|---|---|
| Bayesian averaging rating seller | Sedang | Rendah (perubahan logika kalkulasi) | **Tinggi** — cepat diimplementasi, langsung mengurangi risiko keputusan salah |
| Monitoring delivery proaktif | Tinggi | Sedang | **Tinggi** |
| Flagging review komentar panjang | Sedang | Rendah | **Sedang** |
| Program retensi customer | Tinggi | Sedang-Tinggi | **Tinggi** — dampak besar namun perlu perencanaan lebih matang |
| Perbaikan logistik wilayah tertinggal | Tinggi | Tinggi (investasi infrastruktur/kemitraan) | **Sedang** — dampak besar tapi butuh waktu dan biaya lebih besar |
| Evaluasi strategi kategori | Sedang | Rendah | **Sedang** |

---

## Output
Daftar 7 key findings, 6 rekomendasi bisnis dengan estimasi dampak, dan priority matrix yang siap dipresentasikan kepada stakeholder (Management, Operations/Logistics, Customer Service, Product Team) sesuai yang diidentifikasi pada Business Understanding.

## Kesimpulan
Analisis end-to-end terhadap data e-commerce Olist berhasil mengidentifikasi sejumlah insight kritis yang saling berkaitan — mulai dari korelasi delivery-review yang kuat, disparitas geografis dalam kualitas layanan, rendahnya retensi customer, hingga keterbatasan metodologis dalam penilaian rating seller. Rekomendasi yang dihasilkan bersifat actionable dengan tingkat kompleksitas implementasi yang bervariasi, memungkinkan perusahaan memprioritaskan langkah dengan dampak tinggi namun kompleksitas rendah terlebih dahulu (rating seller berbobot volume, monitoring delivery), sambil merencanakan inisiatif jangka panjang yang lebih kompleks (perbaikan infrastruktur logistik, program retensi). Tahap selanjutnya adalah Step 11 — Documentation, merangkum seluruh metodologi dan temuan proyek secara menyeluruh.
