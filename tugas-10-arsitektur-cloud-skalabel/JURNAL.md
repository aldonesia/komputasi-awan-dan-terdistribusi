# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
- Kendala saat konfigurasi upstream: Tidak ada kendala atau error saat mengatur blok upstream dan proxy_pass di nginx/nginx.conf, semua container langsung berjalan normal. Saat menjalankan docker compose up --build -d hanya muncul warning ringan bahwa atribut version di docker-compose.yml sudah obsolete (tidak mengganggu jalannya aplikasi), serta sempat menunggu sekitar 59 detik di awal untuk proses pull image nginx:alpine.

## Hasil Load Test Horizontal (3 instance)
- Distribusi request per instance: Dari uji coba 300 request dengan concurrency 30, semuanya selesai dalam **0,65 detik** tanpa ada yang gagal. Beban terbagi rata ke ketiga instance:
  - **app1**: 100 request
  - **app2**: 100 request
  - **app3**: 100 request
  - Hasil ini menunjukkan load balancer Nginx sudah membagi beban secara merata (round-robin).

## Hasil Setelah Scale-up (4 instance)


## Hasil Vertical Scaling (1 instance besar)

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
