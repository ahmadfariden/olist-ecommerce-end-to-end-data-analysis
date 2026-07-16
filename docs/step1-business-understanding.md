# Step 1 — Business Understanding

## Tujuan
Memahami tujuan bisnis, mengidentifikasi stakeholder terkait, serta menerjemahkan permasalahan bisnis menjadi pertanyaan-pertanyaan analitis yang dapat dijawab dengan data. Tahap ini bertujuan memastikan seluruh proses analisis yang dilakukan pada tahap-tahap berikutnya benar-benar terarah pada kebutuhan bisnis yang nyata — bukan sekadar eksplorasi data tanpa tujuan — sekaligus menetapkan kriteria keberhasilan (success criteria) dan asumsi/risiko yang perlu diperhatikan sejak awal.

## Input
Belum ada input data — tahap ini murni berbasis pemahaman konteks bisnis dan deskripsi dataset dari sumbernya (Kaggle: Brazilian E-Commerce Public Dataset by Olist).

## Proses Analisis
- Menetapkan business objectives (5 tujuan utama)
- Mengidentifikasi stakeholder dan expected outcome masing-masing
- Menerjemahkan masalah bisnis menjadi pertanyaan analitis dan pendekatan data
- Menetapkan success criteria untuk mengukur keberhasilan project
- Mendokumentasikan asumsi (assumptions) dan risiko (risks) yang berpotensi mempengaruhi analisis
- Memetakan sumber data ke fungsi/divisi bisnis terkait
- Menetapkan scope analisis dan KPI utama

## Temuan
- Dataset mencakup 9 tabel yang merepresentasikan 7 dari 17 divisi bisnis yang dipetakan (Sales, Customer/CRM, Produk, Supplier/Partner, Keuangan, Customer Service, GPS/Logistik) — lebih luas dibanding project pertama (5 divisi)
- Terdapat 6 kelompok stakeholder dengan kepentingan berbeda (Management, Operations, Product, Seller Relations, Customer Service, Finance)
- Diidentifikasi 3 asumsi kunci (review score merepresentasikan kepuasan, delivery timestamp akurat, revenue = item price + freight) dan 3 risiko (bias akibat missing review, ketidakstabilan rating seller volume rendah, estimasi jarak berbasis zip code centroid)
- Karena data bersifat real (bukan sintetis), diperkirakan kualitas data akan lebih kompleks dibanding project pertama

## Output
- Dokumen Business Understanding (business objectives, stakeholders, translasi masalah ke pertanyaan analitis, success criteria, assumptions & risks, KPI utama, scope analisis)

## Kesimpulan
Tujuan bisnis, stakeholder, dan kriteria keberhasilan telah didefinisikan dengan jelas. Scope analisis ditetapkan mencakup seluruh 9 tabel (full scope) untuk menjawab pertanyaan terkait sales, delivery, kepuasan customer, performa produk dan seller, perilaku pembayaran, dan faktor geografis. Tahap selanjutnya adalah Data Collection — mengumpulkan dan memuat seluruh sumber data ke dalam sistem database untuk mulai divalidasi.
