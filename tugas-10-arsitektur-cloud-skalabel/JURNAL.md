# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
- Kendala saat konfigurasi upstream: ...

## Hasil Load Test Horizontal (3 instance)
- Distribusi request per instance: 100

## Hasil Setelah Scale-up (4 instance)
- Distribusi request per instance: 75

## Hasil Vertical Scaling (1 instance besar)
- Latensi/kegagalan dibanding horizontal: Vertical selesai 0,07 detik lebih cepat daripada horizontal 3 instance, dan 0,02 detik lebih lambat daripada horizontal 4 instance.

## Hasil Load Test Saat Salah Satu Instance Dimatikan
![Bukti Load Test](bukti/ada_instance_mati.png)

Ketika app3 dimatikan, sistem masih dapat melayani sebagian besar request melalui instance lainnya (app1, app2, dan app4). Hal ini menunjukkan bahwa horizontal scaling memiliki keunggulan dalam hal toleransi terhadap kegagalan (fault tolerance), karena layanan tidak sepenuhnya bergantung pada satu instance. Namun, masih terdapat 38 request yang mengalami error, sehingga sistem belum sepenuhnya mampu menangani kegagalan instance tanpa gangguan.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
|30 Nov 2026|copilot|bagaimana cara melakukan vertical scalling|Vertical scaling dilakukan dengan meningkatkan sumber daya (CPU, RAM) dari satu instance yang sudah ada.|---|
| 30 Nov 2026 | Chatgpt | komponen yang dibutuhkan untuk auto-scaling | Metric Collector, Auto-Scaler, Load Balancer, Health Check, dan Instance Management | ... |
