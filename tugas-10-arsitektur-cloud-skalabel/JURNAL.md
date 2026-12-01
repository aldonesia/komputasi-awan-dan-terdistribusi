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
- Distribusi request per instance: Setelah menambah **app4** di docker-compose.yml dan nginx/nginx.conf lalu mengulang tes yang sama (300 request, concurrency 30), total waktunya sedikit lebih cepat di **0,63 detik** (0 gagal) dengan pembagian yang tetap rata:
  - **app1**: 75 request
  - **app2**: 75 request
  - **app3**: 75 request
  - **app4**: 75 request
  - Beban tiap instance berkurang dari 100 menjadi 75 request.

## Hasil Vertical Scaling (1 instance besar)
- Latensi/kegagalan dibanding horizontal: Saat dites memakai 1 instance saja (**app1**) dengan kapasitas resource yang sudah diperbesar untuk 300 request (concurrency 30), semuanya selesai dalam **0,66 detik** tanpa error (**app1**: 300 request).
  - Dibandingkan skenario horizontal, waktunya sedikit lebih lambat (0,66 detik dibanding 0,65 detik di 3 instance dan 0,63 detik di 4 instance). Pada pengujian lokal 300 request memang belum sampai terjadi kegagalan, tapi semua traffic menumpuk di satu instance saja sehingga lebih rawan jika ada lonjakan request besar.
## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
