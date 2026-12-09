# Simulasi "VM Linux kustom" - pakai base image OS penuh, BUKAN slim/alpine,
# supaya mendekati pengalaman provisioning VM (banyak tool tersedia).
FROM ubuntu:22.04

# Hindari prompt interaktif saat instalasi package di Ubuntu
ENV DEBIAN_FRONTEND=noninteractive

# Install tool yang dibutuhkan script otomasi: cron (penjadwalan) dan rsync (sinkronisasi backup)
RUN apt-get update && \
    apt-get install -y cron rsync && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /opt/provision

COPY provision.sh .

# Bersihkan karakter carriage return (\r) jika file diedit di Windows, lalu beri izin eksekusi
RUN sed -i 's/\r$//' provision.sh && chmod +x provision.sh

# Jalankan provision.sh otomatis saat container start (simulasi user-data script VM cloud)
ENTRYPOINT ["./provision.sh"]