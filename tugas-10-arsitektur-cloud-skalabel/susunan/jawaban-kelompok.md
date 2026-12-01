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