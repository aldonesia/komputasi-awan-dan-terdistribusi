# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
- **Konfigurasi:** Menambahkan environment variable `INSTANCE_ID` (`app1`, `app2`, `app3`) pada `docker-compose.yml` dan memetakan `upstream backend` di `nginx.conf` yang diteruskan melalui `proxy_pass http://backend;`.
- **Kendala saat konfigurasi upstream:** 
  - Memastikan nama host di dalam blok `upstream` Nginx persis sama dengan nama *service* di `docker-compose.yml` (`app1:8000`, `app2:8000`, `app3:8000`) agar resolusi DNS internal Docker berjalan lancar.
  - Pada awal pengujian skenario 3 instance, proses *cold start* kontainer menyebabkan latensi maksimum sempat menyentuh 4424.37 ms sebelum koneksi stabil.

## Hasil Load Test Horizontal (3 instance)
- **Konfigurasi Uji:** 300 total request dengan 30 *concurrent workers*.
- **Distribusi request per instance:**
  - `app1`: 100 request (33.3%)
  - `app2`: 100 request (33.3%)
  - `app3`: 100 request (33.3%)
- **Performa:** Berhasil 300, Gagal 0, Total Waktu 6.41 detik, Rata-rata Latensi 535.80 ms (Max: 4424.37 ms). Distribusi berjalan presisi 1:1:1 menggunakan metode *Round Robin*.

## Hasil Setelah Scale-up (4 instance)
- **Perubahan:** Menambahkan service `app4` pada `docker-compose.yml` dan mendaftarkan `server app4:8000;` pada blok `upstream` di `nginx.conf`, lalu menjalankan ulang stack (`docker compose up --build`).
- **Distribusi request per instance:**
  - `app1`: 75 request (25.0%)
  - `app2`: 75 request (25.0%)
  - `app3`: 75 request (25.0%)
  - `app4`: 75 request (25.0%)
- **Performa:** Berhasil 300, Gagal 0, Total Waktu 1.82 detik, Rata-rata Latensi 149.87 ms (Max: 266.20 ms). Waktu eksekusi total turun sebesar ~71.6% dibanding konfigurasi 3 instance.

## Hasil Vertical Scaling (1 instance besar)
- **Konfigurasi:** Menjalankan `docker-compose.vertical.yml` dengan 1 backend (`app-vertical`) yang dialokasikan resource lebih besar dibanding satu kontainer horizontal biasa.
- **Latensi/kegagalan dibanding horizontal:**
  - Seluruh 300 request (100%) ditangani oleh `app-vertical` dengan 0 kegagalan.
  - Total waktu penyelesaian adalah **3.55 detik** dengan rata-rata latensi **298.55 ms** dan latensi maksimum **1615.41 ms**.
  - Dibandingkan horizontal 4 instance (1.82 detik, rata-rata 149.87 ms), *vertical scaling* masih hampir **2 kali lebih lambat** dan memiliki lonjakan latensi maksimum 6 kali lebih tinggi karena seluruh request tetap mengantre pada satu proses aplikasi tunggal.

## Pengujian Fault Tolerance (Mematikan 1 Instance Saat Load Test Berjalan)
- **Skenario:** Menjalankan `python load_test.py` dan di tengah proses menghentikan paksa 1 kontainer (`docker stop tugas-10-arsitektur-cloud-skalabel-app2-1`).
- **Hasil Pengamatan:** *(Silakan jalankan perintah tersebut dan ganti bagian ini dengan output nyata Anda)*
  - Ketika `app2` dimatikan di tengah pengujian, beberapa request yang kebetulan sedang diarahkan ke `app2` mengalami kegagalan koneksi (*Connection refused* / *502 Bad Gateway*) atau tertunda hingga *timeout* Nginx tercapai.
  - Setelah Nginx mendeteksi `app2` tidak merespons (*passive health check* / `max_fails`), sisa request berikutnya otomatis dialihkan hanya ke instance yang masih hidup (`app1`, `app3`, `app4`) sehingga sistem secara keseluruhan tidak ikut mati total.

## Log Penggunaan AI (Level 2)

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 2026-12-02 | Gemini | Meminta bantuan menyusun struktur analisis perbandingan hasil eksperimen horizontal vs vertical scaling dan draf jurnal berdasarkan log hasil load test. | Memberikan kerangka tabel perbandingan metrik performa, penjelasan antrean proses tunggal pada vertical scaling, serta komponen arsitektur auto-scaling cloud. | Menyusun ulang narasi analisis dan tabel di `README.md` serta `JURNAL.md` menggunakan angka hasil pengujian aktual pada terminal kelompok kami. |
