# Olist E-Commerce Analytics — End-to-End Data Analysis Project

Project analisis data e-commerce end-to-end menggunakan data transaksi nyata dari Olist (Brasil): mulai dari data profiling & cleaning yang genuine, data modeling, transformasi SQL, hingga dashboard interaktif di Power BI. Dibangun mengikuti pipeline standar data analyst 12 tahap.

---

## 📌 Ringkasan Project

Menganalisis **±96.470 order yang berhasil terkirim** dari platform marketplace Olist (Brasil), mengintegrasikan 9 tabel data lintas fungsi bisnis (Sales, Product, Customer/CRM, Supplier/Partner, Keuangan, Customer Service, GPS/Logistik) untuk menghasilkan insight actionable — termasuk validasi korelasi delivery time terhadap kepuasan customer, analisis kesenjangan geografis, dan evaluasi stabilitas rating seller.

**Temuan utama:** order dengan rating 5 bintang rata-rata dikirim dalam 10,6 hari, sedangkan rating 1 bintang rata-rata 21,3 hari (2x lebih lama) — korelasi delivery time terhadap kepuasan customer terbukti sangat kuat. Ditemukan juga bahwa rating rata-rata seller tidak stabil pada volume order rendah, dan repeat purchase rate hanya sekitar 5,7%.

📄 Baca lengkap: [`documentation/project_summary.md`](./documentation/project_summary.md)

---

## 🗂️ Struktur Repository

```
olist-ecommerce-analytics/
│
├── README.md
│
├── docs/
│   ├── step1-business-understanding.md
│   ├── step2-data-collection.md
│   ├── step3-data-profiling.md
│   ├── step4-data-cleaning.md
│   ├── step5-data-modeling.md
│   ├── step6-data-transformation.md
│   ├── step7-data-eda.md
│   ├── step8-analytical-dataset-creation.md
│   ├── step9-visualization-dashboard-development.md
│   ├── step10-insight-recommendation.md
│   ├── step11-documentation.md
│   └── step12-version-control-publishing.md
│
├── sql/
│   ├── 03_data_profiling.sql
│   ├── 04_data_cleaning.sql
│   ├── 05_data_modeling.sql
│   ├── 06_data_transformation.sql
│   ├── 07_data_eda.sql
│   └── 08_analytical_dataset_creation.sql
│
├── dashboard/
│   └── olist-ecommerce-analytics.pbix
│
├── screenshots/
│   ├── 01_Executive_Summary.png
│   ├── 02_Delivery_and_Review_Analysis.png
│   ├── 03_Product_and_Category_Performance.png
│   ├── 04_Geographic_Analysis.png
│   └── 05_Customer_and_Seller_Insights.png
│
└── documentation/
    ├── data_dictionary.md
    ├── metric_definitions.md
    ├── assumptions.md
    ├── data_quality_report.md
    └── project_summary.md
```

> **Catatan:** dataset mentah (9 CSV asli dari Kaggle) dan file `.duckdb` tidak disertakan dalam repository karena ukurannya besar. Lihat bagian "Cara Reproduksi" di bawah untuk mengunduh dan menyiapkannya sendiri.

---

## 🔄 Pipeline yang Digunakan

| Tahap | Status | Dokumentasi |
|---|---|---|
| 1. Business Understanding | ✅ | [`docs/step1-business-understanding.md`](./docs/step1-business-understanding.md) |
| 2. Data Collection | ✅ | [`docs/step2-data-collection.md`](./docs/step2-data-collection.md) |
| 3. Data Profiling | ✅ | [`docs/step3-data-profiling.md`](./docs/step3-data-profiling.md), [`sql/03_data_profiling.sql`](./sql/03_data_profiling.sql) |
| 4. Data Cleaning | ✅ | [`docs/step4-data-cleaning.md`](./docs/step4-data-cleaning.md), [`sql/04_data_cleaning.sql`](./sql/04_data_cleaning.sql) |
| 5. Data Modeling | ✅ | [`docs/step5-data-modeling.md`](./docs/step5-data-modeling.md), [`sql/05_data_modeling.sql`](./sql/05_data_modeling.sql) |
| 6. Data Transformation | ✅ | [`docs/step6-data-transformation.md`](./docs/step6-data-transformation.md), [`sql/06_data_transformation.sql`](./sql/06_data_transformation.sql) |
| 7. EDA | ✅ | [`docs/step7-data-eda.md`](./docs/step7-data-eda.md), [`sql/07_data_eda.sql`](./sql/07_data_eda.sql) |
| 8. Analytical Dataset Creation | ✅ | [`docs/step8-analytical-dataset-creation.md`](./docs/step8-analytical-dataset-creation.md), [`sql/08_analytical_dataset_creation.sql`](./sql/08_analytical_dataset_creation.sql) |
| 9. Visualization & Dashboard | ✅ | [`docs/step9-visualization-dashboard-development.md`](./docs/step9-visualization-dashboard-development.md) |
| 10. Insight & Recommendation | ✅ | [`docs/step10-insight-recommendation.md`](./docs/step10-insight-recommendation.md) |
| 11. Documentation | ✅ | [`docs/step11-documentation.md`](./docs/step11-documentation.md), folder [`documentation/`](./documentation/) |
| 12. Version Control & Publishing | ✅ | [`docs/step12-version-control-publishing.md`](./docs/step12-version-control-publishing.md) |

---

## 🗃️ Sumber Data

Dataset: [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

| Tabel Sumber | Sumber Divisi | Jumlah Baris |
|---|---|---|
| `orders` | Sales / E-commerce | 99.441 |
| `order_items` | Sales / E-commerce | 112.650 |
| `customers` | Customer / CRM | 99.441 |
| `products` | Product Management | 32.951 |
| `sellers` | Supplier / Partner | 3.095 |
| `order_payments` | Keuangan | 103.886 |
| `order_reviews` | Customer Service / CRM | 99.224 |
| `geolocation` | GPS / Logistik | 1.000.163 |
| `category_translation` | Referensi / Master Data | 71 |

📄 Detail kolom lengkap: [`documentation/data_dictionary.md`](./documentation/data_dictionary.md)

**Catatan keterbatasan data:** dataset tidak menyertakan informasi biaya operasional/margin, sehingga analisis dibatasi pada sisi revenue, bukan profitabilitas.

---

## 🧰 Tools & Tech Stack

| Tools | Fungsi |
|---|---|
| **DuckDB** | Data profiling, cleaning, transformasi SQL |
| **SQL** | Seluruh query transformasi dan agregasi data |
| **Power BI** | Dashboard interaktif, visualisasi 5 halaman |
| **Mermaid.js** | Diagram ERD |

---

## 🏗️ Data Model

Snowflake-style relational model dengan orders sebagai fact table utama dan order_items sebagai fact table granular per item. Model terdiri dari 2 fact tables, 4 dimension tables, dan 2 reference tables yang mendukung analisis customer, product, seller, payment, review, dan logistics.

📄 Lihat diagram ERD lengkap: [`docs/step5-data-modeling.md`](./docs/step5-data-modeling.md)

---

## 📊 Dashboard — 5 Halaman

### 1. Executive Summary
![Executive Summary](./screenshots/01_Executive_Summary.png)

Ringkasan KPI utama (total order, revenue, delivery days, on-time rate, review score) dan tren revenue bulanan.

### 2. Delivery & Review Analysis
![Delivery and Review Analysis](./screenshots/02_Delivery_and_Review_Analysis.png)

Insight utama proyek — korelasi kuat antara waktu pengiriman dan review score, dilengkapi tabel outlier order dengan keterlambatan ekstrem.

### 3. Product & Category Performance
![Product and Category Performance](./screenshots/03_Product_and_Category_Performance.png)

Analisis kategori produk dengan revenue tertinggi dan kategori dengan review score terbaik.

### 4. Geographic Analysis
![Geographic Analysis](./screenshots/04_Geographic_Analysis.png)

Kesenjangan performa delivery dan review score antar negara bagian Brasil — SP sebagai hub logistik utama vs wilayah utara/terpencil.

### 5. Customer & Seller Insights
![Customer and Seller Insights](./screenshots/05_Customer_and_Seller_Insights.png)

Segmentasi customer (one-time buyer vs repeat customer) dan evaluasi performa seller, termasuk validasi ketidakstabilan rating pada seller bervolume rendah.

📄 Detail spesifikasi tiap visual: [`docs/step9-visualization-dashboard-development.md`](./docs/step9-visualization-dashboard-development.md)

---

## 🔑 Key Findings

1. **Korelasi delivery-review sangat kuat** — rating 5 bintang rata-rata 10,6 hari pengiriman, rating 1 bintang rata-rata 21,3 hari
2. **Disparitas geografis signifikan** — SP (hub logistik) tercepat & rating tertinggi; RR, AP, PA, MA (wilayah terpencil) 2-3x lebih lambat dengan rating lebih rendah
3. **Repeat purchase rate rendah** — hanya ±5,7% customer melakukan pembelian berulang
4. **Rating seller tidak stabil pada volume rendah** — 532 seller dengan hanya 1 order rentan mendapat rating ekstrem tidak representatif
5. **Panjang komentar review berkorelasi terbalik dengan rating** — review 1 bintang rata-rata hampir 2x lebih panjang dibanding review 5 bintang

📄 Insight lengkap & rekomendasi bisnis: [`docs/step10-insight-recommendation.md`](./docs/step10-insight-recommendation.md)

---

## 📚 Dokumentasi Tambahan

| Dokumen | Isi |
|---|---|
| [`documentation/data_dictionary.md`](./documentation/data_dictionary.md) | Definisi lengkap seluruh kolom di 9 tabel |
| [`documentation/metric_definitions.md`](./documentation/metric_definitions.md) | Rumus dan definisi seluruh KPI dashboard |
| [`documentation/assumptions.md`](./documentation/assumptions.md) | Asumsi, risiko, dan keterbatasan analisis |
| [`documentation/data_quality_report.md`](./documentation/data_quality_report.md) | Laporan lengkap hasil profiling & cleaning |
| [`documentation/project_summary.md`](./documentation/project_summary.md) | Ringkasan proyek end-to-end |

---

## 🚀 Cara Reproduksi Project Ini

1. Download dataset dari [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
2. Buka DuckDB, buat database baru: `duckdb olist_analytics.duckdb`
3. Muat 9 file CSV menjadi tabel (lihat [`docs/step2-data-collection.md`](./docs/step2-data-collection.md))
4. Jalankan seluruh query pada folder [`sql/`](./sql/) secara berurutan (Step 3 → Step 8)
5. Import file CSV hasil export (Step 8) ke Power BI menggunakan **Text/CSV**
6. **Penting:** pastikan kolom numerik desimal (`avg_review_score`, `avg_price`, dll) diatur sebagai **Decimal Number** dengan locale **English (United States)** di Power Query, untuk menghindari kesalahan pembacaan angka
7. Bangun visual dashboard sesuai spesifikasi di [`docs/step9-visualization-dashboard-development.md`](./docs/step9-visualization-dashboard-development.md)

---

## Author

**Ahmad Farid**

- Email: [ahmad.fariden@gmail.com](mailto:ahmad.fariden@gmail.com)
- LinkedIn: [linkedin.com/in/ahmadfariden](https://linkedin.com/in/ahmadfariden)
- GitHub: [github.com/ahmadfariden](https://github.com/ahmadfariden)

Project ini dibangun sebagai portofolio data analytics — mencakup pipeline lengkap dari data profiling & cleaning menggunakan data real, analisis berbasis SQL menggunakan DuckDB, hingga dashboard interaktif di Power BI.
