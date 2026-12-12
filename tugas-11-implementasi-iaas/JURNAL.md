# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- Skenario dipilih & alasan: 
Pada proyek ini, kelompok kami memilih skenario otomasi berupa backup otomatis terjadwal. Skenario ini dipilih karena hasilnya sangat mudah diamati dan dibuktikan secara langsung melalui keberadaan direktori file backup yang baru terbentuk serta catatan aktivitas di dalam file log. Dalam implementasinya, kami menggunakan rsync untuk menyalin dan menyinkronkan data dari direktori sumber ke direktori tujuan secara efisien, serta memanfaatkan cron untuk mengatur jadwal eksekusi proses backup secara otomatis di latar belakang. Untuk keperluan pengujian dan demonstrasi, jadwal cron diatur agar berjalan setiap satu menit sekali sehingga hasil eksekusinya dapat segera terlihat tanpa harus menunggu lama. Namun pada lingkungan produksi yang sebenarnya, jadwal eksekusi ini sebaiknya disesuaikan dengan kebutuhan operasional dan tingkat perubahan data perusahaan, misalnya dijalankan setiap malam hari di luar jam sibuk kerja.

## Kendala saat build/run
Selama proses pengerjaan dan pengujian, kelompok kami menghadapi beberapa kendala teknis sebelum sistem berjalan normal. Pertama, proses build awal sempat gagal karena perintah dijalankan dari direktori utama repositori sehingga Docker tidak dapat menemukan file Dockerfile, yang kemudian teratasi setelah perintah dijalankan langsung dari dalam folder Tugas 11. Kedua, script provision.sh awalnya menggunakan format akhiran baris CRLF bawaan Windows yang menyebabkan Bash memunculkan pesan kesalahan terkait karakter carriage return dan opsi pipefail saat container dijalankan, sehingga format baris file tersebut harus diubah menjadi LF agar proses build dan eksekusi container berjalan lancar. Selain itu, kami juga melakukan pengujian dengan menghapus baris perintah yang menyalakan layanan cron di dalam script, dan hasilnya backup awal memang tetap terbentuk saat container pertama kali hidup, namun tidak ada direktori backup baru yang muncul meskipun sudah ditunggu selama lebih dari satu menit. Hal ini membuktikan bahwa layanan cron di dalam container harus diaktifkan secara eksplisit agar penjadwalan otomatis dapat berjalan.

## Bukti otomasi berjalan

### Build image dan status container
![Build image dan status container](bukti/BUILD%20%26%20STATUS%20CONTAINER.png)

### Container berjalan
![Status container Up](bukti/CONTAINER%20UP.png)

### Backup dan log cron
![Daftar file backup dan log cron](bukti/DAFTAR%20FILE%20BACKUP%20DAN%20LOG%20CRON.png)

**Ringkasan hasil** : Proses build image foodgo-custom-vm berhasil dilakukan dan container tugas11 berjalan stabil dengan status Up. Pemeriksaan pada isi log serta daftar direktori backup membuktikan bahwa otomasi berjalan sesuai jadwal setiap menit, ditandai dengan terbentuknya folder backup bertimestamp secara berulang seperti pada pukul 07:01, 07:02, dan 07:03. Seluruh tangkapan layar dokumentasi pengujian ini disimpan di dalam direktori bukti, meliputi bukti proses build dan status container pada file BUILD dan STATUS CONTAINER.png, status container aktif pada file CONTAINER UP.png, serta daftar file backup dan log cron pada file DAFTAR FILE BACKUP DAN LOG CRON.png.

**Uji penghapusan baris** : Pengujian dilakukan dengan menghapus baris perintah yang mengaktifkan layanan cron yaitu service cron start di dalam script provision.sh. Setelah menunggu selama 65 detik sejak container dijalankan, hasil pengamatan menunjukkan bahwa hanya ada satu backup awal yang terbentuk pada pukul 07:28:06 dan tidak muncul direktori backup baru setelahnya. Hal ini membuktikan bahwa eksekusi terjadwal bergantung sepenuhnya pada aktifnya daemon cron di latar belakang.

**Zona waktu timestamp** : Timestamp pada sistem dan log di dalam container menggunakan standar waktu UTC secara bawaan dari base image Ubuntu, sehingga catatan waktunya selisih sekitar tujuh jam lebih lambat dibandingkan waktu lokal Indonesia atau WIB.

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 12/12/2026 | Copilot | Meminta bantuan memahami error build dan container | Perintah Docker untuk build/run/periksa container | Memperbaiki format dan menjalankan Build |
