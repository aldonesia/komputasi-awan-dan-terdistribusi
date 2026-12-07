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


## Jawaban Analisis Kelompok

1. Implementasi server Linux dengan skenario backup otomatis pada tugas ini merupakan simulasi penerapan konsep Infrastructure as a Service (IaaS). Hal ini didasarkan pada kebutuhan perusahaan untuk menyediakan lingkungan server yang dapat dikonfigurasi sesuai kebutuhan dalam menjalankan proses otomasi internal. Pada implementasi ini, Docker digunakan untuk membangun lingkungan server berbasis Ubuntu 22.04 yang dilengkapi dengan cron sebagai penjadwal tugas dan rsync sebagai perangkat untuk melakukan pencadangan data. Konfigurasi tersebut dijalankan melalui script provision.sh, yang bertanggung jawab menyiapkan direktori sumber dan tujuan backup, membuat pencadangan awal, serta mengatur proses backup otomatis setiap satu menit.

   Karakteristik IaaS terlihat dari adanya kendali pengguna terhadap konfigurasi sistem operasi, instalasi perangkat lunak, dan pengelolaan lingkungan server. Dalam penerapan IaaS berbasis cloud yang sebenarnya, penyedia layanan bertanggung jawab menyediakan infrastruktur fisik dan lapisan virtualisasi, sedangkan pengguna bertanggung jawab mengelola sistem operasi, aplikasi, serta konfigurasi yang berjalan di dalam mesin virtual. Hal ini berbeda dengan PaaS, yang sebagian besar pengelolaan sistem operasi dan runtime ditangani oleh penyedia layanan, maupun SaaS yang menyediakan aplikasi siap digunakan oleh pengguna. Oleh karena itu, kebutuhan perusahaan dalam studi kasus ini lebih sesuai dengan pendekatan IaaS karena perusahaan memerlukan fleksibilitas untuk mengatur lingkungan Linux dan menjalankan script otomasi sesuai kebutuhannya. Meskipun demikian, Docker dalam tugas ini hanya digunakan sebagai media simulasi pengelolaan server, bukan sebagai layanan IaaS secara langsung.


2. Docker Container dan Virtual Machine (VM) sama-sama dapat digunakan untuk menyediakan lingkungan komputasi, tetapi memiliki mekanisme virtualisasi yang berbeda. Docker menggunakan pendekatan containerization, yaitu menjalankan aplikasi dalam lingkungan terisolasi dengan berbagi kernel sistem operasi host. Sementara itu, VM menggunakan hypervisor untuk menjalankan sistem operasi tamu (guest operating system) yang memiliki kernel sendiri. Perbedaan tersebut membuat Docker Container cenderung lebih ringan dalam penggunaan sumber daya dan lebih cepat dijalankan dibandingkan VM. Sebaliknya, VM menyediakan isolasi pada tingkat mesin virtual dan kendali yang lebih luas terhadap sistem operasinya.

   Pada implementasi tugas ini, Docker digunakan untuk membangun lingkungan Ubuntu 22.04 yang telah dilengkapi cron dan rsync. Seluruh kebutuhan tersebut dikemas dalam satu image sehingga proses pembangunan dan pengujian server dapat dilakukan secara praktis tanpa harus menyediakan mesin virtual secara penuh. Pendekatan ini memudahkan proses simulasi provisioning server dan pengujian backup otomatis. Keberhasilan proses tersebut terlihat dari hasil pengujian, yaitu Docker image berhasil dibangun, provisioning berhasil dijalankan, dan proses backup otomatis tercatat berhasil sebanyak dua kali dengan interval sekitar satu menit.

   Namun, Docker belum sepenuhnya merepresentasikan lingkungan IaaS yang sebenarnya karena container masih bergantung pada kernel sistem operasi host. Selain itu, implementasi ini belum mencakup pengelolaan infrastruktur virtual seperti alokasi sumber daya melalui hypervisor, konfigurasi jaringan virtual, serta pengelolaan penyimpanan cloud. Beberapa keterbatasan Docker dalam merepresentasikan IaaS antara lain:

      - Container tidak memiliki kernel sendiri sehingga pengelolaan kernel tidak dapat dilakukan secara mandiri seperti pada VM.
      
      - Isolasi container berada pada tingkat proses dan sistem operasi, bukan isolasi mesin virtual secara penuh.

      - Simulasi belum mencakup pengelolaan infrastruktur cloud seperti konfigurasi jaringan virtual, kapasitas komputasi, dan penyimpanan cloud.

      - Pengujian dilakukan pada lingkungan Docker lokal sehingga belum menggambarkan pengelolaan server cloud secara langsung.

   Dengan demikian, Docker sesuai digunakan untuk menyimulasikan pengelolaan lingkungan server dan menguji proses otomasi sederhana seperti pencadangan data. Akan tetapi, penggunaan VM lebih tepat apabila perusahaan membutuhkan kendali lebih luas terhadap sistem operasi, pengaturan kernel, isolasi tingkat mesin virtual, atau konfigurasi infrastruktur yang tidak dapat direpresentasikan hanya melalui container. Oleh karena itu, Docker dalam tugas ini dapat menggambarkan sebagian tanggung jawab pengguna pada model IaaS, tetapi tidak menggantikan keseluruhan karakteristik infrastruktur VM.


   3. Apabila sistem backup otomatis diterapkan pada infrastruktur cloud sebenarnya, perusahaan dapat menggunakan layanan Amazon Elastic Compute Cloud (Amazon EC2) dari AWS. Layanan ini menyediakan mesin virtual yang memungkinkan pengguna menentukan spesifikasi komputasi dan mengelola sistem operasi sesuai kebutuhan. Berdasarkan implementasi kelompok, sistem hanya menjalankan proses pencadangan data menggunakan rsync dan penjadwalan otomatis menggunakan cron. Beban kerja tersebut relatif sederhana sehingga penggunaan instance berukuran kecil dapat dipertimbangkan sebagai pilihan awal, misalnya Amazon EC2 tipe t2.micro dengan spesifikasi 1 vCPU dan RAM 1 GiB yang menjalankan sistem operasi Linux.

   Sebagai dasar perhitungan, digunakan skema pembayaran On-Demand dengan asumsi penggunaan server selama 730 jam dalam satu bulan. Berdasarkan harga AWS untuk instance t2.micro Linux di wilayah US East (N. Virginia), tarif yang digunakan adalah US$0,0116 per jam. https://aws.amazon.com/ec2/instance-types/t2/

   Perhitungan estimasi biaya komputasi adalah sebagai berikut:

      - Diketahui:

      - Provider: Amazon Web Services (AWS).

      - Layanan: Amazon EC2.

      - Instance type: t2.micro.

      - Jumlah vCPU: 1 vCPU.

      - Memori: 1 GiB.

      - Sistem operasi: Linux.

      - Tarif per jam: US$0,0116.

      - Asumsi penggunaan: 730 jam per bulan.

      - Wilayah harga: US East (N. Virginia).

   Perhitungan:

      - Biaya bulanan = Tarif per jam × Durasi penggunaan = US$0,0116 × 730 jam = US$8,468 atau sekitar US$8,47 per bulan.

   Hasil perhitungan tersebut merupakan estimasi biaya komputasi EC2 dan belum mencakup biaya penyimpanan Amazon EBS, transfer data, alamat IPv4 publik, pajak, maupun layanan tambahan lainnya. Harga aktual juga dapat berbeda bergantung pada wilayah cloud dan konfigurasi layanan yang dipilih.

   Selain biaya komputasi, perusahaan perlu mempertimbangkan kebutuhan penyimpanan karena sistem menjalankan backup otomatis setiap satu menit. Jika proses tersebut diterapkan secara terus-menerus, jumlah data cadangan dapat bertambah sehingga membutuhkan kapasitas penyimpanan yang memadai. Oleh sebab itu, penerapan pada lingkungan produksi perlu disertai pengelolaan kapasitas dan kebijakan retensi backup agar penyimpanan tidak terus bertambah tanpa batas. Berdasarkan kebutuhan tersebut, penggunaan VM berukuran kecil dapat menjadi pilihan awal yang ekonomis untuk menjalankan otomasi backup sederhana. Namun, spesifikasi akhir tetap harus disesuaikan dengan volume data, frekuensi pencadangan, dan kebutuhan operasional perusahaan.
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
