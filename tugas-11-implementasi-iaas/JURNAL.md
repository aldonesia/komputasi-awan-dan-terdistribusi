# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
Skenario dipilih: Log Rotation & Cleanup.
Alasan: Skenario ini dipilih karena dapat membantu menghapus file log lama yang sudah tidak diperlukan agar penyimpanan server tidak menumpuk.
Batas pembersihan: File log yang berusia lebih dari 7 hari akan dihapus secara otomatis.

## Kendala saat build/run
Pada awal pengerjaan, Docker Desktop belum berjalan sehingga Docker tidak dapat terhubung ke Docker Engine.
Setelah Docker Desktop dijalankan, proses build sempat gagal karena terdapat placeholder package yang belum diganti pada Dockerfile.
Container sempat gagal berjalan karena format file provision.sh belum sesuai dengan format Linux.
Setelah menambahkan Shebang #!/bin/bash dan mengubah format baris menjadi LF, container berhasil dijalankan.

## Bukti otomasi berjalan
- Ringkasan hasil (detail lengkap di folder bukti/): ...

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|09-12-2026|ChatGPT|Membantu menyelesaikan tugas implementasi IaaS dan mengatasi error Docker.|Mendapat arahan pemilihan skenario, implementasi script, serta troubleshooting Docker.|
Saran digunakan untuk membantu pengerjaan Dockerfile, provision.sh, dan pengujian. Hasilnya diperiksa kembali melalui VS Code dan Docker Desktop.|
| ... | ... | ... | ... | ... |
