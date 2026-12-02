# Jurnal Proses — Tugas 9

## Diskusi deployment model
- Opsi yang dipertimbangkan dan kenapa akhirnya memilih salah satu: 
## Diskusi deployment model
- **Opsi yang dipertimbangkan dan kenapa akhirnya memilih salah satu:** Waktu diskusi, kami membandingkan tiga pilihan: **Public Cloud murni**, **Private Cloud murni**, dan **Hybrid Cloud**.
  - **Public Cloud murni** kami coret karena data kependudukan dan biometrik (kayak NIK, sidik jari, iris mata, wajah) itu sangat sensitif dan sifatnya permanen, kalau bocor nggak bisa diganti. Sesuai UU PDP juga, data warga negara nggak boleh ditaruh di server yang dikelola penuh sama pihak swasta atau penyedia luar negeri karena kendali dan yurisdiksinya jadi kurang aman.
  - **Private Cloud murni** juga kurang pas kalau dipakai sendirian karena aksesnya sering meledak di momen tertentu, misalnya pas Pemilu, daftar sekolah serentak, atau verifikasi KYC bank rame-rame. Kalau maksa bikin server sendiri buat nampung puncak trafik, di hari biasa kapasitasnya bakal banyak nganggur dan bikin boros anggaran.
  - Akhirnya kami pilih **Hybrid Cloud** karena paling pas buat nyatuin dua kebutuhan itu. Database utama kependudukan dan biometrik tetap disimpan aman di **Private Cloud** milik negara (Pusat Data Nasional) supaya kendalinya penuh di tangan pemerintah, sementara bagian depan kayak *API Gateway*, *caching*, dan portal cek status ditaruh di **Public Cloud** biar gampang di-*scale up* pas trafik lagi tinggi.

## Diskusi service model per komponen
- Database inti kependudukan & biometrik (NIK, KK, data biometrik) → IaaS (di Private Cloud):* Kami pilih *IaaS* supaya tim keamanan negara bisa pegang kendali penuh—mulai dari atur OS, sekat jaringan, enkripsi data, sampai pegang kunci kriptografi (HSM) sendiri tanpa banyak bergantung ke pihak ketiga.
- API Gateway & mesin verifikasi KYC (buat bank, polisi, instansi lain) → PaaS (di Hybrid/Public Edge): Kami pilih *PaaS* yang bisa auto-scaling (misalnya pakai kontainer/Kubernetes) biar kuat nahan lonjakan request verifikasi NIK pas jam sibuk, tapi tim teknis nggak perlu capek ngurus patching OS server satu per satu.
- Portal publik & monitoring/tiket (cek status layanan, dashboard, bantuan operator daerah) → SaaS / Managed PaaS: Kami pilih *SaaS* atau Managed PaaS supaya halaman informasi publik gampang di-deliver cepat ke banyak orang dan urusan ticketing atau kolaborasi antar-petugas bisa langsung jalan tanpa repot maintenance dari nol.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 30-11-2026 | GEMINI | Minta rekomendasi deployment model & service model cloud untuk Sistem Data Kependudukan sesuai UU PDP, lonjakan akses instansi/bank, risiko, perbandingan alternatif, dan skenario tandingan untuk kasus tersebut | Menyarankan Hybrid Cloud (Private Cloud PDN untuk data inti & biometrik, Public Cloud untuk edge/API/portal), pembagian IaaS/PaaS/SaaS, mitigasi kebocoran batas & sinkronisasi data, perbandingan dengan Public Cloud murni, serta skenario daerah 3T. | - |
