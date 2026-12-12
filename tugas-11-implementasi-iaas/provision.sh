#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
# Skenario: Backup Otomatis Terjadwal menggunakan rsync dan cron

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"
BACKUP_LOG="/var/log/backup_cron.log"
SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
BACKUP_SCRIPT="/opt/provision/run_backup.sh"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# 1. Menyiapkan direktori sumber, direktori backup, dan file dummy untuk simulasi
mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"
if [ -z "$(ls -A "$SOURCE_DIR")" ]; then
    echo "Data konfigurasi server produksi - $(date)" > "$SOURCE_DIR/config_prod.txt"
    echo "Catatan transaksi harian - $(date)" > "$SOURCE_DIR/transaksi.csv"
    log "File dummy berhasil dibuat di $SOURCE_DIR"
fi

# 2. Membuat script eksekutor backup menggunakan rsync
cat << 'EOF' > "$BACKUP_SCRIPT"
#!/bin/bash
set -euo pipefail

SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
TARGET="$BACKUP_DIR/backup-$(date +%Y%m%d-%H%M%S)"
BACKUP_LOG="/var/log/backup_cron.log"

mkdir -p "$TARGET"
rsync -av --delete "$SOURCE_DIR/" "$TARGET/" >> "$BACKUP_LOG" 2>&1
echo "$(date '+%Y-%m-%d %H:%M:%S') - Backup rsync sukses ke $TARGET" >> "$BACKUP_LOG"

# Retensi otomatis: hapus folder backup yang berumur lebih dari 7 hari
find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rm -rf {} \;
EOF

chmod +x "$BACKUP_SCRIPT"
log "Script backup dibuat di $BACKUP_SCRIPT"

# 3. Menjalankan initial backup saat VM pertama kali menyala
"$BACKUP_SCRIPT"
log "Initial backup berhasil dijalankan"

# 4. Mendaftarkan jadwal cron (setiap menit agar mudah diuji saat demo/praktikum)
# Untuk produksi harian jam 02:00 pagi, ubah "* * * * *" menjadi "0 2 * * *"
CRON_JOB="* * * * * $BACKUP_SCRIPT"
(crontab -l 2>/dev/null | grep -v "$BACKUP_SCRIPT" || true; echo "$CRON_JOB") | crontab -
log "Jadwal cron berhasil didaftarkan: $CRON_JOB"

# 5. Menyalakan service cron (wajib di container karena systemd tidak berjalan)
service cron start
log "Service cron aktif dan berjalan di background"

log "Provisioning selesai"

# Jaga container tetap hidup sekaligus menampilkan log backup secara real-time
tail -f "$LOG_FILE" "$BACKUP_LOG"