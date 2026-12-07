#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
# Skenario yang dipilih: HEALTH CHECK periodik
#
# Alur:
#   1. Nyalakan "service internal" (web server sederhana) di background.
#   2. Cek service tersebut setiap CHECK_INTERVAL detik pakai curl.
#   3. Catat hasilnya ke log: SEHAT atau PERINGATAN (mati).
#   4. Untuk demo, setelah MATIKAN_SETELAH kali pengecekan, service sengaja
#      dimatikan supaya terlihat health check bisa mendeteksi service mati.

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"

# Nilai default jika variabel tidak di-set dari Dockerfile / docker run -e
SERVICE_PORT="${SERVICE_PORT:-8000}"
CHECK_INTERVAL="${CHECK_INTERVAL:-5}"
MATIKAN_SETELAH="${MATIKAN_SETELAH:-4}"   # 0 = jangan pernah dimatikan
URL="http://localhost:${SERVICE_PORT}/"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"
log "Hostname: $(hostname) | Kernel: $(uname -r)"

# --- 1. Nyalakan service yang akan dipantau ---
mkdir -p /srv/www
echo "Service internal FoodGo OK" > /srv/www/index.html
python3 -m http.server "$SERVICE_PORT" --directory /srv/www > /dev/null 2>&1 &
SERVICE_PID=$!
log "Service internal dinyalakan di port $SERVICE_PORT (PID $SERVICE_PID)"
sleep 2   # beri waktu service untuk siap

log "Provisioning selesai - health check aktif tiap ${CHECK_INTERVAL} detik ke $URL"

# --- 2. Loop health check ---
cek_ke=0
while true; do
    cek_ke=$((cek_ke + 1))

    if curl -sf --max-time 3 "$URL" > /dev/null; then
        log "[cek #$cek_ke] SEHAT - service merespons di port $SERVICE_PORT"
    else
        log "[cek #$cek_ke] PERINGATAN: service TIDAK merespons di port $SERVICE_PORT!"
    fi

    # --- 3. Simulasi gangguan: matikan service untuk membuktikan deteksi ---
    if [ "$MATIKAN_SETELAH" -gt 0 ] && [ "$cek_ke" -eq "$MATIKAN_SETELAH" ]; then
        log "SIMULASI GANGGUAN: service (PID $SERVICE_PID) sengaja dimatikan"
        kill "$SERVICE_PID" 2>/dev/null || true
    fi

    sleep "$CHECK_INTERVAL"
done
