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

## Analisis Kelompok
1. Bukti Distribusi Beban,
   Tabel Perbandingan Distribusi (3 Instance vs 4 Instance)

   | Skenario | app1 | app2 | app3 | app4 | Error | Total Durasi |
   |---|---:|---:|---:|---:|---:|---:|
   | 3 Instance Horizontal | 100 | 100 | 100 | - | 0 | 4.04 detik |
   | 4 Instance Horizontal | 75 | 75 | 75 | 75 | 0 | 2.83 detik | 

   ### Bukti Eksekusi 3 Instance
   Seluruh kontainer `nginx`, `app1`, `app2`, dan `app3` berjalan normal dan sehat. Pengujian manual menggunakan `curl` secara berulang menampilkan respons yang bergantian antar-instance, serta hasil *load test* 300 *request*, *concurrency* 30 membuktikan beban trafik terbagi secara merata ke masing-masing backend `app1`: 100, `app2`: 100, dan `app3`: 100 *request* tanpa satu pun error dalam waktu 4,04 detik.

    ![Status Container 3 Instance](bukti/CEK%20STATUS%20CONTAINER.png)
    ![Cek Curl app1-app3](bukti/CEK%20CURL%20RESPONS%20APP1-APP2-APP3.png)
    ![Hasil Load Test 3 Instance](bukti/HASIL%20LOAD%20TEST%20(4%20DETIK).png)

   ### Bukti Eksekusi 4 Instance (Scale-Up Manual)
   Setelah menambahkan layanan `app4` pada `docker-compose.yml` dan memperbarui blok `upstream` di `nginx/nginx.conf`, seluruh kontainer berjalan normal. Hasil *load test* 300 *request*, *concurrency* 30 menunjukkan bahwa penambahan *node* keempat menurunkan porsi beban kerja per *instance* dari ~33,3% (100 *request*) menjadi 25% `app1`: 75, `app2`: 75, `app3`: 75, dan `app4`: 75 *request* tanpa error, sekaligus mempercepat total waktu penyelesaian dari 4,04 detik menjadi 2,83 detik.

    ![Status Container 4 Instance](bukti/CEK%20STATUS%20CONTAINER%20LANJUTAN%20(5%20CONTAINER).png)
    ![Hasil Load Test 4 Instance](bukti/HASIL%20LOAD%20TEST%20LANJUTAN%20(2%20DETIK).png)


2. Horizontal VS Vertical Scaling

   | Skenario | Jumlah Node | Resource / Konfigurasi | Total Request | Concurrency | Error | Total Durasi |
   |---|---:|---|---:|---:|---:|---:|
   | Horizontal 3 Instance | 3 | 3 container (`app1`–`app3`) + Nginx Round-Robin | 300 | 30 | 0 | 4.04 detik |
   | Horizontal 4 Instance | 4 | 4 container (`app1`–`app4`) + Nginx Round-Robin | 300 | 30 | 0 | 2.83 detik |
   | Horizontal Failover (`app2` dimatikan) | 4 → 3 | 4 container awal, `app2` dihentikan di tengah proses | 2.000 | 30 | 0 | 7.13 detik |
   | Vertical Scaling | 1 | 1 container tunggal (`--cpus=2 --memory=1g`) | 300 | 30 | 0 | 30.37 detik |

      Berdasarkan data hasil pengujian pada tabel di atas, arsitektur horizontal scaling mencatatkan waktu penyelesaian yang jauh lebih cepat dibandingkan vertical scaling untuk beban 300 request pada tingkat concurrency 30. Konfigurasi 3 instance dengan durasi 4,04 detik bekerja sekitar 7,5 kali lebih cepat, sedangkan konfigurasi 4 instance dengan durasi 2,83 detik bekerja sekitar 10,7 kali lebih cepat dibandingkan 1 instance besar yang membutuhkan waktu 30,37 detik. Peningkatan alokasi sumber daya menjadi 2 CPU dan 1 gigabita RAM pada satu node tunggal tidak otomatis menghilangkan bottleneck karena seluruh koneksi konkuren tetap harus mengantre pada satu proses aplikasi, satu port jaringan, dan satu siklus pemrosesan yang sama, terutama ketika setiap permintaan memiliki jeda pemrosesan seperti jeda waktu 0,05 detik. Sebaliknya, pada arsitektur horizontal scaling, antrean beban kerja tersebut dipecah dan diproses secara paralel oleh beberapa kontainer terpisah melalui load balancer.

      #### Alasan Arsitektur Horizontal Lebih Tangguh untuk *Thundering Herd* TicketGo
      - **Pemrosesan Paralel & Antrean Koneksi:** Saat terjadi lonjakan trafik ekstrem (*thundering herd*) seperti *war* tiket pada TicketGo, ribuan pengguna mengirimkan permintaan secara bersamaan dalam hitungan detik. Dengan arsitektur horizontal, *load balancer* Nginx memecah gelombang koneksi tersebut dan mendistribusikannya secara paralel ke banyak antrean kontainer backend yang independen. Sebaliknya, pada satu proses tunggal di arsitektur vertikal, seluruh koneksi konkuren harus mengantre pada satu titik masuk dan satu alur kerja aplikasi saja, sehingga lonjakan trafik langsung memicu penumpukan antrean (*queue bottleneck*) dan lonjakan latensi.
      - **Ketersediaan Tinggi (*Fault Tolerance*):** Berdasarkan hasil pengujian saat `app2` dihentikan secara mendadak di tengah aliran 2.000 *request*, Nginx segera mendeteksi kegagalan koneksi dan mengalihkan seluruh sisa trafik ke tiga *instance* yang masih aktif (`app1`, `app3`, dan `app4`) sehingga tingkat kegagalan di sisi klien tetap nol (`ERROR: 0`). Sebaliknya, arsitektur vertikal dengan satu *instance* besar memiliki risiko *single point of failure*, di mana apabila satu server tersebut mengalami *crash* akibat beban puncak, seluruh layanan pemesanan tiket akan lumpuh total.
      - **Batas Skalabilitas & Fleksibilitas:** Peningkatan kapasitas secara vertikal memiliki batas fisik perangkat keras dan plafon spesifikasi mesin induk yang mahal, serta umumnya membutuhkan waktu henti (*downtime*) saat melakukan *upgrade* atau *restart* kapasitas. Sebaliknya, arsitektur horizontal memberikan elastisitas tinggi karena pengelola sistem dapat menambah atau mengurangi jumlah *instance* backend secara dinamis (*scale-out* maupun *scale-in*) sesuai pola lonjakan trafik tanpa mengganggu layanan yang sedang berjalan.

    ![Hasil Uji Failover Mematikan 1 Instance](bukti/HASIL%20TEST%20MEMATIKAN%201%20INSTANCE.png)
    ![Hasil Uji Vertical Scaling](bukti/VERTICAL%20SCALING.png)

    ---

3. Keterbatasan Simulasi vs Auto-Scaling Nyata 

   Simulasi *load balancing* dan *scaling* menggunakan Docker Compose di laptop memberikan gambaran dasar mengenai cara kerja distribusi trafik dan pemrosesan paralel, tetapi kondisinya sangat berbeda dengan layanan *auto-scaling* cloud asli seperti AWS Auto Scaling Group (ASG). Pada lingkungan lokal dengan Docker Compose, penambahan atau pengurangan jumlah kontainer masih dilakukan secara manual oleh pengembang, seluruh kontainer berbagi sumber daya fisik yang terbatas pada satu mesin induk yang sama, dan belum terdapat mekanisme pemulihan otomatis (*self-healing*) untuk menghidupkan kembali kontainer yang mati di tengah pengujian. Sebaliknya, pada lingkungan produksi cloud asli, *auto-scaling* berjalan secara dinamis berdasarkan metrik beban waktu nyata seperti penggunaan CPU atau jumlah permintaan per detik, mendistribusikan *instance* ke berbagai server fisik dan zona ketersediaan (*Availability Zones*) yang terpisah demi ketahanan tingkat tinggi, serta secara otomatis mengganti *node* yang rusak tanpa intervensi manual.

   #### Keterbatasan pada Simulasi Ini
- **Scaling Bersifat Manual:** Penambahan kapasitas backend belum dapat merespons lonjakan trafik secara otomatis. Pengelola sistem masih harus menghentikan proses atau mengedit file `docker-compose.yml` untuk menambah layanan baru seperti `app4`, memperbarui daftar server pada blok `upstream` di `nginx/nginx.conf`, lalu melakukan *restart* atau *reload* kontainer secara manual agar konfigurasi terbaru aktif.
- **Resource Host Terbatas & Tidak Terisolasi Penuh:** Seluruh kontainer backend (`app1` hingga `app4`) beserta *load balancer* Nginx berjalan di atas satu mesin fisik laptop yang sama. Akibatnya, semua *instance* tetap berebut kapasitas CPU, RAM, dan jaringan dari satu perangkat induk sehingga tidak memiliki isolasi perangkat keras maupun ketahanan terhadap kegagalan mesin tunggal seperti pada infrastruktur *cloud* multi-server.
- **Tidak Ada Skala Turun (*Scale-In*) Otomatis:** Ketika lonjakan trafik sudah mereda dan beban kembali sepi, sistem simulasi ini tidak memiliki mekanisme untuk mematikan atau mengurangi kontainer yang menganggur secara otomatis. Seluruh *instance* akan terus menyala dan mengonsumsi sumber daya memori secara sia-sia hingga dihentikan secara manual oleh pengguna.

   #### Komponen yang Dibutuhkan Agar Menjadi Otomatis
1. **Metric Collector / Monitoring:** Komponen pengumpul telemetri (seperti Prometheus atau AWS CloudWatch) yang memantau metrik kesehatan dan beban sistem secara *real-time*, meliputi persentase penggunaan CPU, konsumsi memori (RAM), jumlah permintaan per detik (*Requests Per Second* / RPS), serta waktu respons atau latensi aplikasi.
2.  **Auto-Scaler & Scaling Policy:** Mesin pengambil keputusan (seperti AWS Auto Scaling Group atau Kubernetes Horizontal Pod Autoscaler) yang mengevaluasi data dari *monitoring* berdasarkan aturan ambang batas (*threshold*). Misalnya, memicu *scale-out* saat rata-rata CPU melewati 70%, melakukan *scale-in* saat CPU turun di bawah 30%, serta menerapkan jeda stabilisasi (*cooldown period*) agar sistem tidak terlalu sering menambah atau menghapus *instance* secara fluktuatif (*flapping*).
3.  **Active Health Check:** Mekanisme pemeriksaan kesehatan secara proaktif di mana *load balancer* secara berkala mengirimkan permintaan *probing* ke *endpoint* khusus (misalnya `/health`) pada setiap *instance*. Cara ini jauh lebih responsif dibandingkan hanya mengandalkan *passive health check* bawaan Nginx open-source yang baru mendeteksi gangguan setelah ada permintaan pengguna asli yang gagal terhubung.
4.  **Service Discovery / Dynamic Upstream:** Sistem pencatatan layanan dinamis (seperti Consul, etcd, atau DNS internal orkestrator) yang memungkinkan setiap *instance* baru mendaftarkan alamat IP dan *port*-nya secara otomatis ke *load balancer* begitu siap menerima trafik, serta mencabutnya segera saat *instance* dimatikan tanpa perlu menyunting file konfigurasi maupun me-*restart* Nginx secara manual.

   ### Kesimpulan
   Hasil pengujian menunjukkan lima hal.
   1. Nginx membagi beban sama rata. Pada load test 300 request dengan concurrency 30, round-robin mengirim 100 request ke tiap instance dalam konfigurasi 3 instance, dan 75 request ke tiap instance dalam konfigurasi 4 instance. Kedua skenario tidak menghasilkan error.
   2. Menambah instance mempercepat pemrosesan. Empat instance menyelesaikan beban dalam 2,83 detik, turun dari 4,04 detik pada tiga instance. Porsi tiap instance turun dari sekitar 33% menjadi 25%.
   3. Horizontal scaling mengalahkan vertical scaling. Satu instance dengan 2 CPU dan 1 GB RAM menyelesaikan beban yang sama dalam 30,37 detik, sekitar 7,5 kali lebih lambat dari 3 instance dan sekitar 10,7 kali lebih lambat dari 4 instance. Resource tambahan pada satu node tidak menghilangkan bottleneck, karena semua koneksi tetap mengantre di satu proses aplikasi.
   4. Arsitektur horizontal bertahan saat satu instance mati. Ketika app2 dimatikan di tengah 2.000 request, Nginx mengalihkan trafik ke instance yang masih hidup dan klien tidak menerima error. Satu server besar menjadi single point of failure: jika server itu crash, seluruh layanan berhenti.
   5. Simulasi ini punya keterbatasan dibanding auto-scaling cloud sungguhan. Pengembang menambah instance dengan tangan, semua kontainer berbagi satu mesin fisik, dan simulasi tidak punya scale-in otomatis maupun self-healing. Untuk meniru AWS Auto - - Scaling Group, sistem membutuhkan empat komponen:
   - metric collector, misalnya Prometheus atau CloudWatch
   - auto-scaler dengan scaling policy dan cooldown period
   - active health check
   - service discovery atau dynamic upstream

   Untuk lonjakan trafik seperti penjualan tiket konser, horizontal scaling dengan load balancer memberi waktu respons lebih cepat, ketahanan lebih tinggi, dan kapasitas yang lebih mudah diubah daripada vertical scaling. Tim yang ingin membawa arsitektur ini ke produksi perlu menambahkan auto-scaling dan health check otomatis.