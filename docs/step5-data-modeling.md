# Step 5 — Data Modeling

## Tujuan

Merancang struktur relasi antar tabel (data model) yang jelas dan efisien untuk mendukung proses query dan analisis. Tahap ini bertujuan mendefinisikan primary key, foreign key, serta hubungan antar entitas (fact dan dimension), sehingga proses JOIN antar tabel pada tahap Data Transformation dapat dilakukan secara akurat, konsisten, dan optimal dari sisi performa.

---

## Input

Tabel hasil Data Profiling dan Data Cleaning:

- orders
- customers
- order_items
- order_payments
- order_reviews_clean
- products_clean
- sellers
- category_translation
- geolocation

---

## Proses Analisis

### 1. Validasi Primary Key
- Memastikan setiap tabel memiliki identifier unik.
- Membandingkan total rows dengan jumlah nilai unik (unique count).

### 2. Identifikasi Fact dan Dimension Table
- Mengklasifikasikan tabel berdasarkan karakteristik data:
  - Fact Table → data transaksi
  - Dimension Table → data referensi/deskriptif

### 3. Pemetaan Foreign Key
- Mengidentifikasi hubungan antar tabel berdasarkan business key dan hasil referential integrity check pada tahap Data Profiling.

### 4. Analisis Struktur Relasi
- Mengidentifikasi hubungan:
  - One-to-One
  - One-to-Many
  - Many-to-One

### 5. Penyusunan ERD
- Membuat Entity Relationship Diagram (ERD).
- Mendokumentasikan seluruh primary key dan foreign key.
- Memvisualisasikan struktur relasi data menggunakan notasi Crow's Foot.

---

## Temuan

- Seluruh tabel utama memiliki primary key yang valid.
- Tidak ditemukan duplicate key pada tabel inti.
- Relasi antar tabel konsisten dan dapat digunakan untuk proses JOIN.
- orders berperan sebagai pusat transaksi utama.
- order_items menyimpan detail item pada setiap order.
- order_payments memiliki relasi one-to-many terhadap orders.
- order_reviews_clean memiliki relasi one-to-zero-or-one terhadap orders.
- products_clean memiliki relasi tambahan ke category_translation.
- geolocation berfungsi sebagai tabel referensi geografis dan tidak terhubung langsung ke orders.

---

## Data Model Summary

### Fact Tables

| Table | Granularity |
|---------|---------|
| orders | 1 row per order |
| order_items | 1 row per product within an order |
| order_payments | 1 row per payment transaction |

### Dimension Tables

| Table | Description |
|---------|---------|
| customers | Customer information |
| products_clean | Product information |
| sellers | Seller information |
| category_translation | Product category translation |

### Reference Tables

| Table | Description |
|---------|---------|
| order_reviews_clean | Customer review information |
| geolocation | Geographic reference data |

---

## Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    PRODUCTS_CLEAN ||--o{ ORDER_ITEMS : appears_in
    SELLERS ||--o{ ORDER_ITEMS : fulfills
    ORDERS ||--o{ ORDER_PAYMENTS : payment
    ORDERS ||--o| ORDER_REVIEWS_CLEAN : review
    CATEGORY_TRANSLATION ||--o{ PRODUCTS_CLEAN : category
```

---

## Output

- Diagram ERD dalam format Mermaid
- Dokumentasi relasi antar tabel
- Daftar Primary Key dan Foreign Key
- Data Model Summary
- Struktur relasi yang siap digunakan pada tahap Data Transformation

---

## Kesimpulan

Struktur data model berhasil dirancang dan divalidasi untuk mendukung kebutuhan analisis e-commerce. Seluruh primary key dan foreign key telah teridentifikasi dengan jelas sehingga proses JOIN antar tabel dapat dilakukan secara konsisten dan akurat. Model ini menjadi fondasi utama untuk tahap Data Transformation, yaitu pembuatan business metrics, calculated fields, serta analytical dataset yang akan digunakan dalam dashboard dan analisis bisnis.
