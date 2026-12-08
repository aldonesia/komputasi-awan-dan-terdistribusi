# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- Skenario dipilih & alasan: Skenario yang dipilih adalah backup otomatis terjadwal karena data di folder /data/penting itu sangat penting dan jangan sampai hilang kalau misalnya tiba-tiba sistem bermasalah. Gunakan cron dan rsync, proses backup-nya jadi jalan otomatis secara rutin tanpa perlu salin manual, hasilnya juga langsung tercatat di log agar mudah dicek.

## Kendala saat build/run
- docker run berhasil membuat container, tetapi ketika menjalankan docker ps, hasilnya kosong.

## Bukti otomasi berjalan
- Ringkasan hasil (detail lengkap di folder bukti/):
    - Status Container: Container backup-server (foodgo-custom-vm) aktif berjalan dengan command utama ./provision.sh.
    - Backup Terjadwal: cron dan rsync berjalan otomatis setiap 1 menit, menghasilkan folder cadangan ber-timestamp di /data/backup.
    - Integritas Data & Log: File laporan.txt (berisi "Ini adalah data penting perusahaan") dan penjualan.txt berhasil tersalin utuh, serta seluruh riwayat eksekusi tercatat otomatis di /opt/provision/provision.log.


| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| 8 Des 2026 | ChatGPT | mengapa saat menjalankan docker ps, hasilnya kosong | Normalisasi format script | ... |
