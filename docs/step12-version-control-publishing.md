# Step 12 — Version Control & Publishing

## Tujuan
Mengelola versi proyek, menjaga reproducibility, dan mempublikasikan hasil analisis agar dapat diakses oleh stakeholder maupun recruiter.

## Input
- Documentation (Step 11)
- SQL Scripts (Step 3–8)
- Analytical Dataset (Step 8)
- Dashboard (Step 9)
- Insights & Recommendations (Step 10)

---

## Repository Structure

```
olist-ecommerce-analytics/
│
├├── README.md

├── docs/
│   ├── step1-business-understanding.md
│   ├── step2-data-collection.md
│   ├── ...
│   └── step12-version-control-publishing.md

├── sql/
│   ├── 03_data_profiling.sql
│   ├── 04_data_cleaning.sql
│   ├── ...
│   └── 08_analytical_dataset_creation.sql

├── dashboard/
│   └── olist-ecommerce-analytics.pbix

├── screenshots/
│   ├── 01_executive_summary.png
│   ├── ...
│   └── 05_customer_seller_insights.png

└── documentation/
    ├── data_dictionary.md
    ├── metric_definitions.md
    ├── assumptions.md
    ├── data_quality_report.md
    └── project_summary.md
```

> **Catatan:** dataset mentah (CSV asli dari Kaggle) dan file `.duckdb` tidak disertakan dalam repository karena ukurannya besar. Sumber data dan langkah reproduksi dijelaskan pada README dan `step11-documentation.md`.

---

## Version Control

Proyek dikelola menggunakan Git dengan repository di GitHub. Setiap tahap pipeline (Step 1–12) didokumentasikan sebagai unit kerja yang independen, memudahkan pelacakan progres proyek secara kronologis. Seluruh perubahan pada file dokumentasi, SQL, maupun dashboard dilacak melalui riwayat commit, sehingga proses analisis dapat ditelusuri ulang dari awal hingga akhir.

---

## Commit Strategy

Penamaan commit mengikuti format deskriptif yang mencerminkan tahap pipeline yang sedang dikerjakan, contoh:

- `Add complete project: SQL, dashboard, documentation, and screenshots`
- `Fix data type issue: convert avg_review_score to decimal number`
- `Add Step 10 - Insight and Recommendation documentation`

Untuk proyek portofolio berskala kecil-menengah seperti ini, seluruh perubahan dilakukan langsung pada branch `main` tanpa penggunaan branch terpisah, mengingat tidak ada kebutuhan kolaborasi paralel.

---

## Publishing Process

1. Menyiapkan struktur folder repository sesuai skema di atas
2. Mengunggah seluruh file dokumentasi (`.md`), SQL (`.sql`), file dashboard (`.pbix`), dan screenshot ke masing-masing folder yang sesuai
3. Menulis `README.md` sebagai halaman utama yang merangkum keseluruhan proyek dan menautkan ke seluruh dokumentasi pendukung
4. Melakukan commit dan push ke repository GitHub publik
5. Memverifikasi tampilan repository di GitHub, memastikan diagram ERD (format Mermaid) dan gambar screenshot ter-render dengan benar

---

## Portfolio Assets

| Aset | Lokasi | Deskripsi |
|---|---|---|
| Dashboard Power BI | `dashboard/olist-ecommerce-analytics.pbix` | File dashboard interaktif 5 halaman |
| Screenshot dashboard | `screenshots/` | 5 gambar, satu per halaman dashboard |
| Dokumentasi proses bisnis | `dokumentasi_bisnis_atau_proses/` | 12 file `.md`, satu per tahap pipeline |
| SQL scripts | `dokumentasi_teknis_sql/` | 6 file `.sql` (Step 3–8), lengkap dengan komentar tujuan, query, dan hasil |
| README | `README.md` | Ringkasan proyek, key findings, dan navigasi ke seluruh dokumentasi |

---

## Reproducibility Validation

Sebelum proyek dipublikasikan, dilakukan validasi ulang terhadap kemampuan reproduksi:

- Seluruh query pada folder `dokumentasi_teknis_sql/` dapat dijalankan berurutan dari Step 3 hingga Step 8 tanpa error, menggunakan database DuckDB yang dibangun dari 9 file CSV sumber
- Panduan reproduksi pada `step11-documentation.md` telah diuji langkah demi langkah, termasuk catatan penting terkait pengaturan tipe data (Decimal Number, locale English United States) yang sebelumnya menjadi sumber kesalahan saat proses import ke Power BI
- Seluruh tabel analitis hasil ekspor (`analytical_orders`, `analytical_category_performance`, `analytical_state_performance`, `analytical_customer`, `seller_performance_full`) diverifikasi jumlah barisnya sebelum dan sesudah proses refresh di Power BI, untuk memastikan tidak ada duplikasi data

---

## Output
Repository GitHub yang lengkap, terdokumentasi, dan siap dijadikan portfolio.

## Kesimpulan
Proyek telah dipublikasikan dengan struktur yang terorganisir dan dapat digunakan sebagai referensi analisis maupun portfolio profesional. Seluruh 12 tahap pipeline — dari Business Understanding hingga Version Control & Publishing — terdokumentasi secara konsisten dan dapat dipelajari maupun direproduksi oleh pihak lain, menjadikan proyek ini representasi lengkap dari kemampuan analisis data end-to-end.
