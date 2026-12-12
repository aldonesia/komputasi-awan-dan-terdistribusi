# Tugas 11 (Pekan 11) — Implementasi IaaS

**Materi terkait:** Infrastructure as a Service (IaaS).

## Studi Kasus

Sebuah perusahaan butuh **server Linux kustom** untuk menjalankan script otomasi internal (mis. backup rutin, pembersihan log, health check) dengan **biaya minimal**.

## Kenapa Docker, Bukan AWS/Azure Free Tier?

Materi IaaS biasanya diajarkan dengan provisioning VM sungguhan di AWS EC2/Azure Free Tier. Di kelas ini, kita **sengaja mengganti dengan Docker container** sebagai simulasi VM, supaya:
- Tidak ada risiko tidak sengaja kena biaya (VM cloud tetap bisa menagih walau "free tier" jika lupa dimatikan, kena data transfer, dsb).
- Tidak perlu kartu kredit/verifikasi identitas untuk daftar akun cloud.
- Semua bisa dikerjakan offline di laptop, kapan saja, tanpa kuota internet besar.

**Konsekuensi yang harus kalian sadari dan analisis** (bagian penting dari penilaian tugas ini): container Docker **bukan virtualisasi penuh** seperti VM sungguhan — container berbagi kernel dengan host, sedangkan VM (baik on-premise via VirtualBox maupun di cloud) punya kernel sendiri yang terisolasi penuh lewat hypervisor. Ini akan kalian bahas di bagian analisis.

## Tugas Kelompok

1. Buat `Dockerfile` yang mensimulasikan "VM Linux kustom" — mulai dari base image OS penuh (bukan `-slim`/`-alpine`), lalu install tools yang dibutuhkan skrip otomasi kalian (mis. `cron`, `rsync`, `curl`).
2. Tulis `provision.sh` — script Bash otomasi **perusahaan** yang benar-benar berguna, pilih salah satu skenario (atau buat versi kalian sendiri, jelaskan di README):
   - **Backup otomatis**: mem-backup sebuah folder ke folder lain terjadwal (pakai `cron`).
   - **Log rotation & cleanup**: menghapus/mengompres log lebih dari N hari.
   - **Health check**: mengecek periodik apakah sebuah service (mis. port tertentu) masih hidup, dan mencatat ke file log jika mati.
3. `Dockerfile` harus meng-copy `provision.sh` ke dalam image dan menjalankannya sebagai bagian dari startup container (simulasi: begitu "VM" menyala, otomasi langsung aktif — seperti *user data script* di EC2).
4. Buktikan otomasi benar-benar berjalan di dalam container (mis. tunjukkan file backup baru muncul, atau log rotation terjadi, atau health check mendeteksi service mati) — screenshot/log di `bukti/`.

## Cara Menjalankan

```bash
docker build -t foodgo-custom-vm .
docker run --rm -it foodgo-custom-vm
```

## Analisis yang Wajib Ditulis di `README.md`

1. Jelaskan mengapa skenario ini termasuk **IaaS** (bukan PaaS/SaaS) — kaitkan dengan siapa yang bertanggung jawab mengelola apa (OS, runtime, aplikasi) di model IaaS.
2. Jelaskan **perbedaan Docker container vs VM sungguhan** (isolasi kernel, overhead, use case mana yang lebih cocok untuk container vs VM) — dan kapan simulasi Docker ini **tidak cukup** merepresentasikan IaaS asli (mis. jika perusahaan butuh kernel Linux custom atau OS berbeda dari host).
3. Estimasi kasar: jika ini benar-benar di-deploy ke VM cloud (mis. AWS EC2 t2.micro Free Tier), instance seperti apa yang dibutuhkan dan berapa biayanya jika keluar dari batas free tier?

## Analisis Kelompok
   1. Skenario otomasi backup ini berkaitan erat dengan konsep Infrastructure as a Service atau IaaS karena mencerminkan pembagian tanggung jawab pengelolaan sistem pada level infrastruktur virtual. Pada layanan IaaS, penyedia layanan cloud hanya menyediakan dan mengelola infrastruktur dasar seperti perangkat keras fisik, jaringan, media penyimpanan, dan lapisan virtualisasi. Sementara itu, pengguna memiliki kendali sekaligus tanggung jawab penuh untuk mengelola sistem operasi beserta pembaruan dan keamanannya, menginstal utilitas pendukung seperti cron dan rsync, menyusun serta menjalankan skrip backup otomatis, menjaga data, hingga menentukan kebijakan retensi file backup. Hal ini sangat berbeda jika dibandingkan dengan model layanan cloud lainnya. Pada Platform as a Service atau PaaS, penyedia layanan turut mengelola sistem operasi dan lingkungan runtime, sehingga pengguna cukup berfokus pada pengembangan aplikasi dan pengelolaan data tanpa perlu mengurus konfigurasi server maupun penjadwalan cron secara manual. Sementara pada Software as a Service atau SaaS, pengguna langsung memakai aplikasi siap pakai melalui antarmuka yang tersedia tanpa perlu mengelola server, sistem operasi, maupun runtime sama sekali.

2. Perbandingan antara Docker container dan Virtual Machine atau VM terletak pada arsitektur kernel dan tingkat isolasinya. Docker container berjalan langsung di atas sistem operasi host dan berbagi kernel yang sama dengan host tersebut, sedangkan VM memiliki sistem operasi serta kernel guest tersendiri yang dijalankan melalui lapisan hypervisor. Karena tidak perlu melakukan booting sistem operasi dari awal, container memiliki overhead resource yang jauh lebih kecil dan waktu startup yang sangat singkat, sebagaimana terlihat pada hasil pengamatan saat container langsung aktif menjalankan proses provisioning dalam hitungan detik. Berdasarkan karakteristik tersebut, container sangat cocok digunakan untuk menjalankan aplikasi yang bersifat portabel, membutuhkan waktu aktif yang cepat, dan dapat berjalan menggunakan kernel yang sesuai dengan host. Sebaliknya, VM lebih tepat dipilih apabila sistem membutuhkan konfigurasi kernel khusus, sistem operasi yang berbeda dari host, penggunaan modul kernel atau driver spesifik, maupun batas isolasi keamanan yang jauh lebih ketat. Sebagai batasan dari proyek simulasi ini, container yang digunakan berjalan secara lokal di satu perangkat laptop dan bukan merupakan lingkungan VM yang terpisah. Selain itu, direktori sumber data dan direktori tujuan backup masih berada di dalam container yang sama, sehingga untuk penerapan di lingkungan produksi yang sesungguhnya diperlukan media penyimpanan terpisah seperti volume eksternal atau object storage agar salinan backup tetap aman dan tidak ikut hilang apabila container maupun host mengalami kerusakan.

3. Untuk memenuhi kebutuhan beban kerja berupa backup berkala dengan tingkat konsumsi sumber daya yang rendah, kandidat spesifikasi mesin virtual yang paling sesuai adalah instance burstable berukuran kecil seperti AWS EC2 t3.micro dengan konfigurasi 2 vCPU dan 1 GB RAM, atau dapat dibandingkan dengan t2.micro yang memiliki 1 vCPU dan 1 GB RAM apabila tersedia pada region yang dipilih. Sebagai dasar simulasi perhitungan biaya, digunakan region Asia Pacific Jakarta dengan asumsi mesin virtual menyala secara terus-menerus selama satu bulan penuh yaitu 730 jam. Berdasarkan referensi tarif resmi AWS untuk region Asia Pacific Jakarta, estimasi harga sewa komputasi Linux On-Demand untuk instance t3.micro adalah sekitar 0,0132 dolar AS per jam. Jika dikalikan dengan waktu operasional selama 730 jam dalam sebulan, maka biaya sewa mesin virtual adalah sekitar 9,64 dolar AS. Untuk mendukung penyimpanan sistem operasi serta penampungan file hasil backup, ditambahkan kapasitas disk EBS gp3 sebesar 20 GB dengan estimasi tarif sekitar 0,096 dolar AS per GB per bulan sehingga menambah biaya sebesar 1,92 dolar AS, sedangkan biaya transfer data keluar diasumsikan nol dolar AS karena proses penyalinan backup dilakukan secara internal di dalam server yang sama. Dengan menjumlahkan komponen komputasi dan penyimpanan tersebut, total estimasi biaya bulanan di luar skema free tier adalah sekitar 11,56 dolar AS per bulan.

   Sumber resmi :
   - https://aws.amazon.com/id/ec2/pricing/on-demand


## Struktur Submission

```
tugas-11-implementasi-iaas/
├── README.md      # Analisis IaaS + perbedaan Docker vs VM
├── JURNAL.md
├── Dockerfile
├── provision.sh
└── bukti/          # Bukti otomasi berjalan (log, screenshot)
```

## Rubrik Penilaian (Tugas 11)

| Komponen | Bobot | Kriteria |
|---|---|---|
| `Dockerfile` valid & ter-build | 20% | Image berhasil dibangun dari base OS penuh |
| Script otomasi benar-benar berfungsi | 35% | Bukti nyata (log/screenshot) otomasi berjalan sesuai skenario dipilih |
| Analisis IaaS & keterbatasan simulasi Docker | 30% | Paham perbedaan container vs VM, bukan sekadar definisi |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya opsi skenario otomasi apa saja yang umum dipakai; **tidak boleh** meminta AI menuliskan isi `provision.sh` atau `Dockerfile` secara lengkap. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib menjelaskan fungsi tiap bagian `provision.sh` yang kalian tulis, termasuk apa yang terjadi jika salah satu baris dihapus (coba sendiri dan catat hasilnya).
