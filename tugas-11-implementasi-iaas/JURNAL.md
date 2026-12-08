# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- Skenario dipilih & alasan: Skenario 1 (Backup otomatis terjadwal) menggunakan `cron` dan `rsync` pada base image `ubuntu:22.04`. Skenario ini dipilih karena pencadangan data berkala merupakan kebutuhan dasar server internal perusahaan untuk mengamankan file penting, seperti data transaksi (`transaksi_harian.csv`) dan konfigurasi (`config_internal.env`). Selain itu, hasil kerjanya mudah diverifikasi secara langsung melalui log `/opt/provision/provision.log` serta direktori hasil backup yang terbentuk tiap menit.

## Kendala saat build/run
- Tidak ada error selama proses build image maupun saat container dijalankan.

## Bukti otomasi berjalan
- Ringkasan hasil (detail lengkap di folder bukti/):
- Build image berhasil (bukti/proses build berhasil.jpeg): Image foodgo-custom-vm berbasis ubuntu:22.04 berhasil dibangun dengan paket cron dan rsync terpasang serta provision.sh tersalin ke /opt/provision.
- Provisioning dan backup inisial (bukti/backup otomatis berkerja.jpeg): Saat container menyala pada 2026-12-07 10:42:11, provision.sh otomatis membuat data simulasi di /data/penting, menjalankan backup awal ke /data/backup/backup-initial-20261207-104211, mendaftarkan jadwal di /etc/cron.d/company-auto-backup, lalu mengaktifkan daemon cron.
- Eksekusi backup terjadwal (bukti/backup otomatis berkerja.jpeg): Skrip /opt/provision/backup_job.sh tercatat berhasil dijalankan otomatis oleh cron sebanyak dua kali dengan interval 1 menit, yaitu pada 10:43:01 (/data/backup/backup-20261207-104301) dan 10:44:01 (/data/backup/backup-20261207-104401).

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
