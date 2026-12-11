# Jurnal Proses — Tugas 10

## Setup Nginx & multi-instance
- Kendala saat konfigurasi upstream:
Selama proses implementasi dan pengujian simulasi load balancing, terdapat beberapa kendala teknis serta temuan penting yang berhasil diidentifikasi dan diselesaikan. Pada tahap awal, perintah docker compose up --build sempat gagal dijalankan karena daemon Docker Desktop/Docker Engine belum aktif yang kemudian teratasi setelah layanan Docker dijalankan terlebih dahulu. Selain itu, Pada tahap scale-up manual menjadi empat instance, ditemukan bahwa penambahan layanan app4 pada docker-compose.yml harus disertai dengan pembaruan daftar server app4:8000 pada blok upstream di nginx/nginx.conf dan restart atau reload kontainer agar konfigurasi baru terbaca dan trafik dapat terdistribusi. Terakhir, diamati juga bahwa keluaran fungsi print() pada aplikasi Python di dalam kontainer mengalami buffering sehingga log permintaan baru tampil mengalir di terminal secara bersamaan ketika trafik mulai meningkat.

## Hasil Load Test Horizontal (3 instance)
- Distribusi request per instance:
Pada pengujian load test horizontal menggunakan tiga instance aktif (app1, app2, dan app3) dengan beban 300 request dan tingkat concurrency 30, seluruh permintaan berhasil diselesaikan dalam durasi total 4,04 detik tanpa adanya kegagalan. Hasil distribusi menunjukkan pembagian beban yang sangat presisi, yaitu masing-masing instance menangani tepat 100 request atau sekitar 33,3% dari total trafik. Temuan ini membuktikan bahwa mekanisme algoritma round-robin bawaan Nginx berfungsi secara optimal dalam membagi beban kerja secara merata dan paralel ke seluruh node backend yang tersedia.

## Hasil Setelah Scale-up (4 instance)
- Distribusi request per instance: 
Setelah dilakukan scale-up horizontal menjadi empat instance (app1, app2, app3, dan app4) dengan skenario beban yang sama 300 request dan concurrency 30, durasi eksekusi total meningkat signifikan menjadi 2,83 detik tanpa satu pun kegagalan. Distribusi trafik kembali terbagi secara presisi, di mana masing-masing instance menangani tepat 75 request sehingga porsi beban per node turun dari sekitar 33,3% menjadi 25%. Peningkatan kapasitas paralel melalui penambahan satu kontainer backend ini terbukti menurunkan beban kerja tiap instance sekaligus memangkas waktu penyelesaian keseluruhan dari 4,04 detik menjadi 2,83 detik.

## Uji Mematikan 1 Instance Saat Load Test Berjalan
- Pada pengujian failover dengan skenario pengiriman 2.000 request pada tingkat concurrency 30, satu kontainer backend (app2) dihentikan secara manual di tengah proses menggunakan perintah docker compose stop app2. Seluruh pengujian selesai dalam waktu total 7,13 detik tanpa menghasilkan satu pun kegagalan di sisi klien. Rincian distribusi mencatat app2 hanya menangani 376 request sebelum kontainernya berhenti beroperasi sedangkan sisa trafik dialihkan secara otomatis dan merata ke tiga instance yang masih aktif (app1: 541, app3: 542, dan app4: 541 request). Hasil ini membuktikan bahwa Nginx mampu mendeteksi kegagalan node backend dan melakukan mekanisme passive health check serta pengalihan rute failover secara mulus tanpa memutus layanan bagi pengguna.

## Hasil Vertical Scaling (1 instance besar)
- Latensi/kegagalan dibanding horizontal:
Pada pengujian vertical scaling menggunakan satu kontainer berkapasitas sumber daya lebih besar untuk menangani 300 request pada tingkat concurrency 30, seluruh permintaan memang berhasil diproses tanpa error, tetapi membutuhkan durasi total hingga 30,37 detik. Hasil ini menunjukkan bahwa meskipun spesifikasi CPU dan RAM pada satu node telah ditingkatkan, waktu penyelesaian justru jauh lebih lambat sekitar 7,5 kali lebih lambat dibandingkan konfigurasi 3 instance dan 10,7 kali lebih lambat dibandingkan 4 instance karena seluruh trafik konkuren menumpuk pada satu proses dan antrean server yang sama tanpa pemrosesan paralel lintas node. Selain keterbatasan throughput tersebut, arsitektur vertical scaling tunggal ini juga memiliki kelemahan ketersediaan tinggi karena menciptakan single point of failure, di mana keseluruhan layanan akan lumpuh total apabila satu instance tersebut mengalami gangguan atau berhenti beroperasi.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
