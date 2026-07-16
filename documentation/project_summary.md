# Project Summary

## Project Overview
Proyek ini merupakan analisis data end-to-end terhadap **Brazilian E-Commerce Public Dataset by Olist**, mencakup ±96.470 order yang berhasil terkirim. Analisis dilakukan mengikuti pipeline standar data analyst 12 tahap, mulai dari Business Understanding hingga Version Control & Publishing, menggunakan DuckDB (SQL) untuk pengolahan data dan Power BI untuk visualisasi dashboard interaktif.

## Business Problem
Perusahaan e-commerce membutuhkan pemahaman menyeluruh terhadap performa penjualan, efektivitas pengiriman, kepuasan customer, performa seller, serta faktor geografis yang mempengaruhi operasional bisnis — namun data yang tersedia tersebar di 9 tabel terpisah tanpa integrasi maupun validasi kualitas yang jelas.

## Objectives
1. Memahami tren penjualan dan performa bisnis secara keseluruhan
2. Mengevaluasi efektivitas pengiriman dan dampaknya terhadap kepuasan customer
3. Mengidentifikasi performa produk dan seller terbaik maupun yang memerlukan perhatian
4. Memahami perilaku pembayaran customer
5. Menilai pengaruh faktor geografis terhadap kualitas layanan

## Dataset Overview
9 tabel sumber (customers, orders, order_items, order_payments, order_reviews, products, sellers, geolocation, category_translation), mencakup 7 dari 17 fungsi bisnis yang dipetakan di awal proyek (Sales, Product, Customer/CRM, Supplier/Partner, Keuangan, Customer Service, GPS/Logistik). Detail lengkap tersedia di `data_dictionary.md`.

---

## Methodology

### Step 1 Business Understanding
Menetapkan business objectives, stakeholder, translasi masalah bisnis ke pertanyaan analitis, success criteria, serta asumsi dan risiko awal.

### Step 2 Data Collection
Memuat 9 file CSV mentah ke dalam database DuckDB (`olist_analytics.duckdb`) untuk pengolahan berbasis SQL.

### Step 3 Data Profiling
Memeriksa struktur, missing values, duplikat, referential integrity, dan outlier pada seluruh tabel. Ditemukan sejumlah data quality issue genuine, didokumentasikan lengkap pada `data_quality_report.md`.

### Step 4 Data Cleaning
Menindaklanjuti seluruh temuan profiling dengan pendekatan investigasi-sebelum-bertindak, mengutamakan flagging dibanding penghapusan data.

### Step 5 Data Modeling
Merancang skema snowflake dengan `orders` sebagai fact table utama, memvalidasi seluruh primary key dan foreign key.

### Step 6 Data Transformation
Menghitung metrik bisnis utama: Sales Performance, Delivery Performance, korelasi Delivery-Review, Category Performance, Payment Behavior, dan Seller Performance.

### Step 7 EDA
Menggali pola tambahan: distribusi waktu transaksi, percentile delivery time, performa geografis per state, repeat purchase rate, korelasi installment-nilai transaksi, dan korelasi panjang komentar-rating.

### Step 8 Analytical Dataset Creation
Membangun 6 tabel analitis siap pakai untuk Power BI: `analytical_orders`, `analytical_monthly_sales`, `analytical_category_performance`, `analytical_state_performance`, `analytical_customer`, `seller_performance_full`.

### Step 9 Dashboard Development
Membangun dashboard Power BI 5 halaman: Executive Summary, Delivery & Review Analysis, Product & Category Performance, Geographic Analysis, Customer & Seller Insights.

### Step 10 Insight & Recommendation
Merangkum 7 key findings menjadi 6 rekomendasi bisnis dengan estimasi dampak dan priority matrix.

---

## Key Findings

### Finding 1
Terdapat korelasi kuat antara waktu pengiriman dan review score — order dengan rating 5 bintang rata-rata dikirim dalam 10,6 hari, sedangkan rating 1 bintang rata-rata 21,3 hari (2x lebih lama).

### Finding 2
Repeat purchase rate sangat rendah (94,3% customer hanya melakukan 1 kali pembelian), dan rating seller tidak stabil pada volume order rendah (532 seller hanya memiliki 1 order, rentan mendapat rating ekstrem tidak representatif).

### Finding 3
Terdapat disparitas geografis signifikan — negara bagian SP (hub logistik utama) memiliki delivery tercepat dan rating tertinggi, sementara wilayah utara/terpencil (RR, AP, PA, MA) memiliki delivery 2-3x lebih lama dengan rating lebih rendah.

---

## Recommendations

### Recommendation 1
Terapkan Bayesian averaging atau minimum threshold jumlah order dalam kalkulasi rating seller yang digunakan untuk keputusan bisnis, guna menghindari penilaian keliru terhadap seller bervolume rendah.

### Recommendation 2
Bangun program retensi customer (loyalty program, reminder pasca-pembelian) untuk meningkatkan repeat purchase rate, serta terapkan sistem monitoring proaktif pada order berisiko delay tinggi.

### Recommendation 3
Prioritaskan perbaikan infrastruktur logistik di wilayah dengan delivery time tertinggi (RR, AP, AM, PA, MA) melalui evaluasi kemitraan kurir lokal atau penambahan hub distribusi regional.

---

## Business Impact
Implementasi rekomendasi berpotensi: (1) meningkatkan rata-rata review score di wilayah tertinggal mendekati rata-rata nasional, (2) menurunkan customer acquisition cost melalui peningkatan repeat purchase rate dari basis 90.557 one-time buyer, dan (3) mengurangi risiko keputusan bisnis yang keliru terhadap seller bervolume rendah.

## Tools & Technologies
- **DuckDB** — data profiling, cleaning, transformasi SQL
- **SQL** — seluruh query analisis dan agregasi
- **Power BI** — dashboard interaktif 5 halaman
- **Mermaid.js** — diagram ERD

## Deliverables
- Dataset tervalidasi dan bersih (dengan dokumentasi keputusan cleaning)
- Data model (star/snowflake schema) dengan ERD
- Dashboard KPI interaktif 5 halaman
- Insight dan rekomendasi bisnis dengan estimasi dampak
- Dokumentasi proyek lengkap (12 tahap pipeline + data dictionary, metric definitions, assumptions, data quality report)
- Repository GitHub publik

## Repository Structure
```
olist-ecommerce-analytics/
├── README.md
├── docs/                    (12 file dokumentasi proses, Step 1-12)
├── sql/                     (6 file SQL, Step 3-8)
├── dashboard/                (file .pbix)
├── screenshots/              (5 gambar dashboard)
└── documentation/            (data_dictionary, metric_definitions, assumptions, data_quality_report, project_summary)
```

## Conclusion
Proyek ini berhasil mengintegrasikan 9 tabel data e-commerce nyata menjadi dashboard analitis yang komprehensif, dengan proses data quality assessment yang genuine dan insight bisnis yang actionable serta terkuantifikasi. Metodologi yang diterapkan — mulai dari investigasi data quality yang mendalam hingga priority matrix rekomendasi — mendemonstrasikan kemampuan analisis data end-to-end yang dapat direproduksi dan dipelajari oleh pihak lain.
