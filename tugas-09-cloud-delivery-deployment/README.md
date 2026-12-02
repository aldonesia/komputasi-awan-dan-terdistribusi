# Tugas 9 (Pekan 9) — Cloud Delivery & Deployment Model

| Nama | NIM |
|---|---|
| [Ida Ayu Putri Suryapatni Basundari] | [103072400068] |
| [Delon Nicholas Hermawan] | [103072400156] |

**Materi terkait:** Karakteristik esensial cloud computing (NIST SP 800-145), Deployment Model (Public/Private/Hybrid/Community), Service Model (IaaS/PaaS/SaaS).

> Bagian 2 mata kuliah ini murni **analisis & desain di atas kertas** — tidak ada biaya cloud sama sekali, karena tugas berhenti di tahap rekomendasi, bukan implementasi nyata (implementasi baru mulai Tugas 11).

## Studi Kasus

Pemerintah ingin membangun **Sistem Data Kependudukan** (nama, NIK, alamat, data biometrik) yang:
- Sangat **rahasia** (data pribadi warga negara, diatur UU Perlindungan Data Pribadi).
- Diakses oleh **ribuan instansi** (dukcapil daerah, kepolisian, bank untuk verifikasi KYC) dengan pola akses yang **tidak rata** (lonjakan saat musim pemilu/pendaftaran sekolah).
- Butuh **skalabilitas** agar tidak downtime saat lonjakan akses, tapi **tidak boleh** datanya berada di infrastruktur yang tidak terkendali penuh oleh negara.

## Tugas Kelompok

1. **Rekomendasikan Deployment Model** (Public / Private / Hybrid / Community Cloud) yang paling tepat untuk sistem ini. Jelaskan alasannya berdasarkan **karakteristik NIST** (on-demand self-service, broad network access, resource pooling, rapid elasticity, measured service) dikaitkan dengan kebutuhan kerahasiaan vs skalabilitas.
**Jawaban:**
Model yang paling tepat adalah **Hybrid Cloud** (kombinasi **Government Private Cloud** di Pusat Data Nasional/PDN dengan **Public Cloud** untuk lapisan layanan tepi/*edge*).

* **Pemisahan Zona Data:** Basis data inti kependudukan (NIK, KK, foto biometrik sidik jari/iris) disimpan secara eksklusif di **Private Cloud** milik negara untuk menjamin kedaulatan data (*data sovereignty*) sesuai mandat UU PDP. Sementara itu, lapisan *API Gateway*, *caching* token sesi, dan portal antarmuka publik ditempatkan di **Public Cloud** bersertifikasi keamanan tingkat tinggi guna menyerap lonjakan trafik.
* **Analisis Karakteristik NIST:**
  * **Rapid Elasticity:** Terpenuhi melalui segmen *Public Cloud* saat terjadi *traffic spike* ekstrem (misalnya verifikasi pemilih tetap saat Pemilu, pendaftaran PPDB serentak, atau pembukaan rekening bank massal) tanpa harus membiarkan server fisik menganggur di hari biasa.
  * **Resource Pooling:** Pada segmen *Private Cloud*, sumber daya komputasi dipusatkan untuk dikonsumsi bersama secara terisolasi (*single-tenant* tingkat negara) oleh Kementerian Dalam Negeri, Dukcapil daerah, dan instansi penegak hukum tanpa berbagi infrastruktur fisik dengan pihak swasta.
  * **Broad Network Access:** Memungkinkan ribuan kantor Dukcapil kabupaten/kota, polsek, hingga sistem *core banking* melakukan kueri verifikasi *Know Your Customer* (KYC) secara standar melalui jaringan terenkripsi dari seluruh wilayah Indonesia.
  * **On-Demand Self-Service:** Tim DevOps pemerintah dapat memprovisikan *node* API tambahan atau lingkungan pengujian secara otomatis menjelang jadwal agenda nasional (seperti sensus penduduk) tanpa menunggu pengadaan perangkat keras baru.
  * **Measured Service:** Pemanfaatan sumber daya terukur secara presisi, terutama untuk mencatat kuota hit API verifikasi KYC dari pihak ketiga (perbankan/fintech) sebagai dasar audit dan penerapan PNBP (Penerimaan Negara Bukan Pajak).

2. **Rekomendasikan Service Model** (IaaS / PaaS / SaaS) yang tepat untuk komponen-komponen berbeda dari sistem ini (boleh berbeda service model untuk komponen berbeda, mis. database inti vs portal publik untuk pengecekan status).
**Jawaban:**
Pendekatan *multi-tier* digunakan agar kontrol keamanan berbanding lurus dengan tingkat sensitivitas data:

| Komponen Sistem | Service Model | Alasan Teknis & Kepatuhan |
| :--- | :--- | :--- |
| **Core Population & Biometric Database**<br>*(Penyimpanan NIK, biometrik, log transaksi kependudukan)* | **IaaS**<br>*(pada Private Cloud)* | Memberikan kendali penuh kepada tim keamanan siber negara atas sistem operasi, enkripsi tingkat disk/kolom (*Transparent Data Encryption*), manajemen kunci kriptografi (*HSM*), dan isolasi jaringan tanpa ketergantungan pada *runtime* pihak ketiga. |
| **API Gateway & KYC Verification Engine**<br>*(Layanan pencocokan data untuk Bank, BPJS, Kepolisian)* | **PaaS**<br>*(pada Hybrid/Public Edge)* | Memudahkan orkestrasi kontainer (*auto-scaling* Kubernetes) untuk menangani jutaan permintaan `POST /verify-nik` per menit saat jam sibuk, sehingga pengembang fokus pada logika validasi dan *rate-limiting* tanpa mengelola *patching* OS secara manual. |
| **Portal Layanan Publik & Monitoring**<br>*(Cek status pengajuan KTP-el, pelaporan data, dashboard analitik eksekutif)* | **SaaS / Managed PaaS** | Mempercepat distribusi layanan informasi non-sensitif (statis) kepada masyarakat luas melalui jaringan CDN terkelola, serta menyediakan layanan kolaborasi dan *ticketing* bantuan antar-operator Dukcapil daerah dengan pemeliharaan minimal. |

3. Jelaskan **minimal 2 risiko spesifik** dari pilihan kalian dan mitigasinya (mis. jika Hybrid Cloud dipilih: risiko sinkronisasi data antara private & public segment).

**Jawaban:**

Risiko 1: Kebocoran Data pada Lapisan Integrasi (Private–Public Boundary)

Saat portal atau API Gateway di segmen Public Cloud meneruskan permintaan verifikasi KYC ke Private Cloud, celah pada konfigurasi API atau man-in-the-middle berpotensi mengekspos data NIK dan biometrik warga.

Mitigasi:
  - *Zero-Data-at-Rest di Public Cloud:* Segmen Public Cloud dilarang menyimpan payload data kependudukan maupun biometrik dalam disk persisten. Layanan KYC hanya mengembalikan respons boolean/skor kecocokan (Match: True/False atau Similarity: 98%) alih-alih mengirimkan data mentah warga ke bank.
  - *Konektivitas Privat & mTLS:* Menggunakan jalur dedicated leased line (VPN IPsec/MPLS khusus pemerintah) dengan autentikasi dua arah (Mutual TLS) serta tokenisasi NIK sebelum melintasi batas jaringan.

Risiko 2: Kegagalan Sinkronisasi & Inkonsistensi Data Antardaerah (Split-Brain / Replication Lag)
Ribuan kantor Dukcapil daerah melakukan pembaruan status kependudukan (kelahiran, kematian, pindah domisili) secara bersamaan. Jika konektivitas antara edge dan Private Cloud pusat terganggu saat beban puncak, dapat terjadi data ganda atau penggunaan NIK warga yang sudah meninggal untuk transaksi perbankan.

Mitigasi:
  - *Asynchronous Message Queue dengan Idempotency:* Menerapkan message broker terdistribusi dengan mekanisme retry otomatis dan kunci idempotency berbasis nomor registrasi transaksi agar pembaruan dari daerah tetap berurutan saat jaringan pulih.
  - *Arsitektur Active-Active Multi-Region PDN:* Menerapkan replikasi sinkron (synchronous replication) antar-Pusat Data Nasional di lokasi geografis berbeda untuk basis data inti guna menjamin Recovery Point Objective (RPO) mendekati nol.


---

4. Bandingkan singkat dengan **satu alternatif yang kalian tolak** — kenapa alternatif itu kurang tepat (mis. kenapa Public Cloud murni ditolak, atau kenapa Private Cloud murni dianggap kurang skalabel).

**Jawaban:**

Public Cloud Murni ditolak meskipun menawarkan elastisitas tertinggi dan biaya awal terendah, dengan alasan fundamental berikut:

1. Pelanggaran Prinsip Kedaulatan & Pengendalian Penuh Data: Data biometrik (sidik jari, iris mata, wajah) bersifat permanen dan tidak dapat diubah seumur hidup jika bocor. Menempatkan basis data inti di infrastruktur yang dikelola vendor komersial—terutama penyedia asing—berisiko menimbulkan konflik yurisdiksi hukum lintas negara dan tidak memenuhi syarat kendali mutlak oleh negara.
2. Risiko Multi-Tenancy Tingkat Tinggi: Pada Public Cloud murni, beban kerja kependudukan berbagi perangkat keras fisik dengan penyewa komersial lain, sehingga meningkatkan permukaan serangan (attack surface) terhadap kerentanan side-channel pada hypervisor.
3. Ketergantungan Vendor (*Vendor Lock-In) pada Aset Vital Negara: Pemindahan petabyte data biometrik warga negara jika terjadi pemutusan kontrak atau perubahan kebijakan penyedia *cloud akan memakan waktu bertahun-tahun dan melumpuhkan layanan administrasi publik nasional.

## Struktur Submission

```
tugas-09-cloud-delivery-deployment/
├── README.md      # Analisis lengkap (isi dengan poin 1-4 di atas)
├── JURNAL.md
└── bukti/          # (opsional) diagram pendukung
```

## Rubrik Penilaian (Tugas 9)

| Komponen | Bobot | Kriteria |
|---|---|---|
| Ketepatan rekomendasi deployment model | 30% | Argumen berbasis karakteristik NIST, bukan sekadar "private cloud lebih aman" tanpa detail |
| Ketepatan rekomendasi service model | 25% | Pemetaan komponen sistem ke IaaS/PaaS/SaaS masuk akal |
| Analisis risiko & mitigasi | 25% | Risiko spesifik ke konteks data kependudukan (bukan risiko generik) |
| Perbandingan dengan alternatif yang ditolak | 20% | Argumen penolakan jelas dan berdasar |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya ke AI gambaran umum karakteristik NIST/deployment model untuk brainstorming; **tidak boleh** meminta AI menuliskan rekomendasi/analisis akhir yang tinggal ditempel ke `README.md`. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- Jawaban yang terasa seperti "template" (bisa dipakai untuk sistem cloud apa saja tanpa menyebut spesifik kependudukan/data pribadi/regulasi) akan dinilai rendah pada komponen ketepatan rekomendasi.
- `README.md` wajib membahas minimal satu skenario tandingan yang kalian buat sendiri (mis. "bagaimana jika instansi daerah tidak punya infrastruktur private cloud sendiri?") beserta jawabannya.
> **Skenario Tandingan:**  
> *"Bagaimana jika ratusan kantor Dukcapil di kabupaten/kota terpencil (wilayah 3T) tidak memiliki infrastruktur server lokal maupun koneksi internet berkecepatan tinggi yang stabil untuk terhubung secara real-time ke Private Cloud pusat?"*

### Jawaban & Solusi Arsitektural
Keterbatasan infrastruktur daerah tidak diatasi dengan membangun *mini data center* di setiap kabupaten (yang justru rawan pencurian fisik dan minim tenaga ahli keamanan siber), melainkan dengan menerapkan pola **Thin-Client + Offline-Capable Edge Caching**:
1. **Akses Berbasis Thin-Client / VDI (Virtual Desktop Infrastructure):** Operator Dukcapil daerah tidak menyimpan database warga secara lokal. Mereka mengakses aplikasi administrasi kependudukan melalui *browser* ringan atau VDI yang berjalan di *Private Cloud* pusat, sehingga seluruh pemrosesan dan penyimpanan tetap terjadi di pusat.
2. **Mode Store-and-Forward Terenkripsi untuk Layanan Lapangan:** Untuk perekaman KTP-el keliling di area *blank spot*, perangkat perekam menggunakan penyimpanan lokal sementara yang terenkripsi berbasis perangkat keras (*hardware-encrypted storage*). Begitu perangkat mendeteksi jaringan seluler atau satelit (seperti SATRIA-1), sistem melakukan unggah otomatis (*batch sync*) ke *Private Cloud* pusat dan langsung menghapus *cache* lokal secara permanen (*auto-wipe*) setelah menerima konfirmasi penerimaan dari server pusat.