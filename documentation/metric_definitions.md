# Metric Definitions

## Overview
Dokumen ini menjelaskan seluruh KPI dan metric yang digunakan dalam dashboard dan analisis proyek Olist E-Commerce, lengkap dengan formula perhitungannya.

---

## Sales Metrics

### Total Revenue
Formula:
```sql
SUM(price + freight_value)
FROM order_items JOIN orders ON order_items.order_id = orders.order_id
WHERE order_status = 'delivered'
```
Total nilai transaksi (harga barang + ongkos kirim) dari seluruh order yang berhasil terkirim.

### Total Orders
Formula:
```sql
COUNT(DISTINCT order_id)
FROM orders
WHERE order_status = 'delivered'
```
Jumlah order unik yang berhasil terkirim.

### Average Order Value (AOV)
Formula:
```sql
AVG(price + freight_value)
FROM order_items JOIN orders ON order_items.order_id = orders.order_id
WHERE order_status = 'delivered'
```
Rata-rata nilai per item transaksi pada order yang terkirim.

---

## Customer Metrics

### Total Customers
Formula:
```sql
COUNT(DISTINCT customer_unique_id)
FROM customers
```
Jumlah individu customer unik (bukan jumlah order/customer_id).

### Repeat Purchase Rate
Formula:
```sql
COUNT(customer_unique_id dengan jumlah order > 1) 
/ COUNT(DISTINCT customer_unique_id)
```
Persentase customer yang melakukan pembelian lebih dari satu kali. Berdasarkan hasil analisis: 5,7% (90.557 dari 96.037 customer hanya melakukan 1 kali order).

### Average Review Score
Formula:
```sql
AVG(review_score)
FROM order_reviews_clean
```
Rata-rata rating yang diberikan customer, skala 1–5.

---

## Logistics Metrics

### On-Time Delivery Rate
Formula:
```sql
COUNT(order_delivered_customer_date <= order_estimated_delivery_date)
/ COUNT(total order dengan status delivered dan tanggal delivery tidak NULL)
```
Persentase order yang tiba pada atau sebelum estimasi waktu pengiriman yang dijanjikan. Hasil analisis: 91,89%.

### Average Delivery Time
Formula:
```sql
AVG(DATE_DIFF('day', order_purchase_timestamp, order_delivered_customer_date))
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
```
Rata-rata jumlah hari dari order dibuat hingga diterima customer. Hasil analisis: 12,5 hari.

---

## Seller Metrics

### Revenue per Seller
Formula:
```sql
SUM(price)
FROM order_items JOIN sellers ON order_items.seller_id = sellers.seller_id
WHERE order_status = 'delivered'
GROUP BY seller_id
```
Total revenue yang dihasilkan oleh masing-masing seller.

### Average Seller Rating
Formula:
```sql
AVG(review_score)
FROM order_items JOIN order_reviews_clean ON order_items.order_id = order_reviews_clean.order_id
GROUP BY seller_id
```
Rata-rata rating review yang diterima oleh masing-masing seller. **Catatan penting:** metrik ini tidak stabil pada seller dengan volume order rendah (standard deviation menurun dari 1,38 pada seller ber-1 order menjadi 0,29 pada seller dengan 100+ order) — disarankan digunakan bersama dengan minimum threshold jumlah order atau Bayesian averaging.

---

## Dashboard KPI Summary

| KPI | Nilai (Hasil Analisis) | Halaman Dashboard |
|---|---|---|
| Total Orders | 96.470 | Executive Summary |
| Total Revenue | ~15 juta | Executive Summary |
| Average Delivery Days | 12,5 hari | Executive Summary, Delivery & Review Analysis |
| On-Time Delivery Rate | 91,89% | Executive Summary, Delivery & Review Analysis |
| Average Review Score | 4,16 | Executive Summary |
| Repeat Purchase Rate | ~5,7% | Customer & Seller Insights |
