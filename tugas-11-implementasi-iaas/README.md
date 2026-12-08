# Tugas 11 (Pekan 11) — Implementasi IaaS

**Materi terkait:** Infrastructure as a Service (IaaS).

## Studi Kasus

Sebuah perusahaan butuh **server Linux kustom** untuk menjalankan script otomasi internal (mis. backup rutin, pembersihan log, health check) dengan **biaya minimal**.

## Kenapa Docker, Bukan AWS/Azure Free Tier?z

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
Skenario penyediaan server Linux kustom (`backup-server` dengan image `foodgo-custom-vm` dan *script* `./provision.sh`) untuk menjalankan otomasi *backup* masuk ke model **Infrastructure as a Service (IaaS)** karena yang disediakan adalah sumber daya komputasi, penyimpanan, dan lingkungan dasar tempat kita memegang kendali penuh atas sistem.
- **Pembagian tanggung jawab di IaaS:** Penyedia infrastruktur atau *host* mengelola perangkat keras, jaringan dasar, dan lapisan virtualisasi/*hypervisor*, sedangkan kita bertanggung jawab penuh atas **sistem operasi/lingkungan di dalam instance**, pengaturan layanan (`cron`, `rsync`), keamanan dan integritas data, hingga *script* otomasi (`/usr/local/bin/backup.sh`) serta mekanisme pencadangan/pemulihannya.
- **Mengapa bukan PaaS:** Pada **Platform as a Service (PaaS)**, penyedia platform mengelola OS, *runtime*, *patching*, dan *scaling*, sehingga pengguna hanya fokus pada aplikasi tanpa mengatur *daemon* OS atau penjadwalan level sistem secara langsung.
- **Mengapa bukan SaaS:** Pada **Software as a Service (SaaS)**, aplikasi *backup* atau layanan sudah jadi dan dikelola penuh oleh penyedia; pengguna hanya memakai fitur aplikasinya tanpa akses konfigurasi OS maupun *script* internal.

2. Jelaskan **perbedaan Docker container vs VM sungguhan** (isolasi kernel, overhead, use case mana yang lebih cocok untuk container vs VM) — dan kapan simulasi Docker ini **tidak cukup** merepresentasikan IaaS asli (mis. jika perusahaan butuh kernel Linux custom atau OS berbeda dari host).
| Aspek | Docker Container (`backup-server`) | Virtual Machine (VM) Sungguhan |
| :--- | :--- | :--- |
| **Isolasi Kernel** | Berbagi kernel OS yang sama dengan *host* (menggunakan *namespaces* dan *cgroups*); isolasi terjadi di level proses dan lingkungan. | Memiliki *guest* OS dan kernel sendiri yang terisolasi penuh dari *host* melalui *hypervisor*. |
| **Overhead & Startup** | Sangat ringan dan cepat menyala karena tidak perlu *booting* OS lengkap; konsumsi memori dan CPU lebih hemat. | Lebih berat karena setiap VM menjalankan OS penuh beserta kernel dan layanannya sendiri. |
| **Use Case Paling Cocok** | *Microservice*, *job*/otomasi ringan, *CI/CD*, serta simulasi atau pengembangan yang butuh *startup* cepat dan efisiensi *resource*. | Beban kerja yang butuh isolasi ketat antar-*tenant*, aplikasi *legacy* berat, atau kontrol penuh atas OS dan kernel. |

**Kapan Simulasi Docker Tidak Cukup Merepresentasikan IaaS Asli?**
Simulasi Docker menjadi **tidak cukup** apabila kebutuhan perusahaan mencakup hal-hal berikut:
1. **Kernel Linux kustom atau modul kernel khusus:** Karena container berbagi kernel dengan *host*, kita tidak dapat memuat modul kernel tertentu, mengganti versi/parameter kernel inti secara independen, atau menguji perilaku level kernel yang terisolasi penuh.
2. **Sistem operasi berbeda dari host:** Container Linux berjalan di atas kernel Linux *host* (di Windows/macOS melalui Docker Desktop yang menjalankan Linux VM di latar belakang), sehingga tidak cocok jika perusahaan membutuhkan OS non-Linux secara *native* (seperti Windows Server) atau lingkungan OS yang sepenuhnya terpisah.
3. **Isolasi keamanan dan infrastruktur level hypervisor:** Jika membutuhkan batas isolasi *tenant* yang lebih ketat, *virtual hardware* terdedikasi, atau siklus *boot* OS penuh khas VM, VM sungguhan lebih sesuai dibanding container.

3. Estimasi kasar: jika ini benar-benar di-deploy ke VM cloud (mis. AWS EC2 t2.micro Free Tier), instance seperti apa yang dibutuhkan dan berapa biayanya jika keluar dari batas free tier?
Untuk beban kerja *script* otomasi *backup* terjadwal (`cron` + `rsync` pada file berukuran kecil-menengah), instance *general-purpose* kecil sudah cukup memadai:
- **Instance yang dibutuhkan:** **AWS EC2 `t2.micro`** (1 vCPU, 1 GiB RAM) atau **`t3.micro`** (2 vCPU *burstable*, 1 GiB RAM) dengan penyimpanan *root* EBS (misalnya 8–20 GB, menyesuaikan seberapa besar dan sering folder `backup-YYYYMMDD-HHMMSS` menumpuk).
- **Estimasi biaya jika keluar dari batas Free Tier (tarif On-Demand Linux di *region* `us-east-1`):**
  - **`t2.micro`:** sekitar **$0,0116/jam** → jika menyala 24/7 selama sebulan (~730 jam), biayanya sekitar **~$8,47/bulan** (belum termasuk biaya EBS di luar batas gratis, *snapshot* EBS, dan *data transfer* keluar / *egress*).
  - **`t3.micro`:** sekitar **$0,0104/jam** → sekitar **~$7,59/bulan** untuk ~730 jam pemakaian, dengan potensi biaya tambahan jika pemakaian CPU terus melampaui *baseline* CPU *credits* dalam mode *Unlimited*.
*(Catatan: Estimasi di atas bersifat kasar berdasarkan tarif On-Demand `us-east-1` dan dapat berbeda sesuai region, kapasitas storage/EBS, frekuensi backup, serta kurs rupiah).*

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


- `JURNAL.md` wajib menjelaskan fungsi tiap bagian `provision.sh` yang kalian tulis, termasuk apa yang terjadi jika salah satu baris dihapus (coba sendiri dan catat hasilnya).
