# Simulasi "VM Linux kustom" - pakai base image OS penuh, BUKAN slim/alpine,
# supaya mendekati pengalaman provisioning VM (banyak tool tersedia).
FROM ubuntu:22.04

# Supaya apt-get tidak berhenti menunggu input interaktif (mis. pilih timezone).
ENV DEBIAN_FRONTEND=noninteractive

# Tool yang dibutuhkan skenario Health Check:
#   - curl    : mengecek apakah service HTTP masih merespons
#   - python3 : menjalankan "service internal" sederhana (http.server) yang dipantau
#   - procps  : perintah ps/kill untuk melihat & mematikan proses
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl python3 procps ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/provision

COPY provision.sh .

# sed: buang karakter CR (\r) kalau file ter-checkout dengan line ending Windows (CRLF),
# karena "#!/bin/bash\r" akan membuat script gagal dijalankan di Linux.
RUN sed -i 's/\r$//' provision.sh && chmod +x provision.sh

# Pengaturan health check (bisa diganti saat docker run dengan -e NAMA=nilai)
ENV SERVICE_PORT=8000 \
    CHECK_INTERVAL=5 \
    MATIKAN_SETELAH=4

# Begitu container ("VM") menyala, provision.sh langsung jalan
# (simulasi user-data script di EC2).
ENTRYPOINT ["./provision.sh"]
