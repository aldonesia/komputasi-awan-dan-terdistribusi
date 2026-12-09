#!/bin/bash
set -euo pipefail

LOG_FILE="/opt/provision/provision.log"
LOG_DIR="/var/log/aplikasi"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# Membuat folder log jika belum tersedia
mkdir -p "$LOG_DIR"

# Menghapus file log yang berusia lebih dari 7 hari
log "Memulai pembersihan log lama"

find "$LOG_DIR" -type f -name "*.log" -mtime +7 -print -delete >> "$LOG_FILE" 2>&1

log "Pembersihan log lebih dari 7 hari selesai"

log "Provisioning selesai"

# Menjaga container tetap berjalan
tail -f /dev/null
