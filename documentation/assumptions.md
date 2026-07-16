# Business Assumptions

## Overview
Dokumen ini merangkum seluruh asumsi, risiko, dan keterbatasan yang digunakan atau ditemukan selama proses analisis proyek Olist E-Commerce, agar interpretasi hasil analisis dilakukan dengan konteks yang tepat.

---

## Data Assumptions

### Assumption 1
Timestamp yang tercatat pada tabel `orders` (purchase, approved, delivered, estimated) dianggap akurat dan mencerminkan waktu kejadian yang sebenarnya, tanpa keterlambatan pencatatan sistem yang signifikan.

### Assumption 2
`customer_unique_id` secara konsisten merepresentasikan 1 individu customer yang sama di seluruh transaksi, tanpa duplikasi identitas akibat kesalahan sistem.

### Assumption 3
Dataset yang tersedia bersifat representatif terhadap keseluruhan populasi transaksi Olist pada periode yang dicakup, meskipun terdapat bulan-bulan dengan volume data sangat kecil di awal dan akhir periode.

---

## Business Assumptions

### Customer Satisfaction
`review_score` (rating 1–5) dianggap sebagai representasi utama kepuasan customer terhadap keseluruhan pengalaman transaksi, mencakup kualitas produk, kecepatan pengiriman, dan layanan seller secara gabungan — bukan indikator yang terisolasi hanya untuk satu aspek.

### Revenue Calculation
Revenue dihitung sebagai `price + freight_value` (harga barang ditambah ongkos kirim), merepresentasikan total nilai transaksi dari sisi customer, bukan margin keuntungan bersih platform atau seller.

### Delivery Performance
Waktu pengiriman dihitung dari `order_purchase_timestamp` hingga `order_delivered_customer_date`, mencakup seluruh tahapan (persetujuan pembayaran, proses seller, pengiriman kurir) sebagai satu kesatuan pengalaman customer, bukan dipecah per tahapan individual.

---

## Analytical Assumptions

### Time Period
Analisis tren bulanan mengasumsikan bahwa bulan-bulan dengan volume order sangat rendah (2016-09 dan 2016-12, masing-masing hanya 1 order) merupakan periode awal operasional platform yang belum representatif, dan sebaiknya tidak dijadikan dasar kesimpulan tren utama.

### Data Completeness
Order dengan status selain "delivered" (2,98% dari total) diasumsikan berada dalam berbagai tahap proses yang belum selesai, dan sengaja dikecualikan dari sebagian besar analisis performa untuk menjaga konsistensi metrik.

### Customer Behavior
Customer yang hanya melakukan 1 kali order diasumsikan sebagai "one-time buyer" yang valid (bukan akun tidak aktif atau kesalahan data), mengingat karakteristik platform marketplace yang umum memiliki proporsi pembelian sekali pakai yang tinggi.

---

## Risks

### Risk 1
**Bias akibat missing review komentar teks** — karena 58,7% review tidak memiliki `review_comment_message`, analisis berbasis teks (sentiment analysis) hanya mewakili subset customer yang lebih vokal, berpotensi bias terhadap pengalaman yang sangat positif atau sangat negatif.

### Risk 2
**Ketidakstabilan rating pada seller bervolume order rendah** — 532 seller hanya memiliki 1 order, sehingga rating rata-rata mereka sangat rentan terhadap pengalaman tunggal customer dan tidak representatif secara statistik.

### Risk 3
**Estimasi jarak berbasis zip code centroid** — tabel `geolocation` menggunakan titik pusat (centroid) zip code, bukan alamat presisi, sehingga analisis yang melibatkan jarak geografis (jika dilakukan) bersifat aproksimasi, bukan pengukuran presisi tinggi.

---

## Limitations

- Dataset tidak menyertakan informasi biaya operasional atau margin keuntungan, sehingga analisis revenue tidak dapat diperluas menjadi analisis profitabilitas
- Analisis geografis dibatasi pada level negara bagian (state), tidak sampai ke level kota atau koordinat presisi
- Data mencakup periode historis tertentu (2016–2018) dan tidak mencerminkan kondisi bisnis Olist saat ini
- 8 order dengan status "delivered" namun tanpa tanggal delivery tidak dapat diinvestigasi lebih lanjut penyebabnya karena keterbatasan informasi pada dataset

## Notes

Seluruh asumsi dan risiko ini disusun sejak tahap Business Understanding (Step 1) sebagai antisipasi, dan sebagian besar telah divalidasi kebenarannya melalui proses Data Profiling dan Data Transformation pada tahap-tahap selanjutnya.
