# Simulasi "VM Linux kustom" - pakai base image OS penuh, BUKAN slim/alpine,
# supaya mendekati pengalaman provisioning VM (banyak tool tersedia).
FROM ubuntu:22.04

# Mencegah proses build terhenti akibat prompt interaktif (mis. pengaturan zona waktu)
ENV DEBIAN_FRONTEND=noninteractive

# TODO 1: install tool yang dibutuhkan script otomasi kalian.
# Memasang cron (penjadwalan), rsync (sinkronisasi/backup), dan curl (health check)
# agar seluruh skenario otomasi di provision.sh dapat langsung dieksekusi.
RUN apt-get update && apt-get install -y \
    cron \
    rsync \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/provision

COPY provision.sh .

# Menghapus karakter carriage return (\r) bawaan Windows sebelum memberi izin eksekusi
# agar skrip tidak gagal berjalan di lingkungan Linux.
RUN sed -i 's/\r$//' provision.sh && chmod +x provision.sh

# TODO 2: tentukan entrypoint yang menjalankan provision.sh saat container start
# (simulasi user-data script yang jalan otomatis saat VM cloud pertama kali menyala).
ENTRYPOINT ["./provision.sh"]



