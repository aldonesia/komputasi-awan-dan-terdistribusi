# Jurnal Proses - Tugas 10

## Setup Nginx & multi-instance

- Kendala saat konfigurasi upstream: Kesalahan penggunaan tanda komentar pada konfigurasi Nginx menyebabkan Nginx tidak
  berjalan.
- Terdapat kendala konfigurasi batas CPU dan RAM pada Docker Compose.
- Terdapat orphan containers ketika jumlah instance dikurangi.

## Hasil Load Test Horizontal (3 instance)

- Distribusi request per instance: app1, app2, dan app3 masing-masing menangani 100 request.
- Seluruh 300 request berhasil diproses tanpa kegagalan.
- Rata-rata latensi 64,34 ms dengan throughput 429,12 request/detik.
- Durasi pengujian selama 0,70 detik.

**Bukti Docker Compose:**

![Docker Compose 3 Instance](./bukti/3.Instance_docker.png)

**Bukti Load Test:**

![Load Test 3 Instance](./bukti/3.Instance_load_test.png)

## Hasil Setelah Scale-up (4 instance)

- Distribusi request per instance: app1, app2, app3, dan app4 masing-masing menangani 75 request.
- Seluruh 300 request berhasil diproses tanpa kegagalan.
- Rata-rata latensi 58,64 ms dengan throughput 460,67 request/detik.
- Durasi pengujian selama 0,65 detik.

**Bukti Konfigurasi:**

![Setup 4 Instance](./bukti/4.Instance_setup.png)

**Bukti Docker Compose:**

![Docker Compose 4 Instance](./bukti/4.Instance_docker.png)

**Bukti Load Test:**

![Load Test 4 Instance](./bukti/4.Instance_load_test.png)

## Hasil Vertical Scaling (1 instance besar)

- Latensi/kegagalan dibanding horizontal: Pengujian menggunakan satu instance dengan alokasi 2 CPU dan 1 GB RAM.
- Seluruh 300 request berhasil diproses tanpa kegagalan.
- Rata-rata latensi 471,55 ms dengan throughput 24,74 request/detik.
- Durasi pengujian selama 12,13 detik.
- Vertical Scaling menghasilkan latensi lebih tinggi dan throughput lebih rendah dibandingkan Horizontal Scaling.

**Bukti Konfigurasi:**

![Setup Vertical Scaling](./bukti/1.Instance_setup.png)

**Bukti Docker Compose:**

![Docker Compose Vertical Scaling](./bukti/1.Instance_docker.png)

**Bukti Load Test:**

![Load Test Vertical Scaling](./bukti/1.Instance_load_test.png)

## Log Penggunaan AI (Level 2)

| Tanggal          | Tool AI | Prompt yang diberikan                                                           | Ringkasan saran/ide AI                                                                 | Bagaimana diolah jadi tulisan/kode sendiri                                                                                    |
|------------------|---------|---------------------------------------------------------------------------------|----------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| 30 November 2026 | ChatGPT | Apa perbedaan algoritma Round Robin dan Least Connections dalam Load Balancing? | Eksplorasi perbedaan mekanisme distribusi request pada kedua algoritma Load Balancing. | Menghubungkan konsep Round Robin dengan hasil distribusi request pada pengujian tiga dan empat instance.                      |
| 30 November 2026 | ChatGPT | Apa hubungan antara fenomena thundering herd dan mekanisme Waiting Room?        | Eksplorasi konsep antrean pengguna dalam mengendalikan lonjakan trafik.                | Menghubungkan konsep Waiting Room dengan studi kasus TicketGo dan opini mengenai sistem pemesanan tiket seperti aplikasi KAI. |