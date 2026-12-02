# Jurnal Proses — Tugas 9

## 1. Diskusi deployment model
### Rekomendasi: Hybrid Cloud
Dapat menggabungkan Private Cloud untuk menyimpan dan memproses basis data inti kependudukan serta biometrik, dengan Public Cloud (lapisan edge/komputasi elastis) untuk menangani lonjakan trafik API/gateway dari ribuan instansi. Alasan berdasarkan lima karakteristik esensial cloud NIST SP 800-145 terhadap keseimbangan kerahasiaan dan skalabilitas:

1. On-Demand Self-Service: Kapasitas server dapat ditambah secara otomatis tanpa proses manual yang lama, namun tetap dibatasi kebijakan keamanan negara pada sisi private.

2. Broad Network Access: Ribuan instansi (Dukcapil daerah, kepolisian, perbankan untuk KYC) dapat mengakses layanan melalui API/jaringan standar secara aman (TLS, mTLS, VPN/private link) dari berbagai lokasi dan perangkat.

3. Resource Pooling: Sumber daya komputasi dan penyimpanan dikumpulkan (multi-tenant pada lapisan layanan public/gateway, atau dedicated/isolated pada private/core) sehingga pemanfaatan server lebih efisien daripada menyiapkan server statis berlebih untuk setiap instansi secara terpisah.

4. Rapid Elasticity: Sangat krusial saat lonjakan akses musiman (pemilu, pendaftaran sekolah, verifikasi massal). Segmen public dapat melakukan scale-out cepat untuk menyerap lonjakan request dan scale-in saat trafik normal, sementara request sensitif ke data inti diatur melalui rate limiting, caching tervalidasi, dan message queue agar database inti tidak tumbang.

5. Measured Service: Setiap pemanggilan API, volume data, dan penggunaan sumber daya oleh instansi (misalnya bank atau lembaga verifikasi) dapat diukur, diaudit, dan dicatat secara transparan untuk akuntabilitas, kuota akses, serta kepatuhan regulasi perlindungan data pribadi.

## 2. Diskusi service model per komponen
- Service Model: IaaS (di atas Private Cloud).

  Komponen Sistem: Database Inti (NIK, Alamat, Biometrik) & Layanan Kriptografi/Kunci.
    
  Alasan Pemilihan: Memberikan kontrol penuh atas OS, jaringan, enkripsi at-rest/in-transit, manajemen kunci, isolasi fisik/logis, dan audit kepatuhan UU PDP tanpa bergantung pada abstraksi pihak ketiga.

- Service Model: PaaS (atau Container/Managed Runtime).

  Komponen Sistem: API Gateway, Identity/KYC Broker, & Worker Pemrosesan Antrean.

  Alasan Pemilihan:Mempercepat pengembangan, deployment, dan auto-scaling layanan aplikasi/API saat lonjakan trafik tanpa harus mengelola patching OS server secara manual.

- Service Model: SaaS (dengan filter/anonymization data).

  Komponen Sistem: Modul Pendukung Non-Inti (mis. Monitoring/Log Analytics, Ticketing / Helpdesk Operasional).

  Alasan Pemilihan: Mengurangi beban operasional tim TI pemerintah untuk fitur pendukung standar, selama data pribadi warga tidak dikirim mentah ke layanan pihak ketiga tanpa izin/anonimisasi sesuai regulasi.

## 3. Risiko spesifik dan mitigasinya
- 



## 4. Perbandingan singkat dengan satu alternatif yang ditolak
- 



## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 02 Desember 2026 | Gemini AI | mengapa hybrid lebih cocok untuk sistem ini daripada yang lain | Hybrid Cloud memungkinkan negara mengunci data inti di tempat yang paling terkendali (Private) sekaligus menyerap lonjakan trafik secara elastis di lapisan terluar (Public)—sesuatu yang tidak bisa dicapai seimbang oleh model tunggal lainnya. | Dapat menggabungkan Private Cloud untuk menyimpan dan memproses basis data inti kependudukan serta biometrik, dengan Public Cloud (lapisan edge/komputasi elastis) untuk menangani lonjakan trafik API/gateway dari ribuan instansi. |
