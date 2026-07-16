# Step 9 — Visualization & Dashboard Development

## Dashboard Pages

Dashboard Power BI dibangun dalam **5 halaman**:

1. Executive Summary
2. Delivery & Review Analysis
3. Product & Category Performance
4. Geographic Analysis
5. Customer & Seller Insights

---

## Page Purpose

| Halaman | Tujuan |
|---|---|
| **Executive Summary** | Memberikan ringkasan KPI utama bisnis secara keseluruhan (order, revenue, delivery, review) dalam satu pandangan cepat, serta menunjukkan tren revenue bulanan |
| **Delivery & Review Analysis** | Menjawab pertanyaan inti proyek — bagaimana hubungan antara performa pengiriman dan kepuasan customer — serta mengidentifikasi order dengan keterlambatan ekstrem |
| **Product & Category Performance** | Mengidentifikasi kategori produk mana yang paling berkontribusi terhadap revenue dan mana yang memiliki kepuasan customer tertinggi |
| **Geographic Analysis** | Menilai kesenjangan performa (delivery, review, on-time rate) antar negara bagian di Brasil |
| **Customer & Seller Insights** | Memahami komposisi tipe customer (repeat vs one-time) serta mengevaluasi performa seller dari sisi revenue dan stabilitas rating |

---

## Visualizations

### Halaman 1 — Executive Summary
- Card: Total Orders, Total Revenue, Average Delivery Days, On-Time Delivery Rate, Average Review Score
- Line Chart: Monthly Revenue Trend

### Halaman 2 — Delivery & Review Analysis
- Card: On-Time Delivery Rate
- Bar Chart: Average Delivery Days by Review Score
- Bar Chart: Average Comment Length by Review Score
- Table: Extreme Delivery Delay (Outlier Check, filter delivery_days > 30)
- Bar Chart: Delivery Days Frequency Distribution

### Halaman 3 — Product & Category Performance
- Bar Chart: Top 15 Categories by Revenue
- Bar Chart: Top 10 Categories by Review Score
- Table: Category Performance Summary

### Halaman 4 — Geographic Analysis
- Bar Chart: Top 10 Orders by State
- Bar Chart: Top 10 Average Review Score by State
- Bar Chart: Top 10 Average Delivery Days by State
- Table: State Performance Summary

### Halaman 5 — Customer & Seller Insights
- Pie Chart: Customer Type Distribution (One-time Buyer vs Repeat Customer)
- Bar Chart: Average Spending by Customer Type
- Scatter Chart: Seller Order Volume vs Review Score
- Bar Chart: Top 10 Sellers by Revenue
- Table: Top 10 Seller Details

---

## Business Questions

| Halaman | Pertanyaan Bisnis yang Dijawab |
|---|---|
| **Executive Summary** | Bagaimana performa bisnis secara keseluruhan? Bagaimana tren penjualan dari waktu ke waktu? |
| **Delivery & Review Analysis** | Apakah keterlambatan pengiriman mempengaruhi kepuasan customer? Order mana saja yang mengalami keterlambatan ekstrem dan perlu investigasi lebih lanjut? |
| **Product & Category Performance** | Kategori produk apa yang paling laris dan paling menguntungkan? Kategori mana yang perlu perhatian karena rating rendah meski revenue tinggi (atau sebaliknya)? |
| **Geographic Analysis** | Apakah lokasi geografis customer mempengaruhi kecepatan pengiriman dan kepuasan pelanggan? Wilayah mana yang memerlukan perbaikan layanan logistik? |
| **Customer & Seller Insights** | Berapa proporsi customer yang melakukan pembelian berulang? Seller mana yang berkinerja terbaik, dan apakah rating seller dapat diandalkan tanpa mempertimbangkan volume order? |
