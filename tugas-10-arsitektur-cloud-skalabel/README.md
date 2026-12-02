# Tugas 10 (Pekan 10) — Arsitektur Cloud yang Skalabel

**Materi terkait:** Workload Distribution, Resource Pooling, Dynamic/Horizontal/Vertical Scalability, Load Balancing.

## Studi Kasus

Situs web tiket konser "TicketGo" **mogok total** karena tidak mampu menangani lonjakan **1 juta pengguna dalam 1 menit** saat penjualan tiket dibuka (fenomena *thundering herd*). Server tunggal mereka kehabisan koneksi dan CPU 100% dalam hitungan detik.

## Tugas Kelompok

Simulasikan (di laptop, memakai Docker Compose) sebuah arsitektur dengan **Load Balancer** di depan **beberapa instance aplikasi identik**, lalu buktikan dengan load test sederhana bahwa distribusi beban benar-benar terjadi.

### Yang Sudah Disediakan

- `app/app.py` — skeleton server HTTP super sederhana yang mengembalikan ID instance-nya sendiri (supaya kalian bisa melihat request mana ditangani instance mana).
- `nginx/nginx.conf` — skeleton konfigurasi Nginx sebagai Load Balancer, dengan 3 backend (`app1`, `app2`, `app3`).
- `docker-compose.yml` — skeleton yang menjalankan 3 instance `app` + 1 `nginx` sebagai LB.
- `load_test.py` — skeleton script pengirim request konkuren untuk menguji distribusi beban.

### Langkah Kerja

1. Lengkapi `# TODO` di `app/app.py` (kembalikan `INSTANCE_ID` dari environment variable di response).
2. Lengkapi `# TODO` di `nginx/nginx.conf` (buat `upstream` block berisi 3 backend, gunakan di `proxy_pass`).
3. Jalankan:
   ```bash
   docker compose up --build
   ```
4. Lengkapi `load_test.py` untuk mengirim **N request konkuren** (mis. 300 request, 30 thread) ke `http://localhost:8080/`, lalu hitung berapa kali masing-masing instance (`app1`/`app2`/`app3`) menangani request — buktikan beban **terdistribusi**, bukan selalu ke satu instance saja.
5. **Simulasikan scale-up manual**: tambah 1 instance lagi (`app4`) di `docker-compose.yml` + `nginx.conf`, restart, ulangi load test, bandingkan distribusi beban.
6. **Simulasikan Vertical Scaling** untuk perbandingan: jalankan **1 instance saja** tapi beri batas resource lebih besar (`docker run --cpus=2 --memory=1g ...` atau field `deploy.resources` di compose), lakukan load test yang sama, catat latensi/kegagalan dibanding skenario horizontal 3 instance.

## Analisis yang Wajib Ditulis di `README.md`

1. Bukti distribusi beban (angka request per instance) dari load test horizontal.
2. Perbandingan hasil **Horizontal Scaling (3-4 instance kecil)** vs **Vertical Scaling (1 instance besar)** — mana yang lebih tangguh untuk skenario *thundering herd* seperti TicketGo, dan kenapa.
3. Jelaskan **keterbatasan simulasi ini** dibanding *auto-scaling* cloud sungguhan (mis. AWS Auto Scaling Group): di sini kalian menambah instance **manual**, sedangkan cloud asli menambah/mengurangi instance **otomatis berdasarkan metrik** (CPU, jumlah request) tanpa campur tangan manusia. Jelaskan komponen apa yang dibutuhkan agar proses manual kalian bisa jadi otomatis (mis. metric collector + auto-scaler + health check).

## Analisis Eksperimen

### 1. Bukti Distribusi Beban (Load Test Horizontal)
Pengujian dilakukan menggunakan `load_test.py` dengan mengirim **300 request konkuren** (30 *worker threads*) ke Load Balancer Nginx (`http://localhost:8080/`). Dengan algoritma default Nginx (*Round Robin*), trafik terbukti terdistribusi secara merata ke seluruh instance backend yang aktif tanpa ada satu pun request yang gagal (0% *error rate*):

| Skenario Horizontal | Jumlah Instance | Distribusi Request per Instance | Total Waktu Eksekusi | Rata-rata Latensi | Latensi Maksimum |
| :--- | :---: | :--- | :---: | :---: | :---: |
| **Baseline (3 Instance)** | 3 (`app1`–`app3`) | `app1`: 100 (33.3%)<br>`app2`: 100 (33.3%)<br>`app3`: 100 (33.3%) | 6.41 detik | 535.80 ms | 4424.37 ms |
| **Scale-Up (4 Instance)** | 4 (`app1`–`app4`) | `app1`: 75 (25.0%)<br>`app2`: 75 (25.0%)<br>`app3`: 75 (25.0%)<br>`app4`: 75 (25.0%) | 1.82 detik | 149.87 ms | 266.20 ms |

Penambahan 1 instance (`app4`) berhasil memangkas beban masing-masing kontainer dari 100 request menjadi 75 request, sekaligus mempercepat waktu penyelesaian keseluruhan dari **6.41 detik menjadi 1.82 detik** (meningkat lebih dari 3 kali lipat) dan menurunkan lonjakan latensi maksimum secara drastis dari 4424.37 ms menjadi 266.20 ms.

---

### 2. Perbandingan Horizontal Scaling vs. Vertical Scaling

Berikut adalah perbandingan performa antara arsitektur multi-instance (Horizontal Scaling) dan single-instance berkapasitas lebih besar (Vertical Scaling):

| Metrik Pengujian | Horizontal (3 Instance) | Horizontal (4 Instance) | Vertical (1 Instance Besar: `app-vertical`) |
| :--- | :---: | :---: | :---: |
| **Total Request / Gagal** | 300 / 0 | 300 / 0 | 300 / 0 |
| **Total Waktu** | 6.41 detik | **1.82 detik** | 3.55 detik |
| **Rata-rata Latensi** | 535.80 ms | **149.87 ms** | 298.55 ms |
| **Latensi Maksimum** | 4424.37 ms | **266.20 ms** | 1615.41 ms |
| **Distribusi Trafik** | Merata (33.3% per node) | Merata (25.0% per node) | Terpusat 100% di 1 node |

**Kesimpulan untuk Kasus *Thundering Herd* (TicketGo):**
**Horizontal Scaling (4 instance)** terbukti paling tangguh dan unggul untuk menangani skenario *thundering herd* seperti penjualan tiket konser TicketGo. Alasannya:
1. **Throughput & Antrean Koneksi:** Pada skenario *Vertical Scaling* (`app-vertical`), meskipun spesifikasi CPU/RAM dinaikkan, seluruh 30 koneksi konkuren tetap mengantre pada satu *event loop* / satu proses Python tunggal (`python3 app.py`). Akibatnya, latensi maksimum masih melonjak hingga **1615.41 ms** dan waktu total mencapai **3.55 detik**. Sebaliknya, pada *Horizontal Scaling* 4 instance, antrean dipecah ke 4 proses independen secara paralel sehingga rata-rata latensi turun hingga **149.87 ms**.
2. **High Availability (Eliminasi Single Point of Failure):** Jika `app-vertical` mengalami *crash* atau kehabisan memori akibat lonjakan 1 juta pengguna, seluruh sistem TicketGo langsung lumpuh total. Pada arsitektur horizontal, jika satu instance tumbang, Nginx dapat mengalihkan trafik ke instance lain yang masih sehat.
3. **Batas Skalabilitas:** *Vertical scaling* memiliki batas fisik (*hardware ceiling*) pada satu mesin, sedangkan *horizontal scaling* dapat terus ditambah nodenya selama lonjakan berlangsung.

---

### 3. Keterbatasan Simulasi vs. Auto-Scaling Cloud Nyata

Simulasi lokal menggunakan Docker Compose ini memiliki keterbatasan mendasar dibandingkan layanan *auto-scaling* cloud produksi (seperti AWS Auto Scaling Group atau Kubernetes HPA):
* **Intervensi Manual vs. Otomatisasi:** Dalam eksperimen ini, penambahan kapasitas dari 3 ke 4 instance dilakukan secara manual dengan mengubah file `docker-compose.yml` dan `nginx.conf`, lalu me-restart layanan. Di cloud nyata, kapasitas bertambah (*scale-out*) dan berkurang (*scale-in*) secara dinamis tanpa campur tangan manusia saat trafik TicketGo melonjak maupun mereda.
* **Service Discovery Statis:** Konfigurasi `upstream` pada Nginx ditulis secara statis (*hardcoded*). Jika ada kontainer baru bertambah atau mati, Nginx tidak mengetahuinya secara otomatis tanpa konfigurasi ulang.

**Komponen yang Dibutuhkan untuk Otomatisasi Penuh:**
1. **Metric Collector & Monitoring (mis. Prometheus / AWS CloudWatch):** Bertugas mengumpulkan metrik *real-time* dari setiap instance seperti utilisasi CPU, penggunaan RAM, jumlah koneksi aktif, dan *request per second* (RPS).
2. **Auto-Scaler / Orchestrator (mis. Kubernetes HPA / AWS ASG):** Komponen pengambil keputusan yang mengevaluasi ambang batas metrik (misalnya, jika rata-rata CPU > 70% selama 1 menit, otomatis memicu pembuatan kontainer/VM baru).
3. **Active Health Check & Dynamic Service Discovery:** Mekanisme pada Load Balancer untuk memeriksa kesehatan tiap backend secara berkala (`/health`). Jika ada instance yang lambat atau mati, instance tersebut otomatis dikeluarkan dari rotasi trafik, dan instance baru yang siap langsung didaftarkan tanpa *downtime*.

## Struktur Submission

```
tugas-10-arsitektur-cloud-skalabel/
├── README.md
├── JURNAL.md
├── docker-compose.yml
├── app/
│   └── app.py
├── nginx/
│   └── nginx.conf
├── load_test.py
└── bukti/          # Output load test (horizontal vs vertical), screenshot docker compose ps
```

## Rubrik Penilaian (Tugas 10)

| Komponen | Bobot | Kriteria |
|---|---|---|
| LB & multi-instance berjalan | 30% | Nginx berhasil mendistribusikan request ke ≥3 instance berbeda |
| Load test & bukti distribusi | 25% | Angka konkret request per instance, bukan klaim tanpa data |
| Analisis Horizontal vs Vertical | 25% | Perbandingan berbasis hasil eksperimen sendiri, bukan teori generik |
| Analisis keterbatasan vs auto-scaling nyata | 10% | Paham perbedaan simulasi manual vs mekanisme otomatis di cloud asli |
| Proses & kontribusi kelompok | 10% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya konsep umum load balancing ke AI; **tidak boleh** meminta AI menuliskan isi `# TODO` di `app/app.py`, `nginx/nginx.conf`, atau `load_test.py`. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib mencatat apa yang terjadi jika satu instance `app` dimatikan saat load test berjalan (jalankan skenario ini dan catat hasilnya, jangan cuma diklaim tanpa data).
