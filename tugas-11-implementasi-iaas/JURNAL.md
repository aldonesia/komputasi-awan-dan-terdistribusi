# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- Skenario dipilih & alasan: Skenario yang dipilih adalah backup otomatis terjadwal karena data di folder /data/penting itu penting banget dan jangan sampai hilang kalau misalnya tiba-tiba sistem bermasalah. Pakai cron dan rsync, proses backup-nya jadi jalan otomatis secara rutin tanpa perlu capek-capek nyalin manual yang kadang suka lupa, terus hasilnya juga langsung tercatat di log biar gampang dicek.

## Kendala saat build/run
- ...

## Bukti otomasi berjalan
- Ringkasan hasil (detail lengkap di folder bukti/):
    - Status Container: Container backup-server (foodgo-custom-vm) aktif berjalan dengan command utama ./provision.sh.
    - Backup Terjadwal: cron dan rsync berjalan otomatis setiap 1 menit, menghasilkan folder cadangan ber-timestamp di /data/backup.
    - Integritas Data & Log: File laporan.txt (berisi "Ini adalah data penting perusahaan") dan penjualan.txt berhasil tersalin utuh, serta seluruh riwayat eksekusi tercatat otomatis di /opt/provision/provision.log.


| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
