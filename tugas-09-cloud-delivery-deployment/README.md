# Tugas 9 (Pekan 9) — Cloud Delivery & Deployment Model

**Materi terkait:** Karakteristik esensial cloud computing (NIST SP 800-145), Deployment Model (Public/Private/Hybrid/Community), Service Model (IaaS/PaaS/SaaS).

> Bagian 2 mata kuliah ini murni **analisis & desain di atas kertas** — tidak ada biaya cloud sama sekali, karena tugas berhenti di tahap rekomendasi, bukan implementasi nyata (implementasi baru mulai Tugas 11).

## Studi Kasus

Pemerintah ingin membangun **Sistem Data Kependudukan** (nama, NIK, alamat, data biometrik) yang:
- Sangat **rahasia** (data pribadi warga negara, diatur UU Perlindungan Data Pribadi).
- Diakses oleh **ribuan instansi** (dukcapil daerah, kepolisian, bank untuk verifikasi KYC) dengan pola akses yang **tidak rata** (lonjakan saat musim pemilu/pendaftaran sekolah).
- Butuh **skalabilitas** agar tidak downtime saat lonjakan akses, tapi **tidak boleh** datanya berada di infrastruktur yang tidak terkendali penuh oleh negara.

## Tugas Kelompok

1. **Rekomendasikan Deployment Model** (Public / Private / Hybrid / Community Cloud) yang paling tepat untuk sistem ini. Jelaskan alasannya berdasarkan **karakteristik NIST** (on-demand self-service, broad network access, resource pooling, rapid elasticity, measured service) dikaitkan dengan kebutuhan kerahasiaan vs skalabilitas.
  
Private Cloud, karena model cloud computing yang infrastrukturnya digunakan secara eksklusif oleh satu organisasi. Dalam kasus ini, infrastruktur cloud dikelola dan dikendalikan oleh pemerintah sehingga data kependudukan tetap berada dalam lingkungan yang memiliki kontrol penuh dari negara.  
*Analisis berdasarkan 5 karakteristik esensial NIST*  
| Karakteristik NIST | Penerapan pada sistem kependudukan |
|---------|---------|
| On-demand self-service | Pemerintah dapat menambah kapasitas server, penyimpanan, dan komputasi secara mandiri sesuai kebutuhan. |
| Broad network access | Sistem dapat diakses oleh Dukcapil daerah, kepolisian, dan bank melalui jaringan yang aman. |
| Resource pooling | Sumber daya komputasi dari pusat data pemerintah dapat digunakan bersama oleh berbagai instansi sesuai hak akses. |
| Rapid elasticity | Kapasitas sistem dapat ditingkatkan ketika terjadi lonjakan permintaan dan dikurangi kembali ketika permintaan normal. |
| Measured service | Penggunaan CPU, RAM, penyimpanan, dan bandwidth dapat dipantau untuk mengoptimalkan pemanfaatan sumber daya. |

2. **Rekomendasikan Service Model** (IaaS / PaaS / SaaS) yang tepat untuk komponen-komponen berbeda dari sistem ini (boleh berbeda service model untuk komponen berbeda, mis. database inti vs portal publik untuk pengecekan status).
  
**a. IaaS (Infrastructure as a Service)**

Digunakan untuk infrastruktur inti sistem, seperti:

- Server untuk aplikasi kependudukan.
- Virtual machine dan jaringan internal.
- Penyimpanan data NIK dan biometrik.

**b. PaaS (Platform as a Service)**

Digunakan untuk pengelolaan platform aplikasi dan database, seperti:

- Database Management System.
- Platform pengembangan dan pengujian aplikasi.
- Middleware dan API untuk komunikasi antarinstansi.

**c. SaaS (Software as a Service)**

Digunakan untuk layanan aplikasi yang siap digunakan, seperti:

- Portal layanan administrasi kependudukan.
- Dashboard pemantauan penggunaan sistem.
- Portal pengecekan status permohonan dokumen.

3. Jelaskan **minimal 2 risiko spesifik** dari pilihan kalian dan mitigasinya (mis. jika Hybrid Cloud dipilih: risiko sinkronisasi data antara private & public segment).

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Serangan siber dan kebocoran data | Data pribadi seperti NIK dan biometrik dapat dicuri atau disalahgunakan. | Menggunakan enkripsi data, Multi-Factor Authentication (MFA), firewall, audit keamanan, dan pembatasan hak akses berdasarkan peran (RBAC). |
| Lonjakan akses melebihi kapasitas | Sistem mengalami keterlambatan respons bahkan downtime ketika diakses banyak instansi secara bersamaan. | Menerapkan auto-scaling, load balancing, pemantauan kapasitas, serta menyediakan server cadangan. |
| Gangguan pusat data | Kerusakan perangkat keras atau bencana dapat menyebabkan layanan tidak tersedia. | Menyediakan pusat data cadangan (Disaster Recovery Center/DRC), backup berkala, dan replikasi data yang aman. |
  
**Kesimpulan:** Ketiga risiko tersebut dapat mengganggu keamanan dan ketersediaan Sistem Data Kependudukan. Oleh karena itu, pemerintah perlu menerapkan sistem keamanan berlapis, pengelolaan kapasitas secara dinamis, serta mekanisme pemulihan bencana untuk menjaga keamanan data dan keberlangsungan layanan.
  
4. Bandingkan singkat dengan **satu alternatif yang kalian tolak** — kenapa alternatif itu kurang tepat (mis. kenapa Public Cloud murni ditolak, atau kenapa Private Cloud murni dianggap kurang skalabel).

**Alternatif yang ditolak: Public Cloud**

Public Cloud memiliki skalabilitas tinggi dan fleksibilitas dalam penggunaan sumber daya. Namun, model ini kurang sesuai untuk sistem kependudukan karena pemerintah membutuhkan kendali penuh terhadap infrastruktur dan pengelolaan data pribadi warga negara.  
| Aspek | Private Cloud | Public Cloud |
|---|---|---|
| Kepemilikan dan kontrol | Dikendalikan pemerintah. | Infrastruktur dikendalikan penyedia layanan cloud. |
| Kerahasiaan data | Kontrol langsung terhadap infrastruktur dan kebijakan keamanan. | Bergantung pada pengaturan keamanan dan tanggung jawab penyedia. |
| Skalabilitas | Dapat ditingkatkan sesuai kapasitas infrastruktur pemerintah. | Umumnya sangat fleksibel dan mudah ditingkatkan. |
| Pengelolaan | Membutuhkan pengelolaan infrastruktur oleh pemerintah. | Sebagian besar infrastruktur dikelola penyedia. |
| Kesesuaian kasus | Sangat sesuai. | Kurang sesuai untuk penyimpanan dan pemrosesan data kependudukan inti dalam kondisi yang ditetapkan. |

**Kesimpulan:** Public Cloud ditolak karena pemerintah membutuhkan kendali penuh terhadap infrastruktur dan keamanan data kependudukan. Oleh karena itu, Private Cloud lebih tepat untuk memenuhi kebutuhan sistem.

### Skenario Tandingan
Banyak kantor Dinas Kependudukan dan Pencatatan Sipil di tingkat kabupaten maupun daerah tidak memiliki pusat data, infrastruktur server, maupun tim teknis yang memadai untuk membangun dan merawat Private Cloud secara mandiri. Kondisi ini memunculkan persoalan utama mengenai bagaimana instansi di daerah dapat mengakses sistem layanan kependudukan secara lancar tanpa melanggar aturan kerahasiaan data apabila Private Cloud tetap dipilih demi menjaga kedaulatan informasi. Opsi praktis berupa penyewaan layanan Public Cloud secara mandiri oleh masing masing daerah harus ditolak karena berisiko memicu fragmentasi data serta melemahkan kendali penuh negara atas aset informasi strategis. Jika setiap pemerintah daerah mengelola penyimpanannya sendiri pada vendor Public Cloud yang berbeda, data sensitif penduduk seperti Nomor Induk Kependudukan dan informasi biometrik akan tersebar di berbagai infrastruktur pihak ketiga, sehingga meningkatkan kerentanan kebocoran dan berpotensi melanggar ketentuan dalam Undang Undang Perlindungan Data Pribadi.

Sebagai jawaban atas kendala tersebut, solusi arsitektural yang tepat adalah menerapkan Private Cloud Nasional Terpusat berbasis Multi Region. Dalam model ini, pemerintah pusat membangun dan mengelola infrastruktur Private Cloud pada beberapa pusat data regional yang terintegrasi, sementara Dukcapil daerah berperan sebagai pengguna yang mengakses layanan aplikasi melalui jaringan privat pemerintah seperti VPN khusus atau intranet tertutup. Arsitektur ini selaras dengan dua karakteristik utama komputasi awan menurut NIST, yakni broad network access yang menjamin akses aman dari berbagai wilayah terpencil, serta resource pooling yang memungkinkan kapasitas komputasi pusat dialokasikan ke ribuan instansi daerah berdasarkan pembatasan hak akses. Selain itu, guna mengantisipasi gangguan koneksi jaringan di daerah, sistem dapat dilengkapi mekanisme antrean lokal sementara yang terenkripsi untuk menampung transaksi layanan tanpa harus menyimpan salinan penuh basis data biometrik di server daerah. Meskipun mampu menjaga keamanan dan efisiensi sumber daya, penerapan arsitektur terpusat ini tetap memunculkan konsekuensi dan risiko baru yang perlu dimitigasi. Pertama, muncul ketergantungan yang sangat tinggi terhadap kualitas dan stabilitas jaringan komunikasi antara pusat dan daerah, sehingga dibutuhkan jalur koneksi cadangan agar layanan publik tidak lumpuh saat jalur utama bermasalah. Kedua, seluruh beban komputasi terkonsentrasi pada infrastruktur pemerintah pusat, terutama saat terjadi lonjakan akses pada jam sibuk atau menjelang pemilihan umum, sehingga sistem wajib didukung kemampuan auto scaling yang responsif serta Disaster Recovery Center lintas wilayah untuk menjamin keberlangsungan layanan.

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
