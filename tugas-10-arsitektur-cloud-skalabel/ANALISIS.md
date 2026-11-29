# Tugas 10 (Pekan 10) - Arsitektur Cloud yang Skalabel

**Mata Kuliah:** Komputasi Awan dan Terdistribusi

**Kelompok:** Kelompok Belum Ditentukan / Baru

| Nama                           | NIM          | Kontribusi                                                                                                                                            |
|--------------------------------|--------------|-------------------------------------------------------------------------------------------------------------------------------------------------------|
| Rovino Ramadhani               | 103072400031 | Implementasi kode program, konfigurasi Docker Compose dan Nginx, load testing, troubleshooting, dokumentasi bukti pengujian, dan analisis 4 instance. |
| Erastus Liubeta Septian        | 103072400020 |                                                                                                                                                       |
| Assyifa Dwi Safitri            | 103072400064 |                                                                                                                                                       |
| Amirah Essary Yunsarah Sujuthi | 103072400077 |                                                                                                                                                       |

## Pembagian Tanggung Jawab

### Rovino Ramadhani

1. Melengkapi skeleton code dan seluruh bagian TODO pada `app/app.py`, `nginx/nginx.conf`, `docker-compose.yml`, dan
   `load_test.py`.
3. Mengimplementasikan Horizontal Scaling dengan tiga dan empat instance serta Vertical Scaling dengan satu instance.
4. Mengatur alokasi CPU dan RAM pada setiap skenario pengujian.
5. Mengembangkan load test dengan pengukuran distribusi request, latensi, throughput, dan success rate.
6. Melakukan pengujian terhadap ketiga skenario scaling.
7. Melakukan troubleshooting terhadap permasalahan konfigurasi Nginx, Docker Compose, dan orphan containers.
8. Mengumpulkan screenshot konfigurasi, status container, dan hasil load test sebagai bukti pengujian.
9. Menyusun analisis empat instance, termasuk penerapan pada TicketGo, keterbatasan manual scaling, serta efisiensi
   resource dan biaya pada lingkungan production.




## Jawaban Kelompok

### 1. Bukti Distribusi Beban dari Load Test Horizontal

Pengujian dilakukan dengan mengirimkan 300 request menggunakan concurrency 30 thread melalui Nginx sebagai Load
Balancer, dengan dua konfigurasi Horizontal Scaling.

| Instance      | 3 Instance | 4 Instance |
|---------------|-----------:|-----------:|
| app1          |        100 |         75 |
| app2          |        100 |         75 |
| app3          |        100 |         75 |
| app4          |          - |         75 |
| Total request |        300 |        300 |
| Request gagal |          0 |          0 |
| Success rate  |       100% |       100% |

Hasil pengujian membuktikan bahwa Nginx berhasil menerapkan Workload Distribution menggunakan algoritma Round Robin.
Pada konfigurasi tiga instance, masing-masing menangani 33,33% dari total request, sedangkan pada konfigurasi empat
instance masing-masing menangani 25%.

Seluruh instance berhasil menerima dan memproses request secara merata tanpa terjadi kegagalan selama pengujian.

### 2. Perbandingan Horizontal Scaling dan Vertical Scaling

Perbandingan dilakukan menggunakan parameter load test yang sama dengan konfigurasi resource dan jumlah instance yang
berbeda.

| Parameter         | Horizontal 3 | Horizontal 4 |  Vertical 1 |
|-------------------|-------------:|-------------:|------------:|
| CPU per instance  |          0,5 |          0,5 |           2 |
| RAM per instance  |       256 MB |       256 MB |        1 GB |
| Total CPU         |          1,5 |            2 |           2 |
| Total RAM         |       768 MB |      1024 MB |     1024 MB |
| Total request     |          300 |          300 |         300 |
| Concurrency       |           30 |           30 |          30 |
| Request berhasil  |          300 |          300 |         300 |
| Request gagal     |            0 |            0 |           0 |
| Success rate      |         100% |         100% |        100% |
| Durasi            |   0,70 detik |   0,65 detik | 12,13 detik |
| Rata-rata latensi |     64,34 ms |     58,64 ms |   471,55 ms |
| Throughput        | 429,12 req/s | 460,67 req/s | 24,74 req/s |

Berdasarkan hasil eksperimen kelompok, terdapat beberapa temuan:

- Penambahan instance dari tiga menjadi empat meningkatkan throughput sekitar 7,35%.
- Horizontal Scaling empat instance menghasilkan latensi sekitar 87,56% lebih rendah dibandingkan Vertical Scaling.
- Dengan total alokasi CPU dan RAM yang sama, Horizontal Scaling empat instance menghasilkan throughput sekitar 18,62
  kali lebih tinggi dibandingkan Vertical Scaling.

Berdasarkan hasil tersebut, kelompok kami menilai Horizontal Scaling lebih cocok untuk menghadapi fenomena *thundering
herd* pada TicketGo karena beban dapat ditangani oleh beberapa instance secara bersamaan.

Horizontal Scaling juga berpotensi menjaga ketersediaan aplikasi apabila salah satu instance mengalami gangguan.
Sebaliknya, Vertical Scaling masih bergantung pada satu instance aplikasi.

Namun, ketahanan terhadap kegagalan instance belum diuji secara langsung. Pengujian ini juga belum membuktikan kemampuan
sistem dalam menangani satu juta pengguna dalam satu menit karena aplikasi dan jumlah request yang digunakan masih
terbatas.

### 3. Keterbatasan Simulasi Dibandingkan Auto-Scaling Cloud

Simulasi menggunakan Docker Compose belum menerapkan Dynamic Scalability karena penambahan dan pengurangan instance
masih dilakukan secara manual melalui konfigurasi `docker-compose.yml` dan `nginx.conf`.

Berbeda dengan AWS Auto Scaling Group, kapasitas instance dapat disesuaikan secara otomatis berdasarkan metrik
penggunaan resource dan kondisi trafik.

Untuk mengubah proses manual tersebut menjadi otomatis, diperlukan beberapa komponen:

1. **Metric Collector** - Mengumpulkan metrik penggunaan CPU, RAM, jumlah request, dan latensi aplikasi menggunakan
   Prometheus atau AWS CloudWatch.
2. **Auto-Scaler** - Menentukan kapan instance perlu ditambah atau dikurangi berdasarkan metrik yang dikumpulkan.
3. **Instance Provisioning** - Menjalankan atau menghentikan instance berdasarkan keputusan Auto-Scaler.
4. **Health Check** - Memastikan instance dalam kondisi normal dan siap menerima request.
5. **Dynamic Load Balancer** - Memperbarui daftar instance tujuan secara otomatis tanpa perubahan konfigurasi manual.
6. **Scaling Policy** - Menentukan batas minimum dan maksimum instance serta kondisi penambahan atau pengurangan
   instance.

Berikut gambaran alur apabila simulasi dikembangkan menjadi sistem auto-scaling:

```mermaid
flowchart TD
    A[User Traffic] --> B[Load Balancer]
    B --> C[Application Instances]
    C --> D[Metric Collector]
    B --> D
    D --> E[Auto-Scaler]
    E --> F{Evaluasi Metrik}
    F -->|Beban Tinggi| G[Tambah Instance]
    F -->|Beban Normal| H[Pertahankan Instance]
    F -->|Beban Rendah| I[Kurangi Instance]
    G --> J[Health Check]
    J -->|Instance Siap| K[Update Load Balancer]
    I --> L[Keluarkan Instance dari Load Balancer]
    L --> M[Hentikan Instance]
    K --> B
    M --> B
    H --> D
```

Auto-scaling juga membutuhkan waktu untuk menjalankan instance baru hingga siap menerima trafik. Oleh karena itu,
TicketGo dapat menggunakan Scheduled Scaling untuk meningkatkan kapasitas sebelum penjualan tiket dibuka, kemudian
menyesuaikan kapasitas secara otomatis berdasarkan trafik yang masuk.
## Analisis 3 Instance - Ditulis oleh Assyifa Dwi Safitri

## Analisis 4 Instance - Ditulis Oleh Rovino Ramadhani

Dengan menggunakan 4 instance, beban trafik yang sebelumnya ditangani oleh tiga instance dapat dibagi menjadi lebih
ringan. Ibarat terdapat 20 request yang masuk, dengan 4 instance masing-masing dapat menangani 5 request. Hasil
load test juga menunjukkan bahwa setiap instance mendapatkan jumlah request yang sama. Hal ini menjadi bukti bahwa Load
Balancer penting agar beban tidak menumpuk pada salah satu instance.

Namun, hasil tersebut belum tentu bisa dikatakan bagus karena pengujian dilakukan secara local menggunakan MacBook M3
Pro dengan RAM 36 GB. Spesifikasi tersebut belum tentu sebanding dengan server production yang kapasitas CPU dan RAM-nya
disesuaikan dengan kebutuhan aplikasi.

Load Balancer pada simulasi ini sudah bekerja sesuai kebutuhan, tetapi pada production tentu berbeda, apalagi jika
menggunakan banyak server yang berada di negara berbeda. Simulasi ini lebih menggambarkan bagaimana trafik dibagi
antar-container, mirip dengan konsep distribusi trafik antar-replika pada Kubernetes.

Terdapat beberapa hal yang perlu diperhatikan apabila konsep ini diterapkan pada TicketGo:

1. Sinkronisasi data

   Penambahan instance dapat membantu menangani trafik, tetapi perlu memperhatikan sinkronisasi data. Jangan sampai
   trafik berhasil ditangani dengan baik, tetapi terjadi masalah pada ketersediaan tiket karena data yang tidak sinkron
   antar-instance.

2. Manual Scaling

   Penambahan instance masih dilakukan secara manual melalui VS Code atau menggunakan `nano` apabila dilakukan langsung
   pada Linux Server. Cara ini kurang efektif karena trafik dapat meningkat secara tiba-tiba tanpa diprediksi oleh
   developer maupun DevOps. Di sinilah Kubernetes dengan fitur auto-scaling dapat digunakan untuk menyesuaikan jumlah
   replika berdasarkan kebutuhan.

3. Waiting Room

   Penambahan instance saja belum cukup untuk menangani kasus TicketGo. Akan lebih baik jika menggunakan Waiting Room
   seperti yang disediakan Cloudflare untuk membatasi jumlah pengguna yang masuk secara bersamaan.

   Konsepnya juga bisa dikombinasikan dengan sistem seperti aplikasi KAI, yaitu pengguna diberikan waktu tertentu untuk
   menyelesaikan pembayaran setelah melakukan pemesanan tiket.

Dari sisi penggunaan resource, ketika trafik sedang sepi, bisa saja dua instance sudah cukup untuk menangani seluruh
trafik, sedangkan dua instance lainnya menganggur. Sebaliknya, ketika trafik naik secara tiba-tiba, belum tentu 4
instance cukup untuk menangani seluruh request.

Instance yang dibuat tetapi tidak digunakan secara optimal juga dapat menjadi masalah dari sisi biaya. Apalagi jika
menggunakan layanan seperti AWS dengan sistem pay-as-you-go, perusahaan tetap berpotensi mengeluarkan biaya untuk
instance yang menganggur. Tanpa auto-scaling, perusahaan bisa mengalami pemborosan biaya server hanya untuk menangani
penjualan tiket dalam satu waktu tertentu.
## Analisis 1 Instance - Ditulis Oleh Amirah Essary Yunsarah Sujuthi

## Analisis Horizontal & Vertical Scaling - Ditulis Oleh Erastus Liubeta Septian
## Kesimpulan Kelompok

Berdasarkan hasil pengujian, penggunaan Nginx sebagai Load Balancer berhasil mendistribusikan trafik secara merata tanpa
kegagalan request. Horizontal Scaling menghasilkan latensi yang lebih rendah dan throughput yang lebih tinggi
dibandingkan Vertical Scaling pada simulasi ini.

Namun, penambahan instance secara manual masih memiliki keterbatasan dalam menghadapi perubahan trafik yang tidak dapat
diprediksi. Oleh karena itu, penerapan auto-scaling diperlukan agar kapasitas sistem dapat menyesuaikan kebutuhan trafik
secara otomatis, sekaligus menjaga ketersediaan layanan dan efisiensi penggunaan resource pada lingkungan production.
